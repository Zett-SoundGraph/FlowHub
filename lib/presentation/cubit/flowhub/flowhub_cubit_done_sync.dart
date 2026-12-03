part of 'flowhub_cubit.dart';

/// DONE order sync between leader and followers — an interim scheme until
/// the local broker's message limit is raised, likely to be redesigned.
///
/// `leader/update` carries only unfinished orders plus the DONE count and
/// digest. Each order that becomes DONE is sent once on `leader/done`, and
/// a follower keeps its own DONE list. When a follower's count or digest
/// differs from the leader's for a while, it asks for a resync and the
/// leader sends its whole DONE list in parts.
extension _FlowHubCubitDoneSyncExtension on FlowHubCubit {
  /// Follower: how long its DONE list may differ before it asks for
  /// a resync (an `append` can arrive just after the `leader/update` that
  /// counts it).
  static const Duration _doneMismatchGrace = Duration(seconds: 3);

  /// Follower: at most one resync request this often.
  static const Duration _doneResyncInterval = Duration(seconds: 10);

  // ── Leader ────────────────────────────────────────────────────────────

  /// Sends the orders that became DONE since the last broadcast as one
  /// `append`, and returns the DONE count/digest for `leader/update`. The
  /// first broadcast after start sends every DONE order restored from the
  /// order table (followers drop duplicates by key).
  ({int count, String digest}) _syncDoneOrders(List<Order> finished) {
    final Set<String> keys = <String>{
      for (final Order o in finished) DoneSyncKeys.keyOf(o),
    };
    final List<Order> newlyDone = <Order>[
      for (final Order o in finished)
        if (!_broadcastDoneKeys.contains(DoneSyncKeys.keyOf(o))) o,
    ];
    _broadcastDoneKeys = keys;
    if (newlyDone.isNotEmpty) {
      unawaited(
        _publishDoneOrders((
          mode: DoneOrdersMessage.append,
          batchId: '',
          orders: newlyDone,
        )),
      );
    }
    return (count: keys.length, digest: DoneSyncKeys.digestOf(keys));
  }

  /// A follower asked for the whole DONE list (`done_resync`).
  void _sendDoneResync() {
    final List<Order> finished =
        state.orders.where((Order o) => o.isFinished).toList();
    unawaited(
      _publishDoneOrders((
        mode: DoneOrdersMessage.resync,
        batchId: DateTime.now().millisecondsSinceEpoch.toString(),
        orders: finished,
      )),
    );
    Log.i('FlowHub', 'DONE resync sent (${finished.length} orders)');
  }

  // ── Follower ──────────────────────────────────────────────────────────

  /// Applies a `leader/update`: its unfinished orders replace the active
  /// ones (an order back from DONE leaves the DONE list; DONE orders from a
  /// leader without this scheme join it), then checks the DONE list.
  void _applyLeaderOrders(LeaderUpdateMessage message) {
    _followerActiveOrders = <Order>[
      for (final Order o in message.orders)
        if (!o.isFinished) o,
    ];
    for (final Order o in message.orders) {
      if (o.isFinished) _followerDoneOrders[DoneSyncKeys.keyOf(o)] = o;
    }
    for (final Order o in _followerActiveOrders) {
      _followerDoneOrders.remove(DoneSyncKeys.keyOf(o));
    }
    _leaderDoneCount = message.doneCount;
    _leaderDoneDigest = message.doneDigest;
    _checkDoneOrders();
  }

  /// Orders as a follower shows them: active ones plus its DONE list.
  List<Order> get _followerOrders => <Order>[
    ..._followerActiveOrders,
    ..._followerDoneOrders.values,
  ];

  /// A `leader/done` message: appends, or collects resync parts and
  /// replaces the DONE list once every part of the batch has arrived.
  /// Orders in it leave the active list: the leader sends an `append`
  /// right before the `leader/update` that drops the order, so the order is
  /// usually still active here. A later `leader/update` puts back any order
  /// that is active again (see [_applyLeaderOrders]).
  void _handleDoneOrders(DoneOrdersMessage message) {
    final List<Order> received;
    if (message.mode == DoneOrdersMessage.resync) {
      final Map<int, List<Order>> parts = _doneResyncParts.putIfAbsent(
        message.batchId,
        () => <int, List<Order>>{},
      );
      parts[message.part] = message.orders;
      if (parts.length < message.parts) return;
      _doneResyncParts.clear();
      received = <Order>[
        for (final List<Order> part in parts.values) ...part,
      ];
      _followerDoneOrders.clear();
    } else {
      received = message.orders;
    }
    final Set<String> receivedKeys = <String>{
      for (final Order o in received) DoneSyncKeys.keyOf(o),
    };
    for (final Order o in received) {
      _followerDoneOrders[DoneSyncKeys.keyOf(o)] = o;
    }
    _followerActiveOrders = <Order>[
      for (final Order o in _followerActiveOrders)
        if (!receivedKeys.contains(DoneSyncKeys.keyOf(o))) o,
    ];
    if (message.mode == DoneOrdersMessage.resync) {
      Log.i('FlowHub', 'DONE resync applied (${_followerDoneOrders.length} orders)');
    }
    emit(state.copyWith(orders: _followerOrders));
    _checkDoneOrders();
  }

  bool get _doneOrdersMatch =>
      _followerDoneOrders.length == _leaderDoneCount &&
      DoneSyncKeys.digestOf(_followerDoneOrders.keys) == _leaderDoneDigest;

  /// Asks for a resync when the DONE list still differs from the leader's
  /// after [_doneMismatchGrace], at most once per [_doneResyncInterval].
  void _checkDoneOrders() {
    if (_doneOrdersMatch) {
      _doneCheckTimer?.cancel();
      return;
    }
    if (_doneCheckTimer?.isActive ?? false) return;
    _doneCheckTimer = Timer(_doneMismatchGrace, () {
      if (isClosed || _doneOrdersMatch) return;
      final DateTime now = DateTime.now();
      final DateTime? last = _lastDoneResyncRequestAt;
      if (last != null && now.difference(last) < _doneResyncInterval) {
        _checkDoneOrders();
        return;
      }
      _lastDoneResyncRequestAt = now;
      Log.i(
        'FlowHub',
        'DONE list differs (${_followerDoneOrders.length} vs leader '
        '$_leaderDoneCount) — asking for a resync',
      );
      _requestSync('done_resync', const <String, dynamic>{});
    });
  }
}
