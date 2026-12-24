part of 'flowhub_cubit.dart';

/// QR reader settings (see [QrRoutingSettings]): kept on the leader, sent
/// to followers in leader/update, changed on a follower through the leader.
/// - Brew: a scan from a reader set to [QrRoutingSettings.none] sends
///   nothing to a machine. With no brew reader sending to a machine the
///   BREW progress is hidden ([FlowHubState.showBrewProgress]).
/// - Call: with [QrRoutingSettings.callByOrderType] a dine-in cup is handed
///   over by staff: no ORDER_READY, and a pickup at the table leaves it
///   as it is. The pickup table is told only the cups it gets.
extension _FlowHubCubitQrRoutingExtension on FlowHubCubit {
  static const String _brewReaderPrefix = 'flow-qr-reader-brew';

  /// The machines a brew reader can send to (when in the device list).
  static const List<String> brewMachines = <String>[
    KnownDeviceIds.caye,
    KnownDeviceIds.nudof,
  ];

  void _startQrRouting() {
    _qrRoutingSubscription =
        _observeQrRouting().listen((QrRoutingSettings settings) {
      if (isClosed) return;
      emit(state.copyWith(qrRouting: settings));
      _refreshBrewProgress();
    });
  }

  /// The machine (device id) or [QrRoutingSettings.none] for scans from
  /// [readerId]. Not set yet (or an older reader that doesn't say who it
  /// is): Caye when it is in the device list, as before this setting.
  String _brewTargetFor(String readerId) {
    final String? set = state.qrRouting.brewTargets[readerId];
    if (set != null) return set;
    return _knownDeviceIds.contains(KnownDeviceIds.caye)
        ? KnownDeviceIds.caye
        : QrRoutingSettings.none;
  }

  /// The brew readers in the device list.
  List<String> get _brewReaders => <String>[
        for (final String id in _knownDeviceIds)
          if (id.startsWith(_brewReaderPrefix)) id,
      ];

  /// Shows the BREW progress only while a brew reader sends to a machine.
  void _refreshBrewProgress() {
    final bool show = _brewReaders
        .any((String id) => _brewTargetFor(id) != QrRoutingSettings.none);
    if (state.showBrewProgress != show) {
      emit(state.copyWith(showBrewProgress: show));
    }
  }

  /// A brew-station scan: to the machine, unless its reader is set to none.
  void _handleBrewScan(({String raw, String source}) event) {
    final String target = _brewTargetFor(event.source);
    if (target == QrRoutingSettings.none) {
      Log.i(
        'FlowHub',
        'Brew scan from ${event.source.isEmpty ? 'a reader' : event.source} '
            'not sent to a machine (set to None): ${event.raw}',
      );
      return;
    }
    _handleBarcodeScan(event.raw);
  }

  /// Whether [cup] goes to the pickup table at CALL (see the extension
  /// doc). Unknown takeout / dine-in goes, as before.
  bool _sendsToPickupTable(SubItem cup) =>
      !(state.qrRouting.callByOrderType && cup.orderType == OrderType.dineIn);

  /// [order] as the pickup table sees it: only the cups it gets, so it
  /// waits for no cup that is handed over.
  /// Cups already picked up (DONE) are left out too: after an order is DONE,
  /// a RECALL of 1 of its 3 cups makes the pickup table wait for that 1 cup
  /// only (a 1-cell grid, and that cup's CALL is the last one).
  // Order _orderForPickupTable(Order order) {
  /// An order with no language gets the pickup table's default
  /// ([QrRoutingSettings.pickupDefaultLanguage]).
  Order _orderForPickupTable(Order sourceOrder) {
    final Order order = sourceOrder.language.trim().isNotEmpty
        ? sourceOrder
        : sourceOrder.copyWith(
            language: state.qrRouting.pickupDefaultLanguage);
    // final List<SubItem> cups = order.items.where(_sendsToPickupTable).toList();
    final List<SubItem> cups = order.items
        .where((SubItem i) =>
            _sendsToPickupTable(i) && i.status != OrderStatus.pickedUp)
        .toList();
    if (cups.length == order.items.length) return order;
    final int food = cups.where((SubItem i) => i.isFood).length;
    return order.copyWith(
      items: cups,
      drinkCount: cups.length - food,
      foodCount: food,
      // Bottles are counted in drinkCount above (cups.length - food), so
      // totalCups (drink + food + bottle) stays the number of cups sent.
      bottleCount: 0,
    );
  }

  /// Follower: the leader's settings from leader/update (null: an older
  /// leader without them, the settings stay).
  void _mirrorQrRouting(Map<String, dynamic>? json) {
    if (json == null) return;
    final QrRoutingSettings settings = QrRoutingSettings.fromJson(json);
    if (settings == state.qrRouting) return;
    unawaited(_saveQrRouting(settings));
  }

  /// Leader: a follower's change; false when [sync] is not one.
  bool _handleQrRoutingSyncRequest(String sync, Map<String, dynamic> params) {
    if (sync != 'set_qr_routing') return false;
    final Object? json = params['settings'];
    if (json is Map) {
      saveQrRouting(
        QrRoutingSettings.fromJson(Map<String, dynamic>.from(json)),
      );
    }
    return true;
  }
}

/// Device Setting > QR Reader.
extension FlowHubCubitQrRoutingActions on FlowHubCubit {
  /// The machines a brew reader can be set to: those in the device list.
  List<String> get brewMachineOptions => <String>[
        for (final String id
            in _FlowHubCubitQrRoutingExtension.brewMachines)
          if (_knownDeviceIds.contains(id)) id,
      ];

  /// The current machine (or none) of [readerId].
  String brewTargetOf(String readerId) => this._brewTargetFor(readerId);

  void setBrewTarget(String readerId, String target) =>
      saveQrRouting(state.qrRouting.withBrewTarget(readerId, target));

  void setCallByOrderType(bool value) =>
      saveQrRouting(state.qrRouting.withCallByOrderType(value));

  void setPickupDefaultLanguage(String value) =>
      saveQrRouting(state.qrRouting.withPickupDefaultLanguage(value));

  /// Saves on the leader; a follower asks the leader.
  void saveQrRouting(QrRoutingSettings settings) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('set_qr_routing', <String, dynamic>{
        'settings': settings.toJson(),
      });
      return;
    }
    unawaited(_saveQrRouting(settings));
  }
}
