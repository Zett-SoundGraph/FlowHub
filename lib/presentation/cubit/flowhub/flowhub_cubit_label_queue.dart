part of 'flowhub_cubit.dart';

/// Label printer queue control (leader only): automatic reconnect, pausing
/// the queue when the printer is lost, and the Label Queue screen.
///
/// - Printer off: label printing stops ([FlowHubState.labelPrintPaused])
///   and a reconnect is tried every [_printerRetryInterval] until it is
///   back. A label that fails to print goes back to the front of the queue
///   and stops printing too, instead of being lost.
/// - Printer back: printing stays stopped while labels are waiting, so
///   staff can check them in the Label Queue first (delete, reorder) and
///   press Reprint, which prints from the first label again — including a
///   label printed earlier whose removal was never seen. With nothing
///   waiting, printing simply goes on.
extension _FlowHubCubitLabelQueueExtension on FlowHubCubit {
  /// How often a reconnect is tried while the label printer is off.
  static const Duration _printerRetryInterval = Duration(seconds: 5);

  /// Label printer connection changes (leader only).
  void _handlePrinterConnection(bool connected) {
    emit(state.copyWith(isPrinterConnected: connected));
    if (connected) {
      _printerRetryTimer?.cancel();
      _printerRetryTimer = null;
      if (state.labelPrintPaused && !_hasLabelJobs) {
        Log.i('Printer', 'Printer back with no label waiting — printing on');
        emit(state.copyWith(labelPrintPaused: false));
      } else if (state.labelPrintPaused) {
        Log.i(
          'Printer',
          'Printer back — label printing stays stopped until Reprint '
              '(${state.labelQueue.length} label(s) in the queue)',
        );
      }
      unawaited(this._processPrintQueue());
      return;
    }
    _pauseLabelPrinting('label printer went off');
    if (_printerRetryTimer?.isActive ?? false) return;
    Log.i(
      'Printer',
      'Reconnecting every ${_printerRetryInterval.inSeconds}s until the '
          'printer is back',
    );
    _printerRetryTimer = Timer.periodic(_printerRetryInterval, (_) {
      if (isClosed || state.isPrinterConnected) {
        _printerRetryTimer?.cancel();
        _printerRetryTimer = null;
        return;
      }
      // A no-op on the native side while an attempt is still running.
      unawaited(_reconnectPrinter(null));
    });
  }

  /// Whether any label is printed-but-not-removed, being sent or waiting.
  bool get _hasLabelJobs =>
      _awaitingDetachQueue.isNotEmpty ||
      _pendingPrintJobs.isNotEmpty ||
      (_isPrinting && _inFlightPrintJob != null);

  /// Stops label printing (see the extension doc).
  void _pauseLabelPrinting(String reason) {
    if (state.labelPrintPaused) return;
    Log.w('Printer', 'Label printing stopped ($reason)');
    emit(state.copyWith(labelPrintPaused: true));
  }

  /// One queue entry for [orderNo]'s label starting at [index].
  LabelQueueEntry _labelQueueEntry(
    String orderNo,
    int index,
    LabelQueueStatus status,
  ) {
    final Order? order = _orderByNo(orderNo);
    if (order == null) {
      return LabelQueueEntry(
        orderNo: orderNo,
        subItemIndex: index,
        displayNo: orderNo,
        cups: (index + 1).toString().padLeft(2, '0'),
        menus: const <String>[],
        status: status,
      );
    }
    final List<int> group = order.labelGroupOf(index);
    final String total = order.items.length.toString().padLeft(2, '0');
    return LabelQueueEntry(
      orderNo: orderNo,
      subItemIndex: index,
      displayNo: order.displayNumber,
      cups: '${group.map((int i) => (i + 1).toString().padLeft(2, '0')).join('-')}'
          '/$total',
      menus: <String>[
        for (final int i in group)
          if (i < order.items.length) order.items[i].menuName,
      ],
      status: status,
    );
  }

  /// The queue as the Label Queue screen lists it (see
  /// [FlowHubState.labelQueue]).
  List<LabelQueueEntry> _currentLabelQueue() {
    final ManufacturingQueueItem? inFlight =
        _isPrinting ? _inFlightPrintJob : null;
    return <LabelQueueEntry>[
      for (final _LabelJob job in _awaitingDetachQueue)
        _labelQueueEntry(
          job.orderNo,
          job.subItemIndex,
          LabelQueueStatus.waitingRemoval,
        ),
      if (inFlight != null && !_inFlightDropped)
        _labelQueueEntry(
          inFlight.orderNo,
          inFlight.subItemIndex,
          LabelQueueStatus.printing,
        ),
      for (final ManufacturingQueueItem job in _pendingPrintJobs)
        _labelQueueEntry(job.orderNo, job.subItemIndex, LabelQueueStatus.queued),
    ];
  }

  /// Publishes the current queue to the state (Label Queue screen).
  void _refreshLabelQueue() {
    if (isClosed) return;
    emit(state.copyWith(labelQueue: _currentLabelQueue()));
  }
}

/// Public Label Queue actions (leader only: the printer is wired to it).
extension FlowHubCubitLabelQueueActions on FlowHubCubit {
  /// Reprint (Label Queue screen): prints from the first label again. A
  /// label printed earlier whose removal was never seen is printed again
  /// too (delete it first if it is already on its cup), then printing goes
  /// on. With the printer still off, the first label fails and printing
  /// stops again.
  void resumeLabelPrinting() {
    if (FlowHubIdentity.role != FlowHubRole.leader) return;
    final List<_LabelJob> waiting = List<_LabelJob>.of(_awaitingDetachQueue);
    _awaitingDetachQueue.clear();
    if (waiting.isNotEmpty) {
      unawaited(_setAwaitingDetach(false));
    }
    final List<ManufacturingQueueItem> again = <ManufacturingQueueItem>[
      for (final _LabelJob job in waiting)
        if (_orderByNo(job.orderNo) case final Order order)
          _buildPrintJob(
            order,
            job.subItemIndex,
            order.items.length.toString().padLeft(2, '0'),
          ),
    ];
    _pendingPrintJobs.insertAll(0, again);
    Log.i(
      'Printer',
      'Reprint from the first label: ${again.length} not removed + '
          '${_pendingPrintJobs.length - again.length} waiting'
          '${state.isPrinterConnected ? '' : ' (printer still off)'}',
    );
    emit(state.copyWith(labelPrintPaused: false));
    unawaited(this._processPrintQueue());
  }

  /// Deletes the label at [position] of [FlowHubState.labelQueue]
  /// ([expected] is what the screen showed there; nothing happens when the
  /// queue has changed under it).
  void deleteLabelJob(int position, LabelQueueEntry expected) {
    if (FlowHubIdentity.role != FlowHubRole.leader) return;
    final List<LabelQueueEntry> queue = this._currentLabelQueue();
    if (position < 0 || position >= queue.length) return;
    if (!queue[position].sameJob(expected)) return;
    final int waitingCount = _awaitingDetachQueue.length;
    final bool hasInFlight = queue.any(
      (LabelQueueEntry e) => e.status == LabelQueueStatus.printing,
    );
    switch (expected.status) {
      case LabelQueueStatus.waitingRemoval:
        _awaitingDetachQueue.removeAt(position);
        if (_awaitingDetachQueue.isEmpty) {
          unawaited(_setAwaitingDetach(false));
        }
      case LabelQueueStatus.printing:
        // Not waited for once sent (see _processPrintQueue).
        _inFlightDropped = true;
      case LabelQueueStatus.queued:
        _pendingPrintJobs.removeAt(position - waitingCount - (hasInFlight ? 1 : 0));
        _recallPrintKeys.remove(
          '${expected.orderNo}#${expected.subItemIndex}',
        );
    }
    Log.i(
      'Printer',
      'Label ${expected.displayNo} ${expected.cups} deleted from the queue '
          '(${expected.status.name})',
    );
    unawaited(this._processPrintQueue());
  }

  /// Moves a waiting label from [from] to [to], both counted among the
  /// waiting (not yet printed) labels only.
  void moveQueuedLabel(int from, int to) {
    if (FlowHubIdentity.role != FlowHubRole.leader) return;
    if (from < 0 || from >= _pendingPrintJobs.length) return;
    final ManufacturingQueueItem job = _pendingPrintJobs.removeAt(from);
    final int target = to.clamp(0, _pendingPrintJobs.length);
    _pendingPrintJobs.insert(target, job);
    Log.i('Printer', 'Queued label moved ${from + 1} → ${target + 1}');
    this._refreshLabelQueue();
  }
}
