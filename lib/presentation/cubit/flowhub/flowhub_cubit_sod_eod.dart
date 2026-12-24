part of 'flowhub_cubit.dart';

/// SOD / EOD, leader only. Runs on signals, the same way for every store:
/// - SOD: an SOD signal opens the day. A store whose POS has none (Smaregi)
///   opens it with the first order while no day is open
///   ([_sodForOrder]).
/// - EOD: an EOD signal (Smaregi closing, 締め) closes the open day.
/// - EOD missed: the next day's SOD (signal or first order) closes the open
///   day first (autoClosed). Which day an order belongs to is counted from
///   [SodEodRules.cutoffHour] (05:00); nothing else uses the time.
///
/// SOD checks the store's devices (see [_runSodCheck]) while the leader
/// screen is dimmed; orders are never blocked. The store status
/// (PREPARING / OPEN / CLOSED) goes to the order channels (kiosk) on the
/// local broker.
///
/// EOD takes the finished orders (DONE / cancelled) off the board — this
/// replaces the midnight reboot. When orders are still in progress, staff
/// choose on the leader whether to DUMP them or carry them over to the next
/// day ([FlowHubCubitSodEodActions.resolveEodOpenOrders]). The EOD event
/// goes to Flow Cloud once they have chosen and the order sync has caught
/// up ([_publishEodAfterSync]). The board change reaches followers through
/// the normal order sync.
extension _FlowHubCubitSodEodExtension on FlowHubCubit {
  /// SOD device check: heartbeats arriving within this window count too
  /// (a device that just woke up).
  static const Duration _sodCheckWindow = Duration(seconds: 5);

  /// A heartbeat device is online when its last heartbeat is this recent
  /// (same as Device Management).
  static const Duration _heartbeatStaleAfter = Duration(seconds: 60);

  /// EOD: how long to wait for the order sync to catch up, and how often to
  /// look.
  static const Duration _eodSyncWait = Duration(minutes: 2);
  static const Duration _eodSyncPoll = Duration(seconds: 3);

  /// Leader start: loads the saved days, asks again for a choice left open
  /// before the restart, then listens for signals.
  Future<void> _startSodEod() async {
    final SodEodRecord record = (await _getSodEodRecord(null)).fold(
      (BaseException e) {
        Log.e('SodEod', 'Load failed: ${e.message}');
        return const SodEodRecord();
      },
      (SodEodRecord r) => r,
    );
    if (isClosed) return;
    _sodEod = record;
    _sodEodLoaded = true;
    final SodEodDay? current = record.current;
    Log.i(
      'SodEod',
      current == null
          ? 'No day yet (SOD on the first signal or order)'
          : 'Latest ${current.date} ${current.isOpen ? 'open' : 'closed'}'
              '${record.awaitingDecision == null ? '' : ', EOD '
                  '${record.awaitingDecision!.date} awaits a choice'}',
    );
    _emitEodPending();
    // The current status again (retained), in case the last one was lost.
    _publishStatus(
      current != null && current.isOpen ? StoreStatus.open : StoreStatus.closed,
      current?.date,
    );
    _sodEodSignalSubscription =
        _observeSodEodSignal().listen(_handleSodEodSignal);
  }

  void _publishStatus(String status, String? date) =>
      unawaited(_publishStoreStatus((status: status, date: date)));

  /// Every new order (kiosk and POS), before it is added: the day it
  /// belongs to must be open.
  /// 1. The open day is an earlier one (EOD never came): EOD, automatic.
  /// 2. No day open (SOD never came): SOD.
  void _sodForOrder(DateTime now) {
    if (!_sodEodLoaded) {
      Log.w('SodEod', 'Order before SOD / EOD loaded — no SOD check');
      return;
    }
    final SodEodDay? current = _sodEod.current;
    if (current != null && SodEodRules.isLeftOver(current, now)) {
      _eod(now, SodEodTrigger.auto);
    }
    if (_sodEod.current?.isOpen ?? false) return;
    _sod(
      now,
      SodEodTrigger.firstOrder,
      SodEodRules.dateForNewDay(now, _sodEod.current),
    );
  }

  /// A signal from the POS.
  /// - SOD: opens the day. An earlier day still open is closed first
  ///   (automatic EOD); the same day already open (opened by an order) is
  ///   left as it is.
  /// - EOD: closes the open day when the signal is for it or a later date.
  ///   A late EOD for a day already closed is only logged.
  /// - Anything else (canceled / edited closing, unknown type): logged.
  void _handleSodEodSignal(SodEodSignal signal) {
    if (isClosed) return;
    if (!_sodEodLoaded) {
      Log.w('SodEod', 'Signal before SOD / EOD loaded — ignored: $signal');
      return;
    }
    final DateTime now = DateTime.now();
    final SodEodDay? current = _sodEod.current;
    if (signal.opensDay) {
      if (current != null && current.isOpen) {
        final bool later = signal.date != null &&
            signal.date!.compareTo(current.date) > 0;
        if (!later && !SodEodRules.isLeftOver(current, now)) {
          Log.i('SodEod', 'SOD ignored (${current.date} already open): $signal');
          return;
        }
        _eod(now, SodEodTrigger.auto);
      }
      final SodEodDay? last = _sodEod.current;
      final String? date = signal.date;
      _sod(
        now,
        SodEodTrigger.signal,
        date != null && (last == null || date.compareTo(last.date) > 0)
            ? date
            : SodEodRules.dateForNewDay(now, last),
      );
      return;
    }
    if (signal.closesDay) {
      if (current == null || !current.isOpen) {
        Log.i('SodEod', 'EOD ignored (no day open): $signal');
        return;
      }
      if (!SodEodRules.eodCloses(current, signal.date)) {
        Log.i(
          'SodEod',
          'EOD ignored (for ${signal.date}, open day ${current.date}): '
              '$signal',
        );
        return;
      }
      _eod(now, SodEodTrigger.signal);
      return;
    }
    Log.i('SodEod', 'Signal ignored: $signal');
  }

  /// Opens the day, then runs the device check ([_runSodCheck]); the SOD
  /// event goes out with its result.
  void _sod(DateTime at, String by, String date) {
    final SodEodDay opened = SodEodDay(date: date, openedAt: at, openedBy: by);
    _sodEod = SodEodRecord(
      current: opened,
      awaitingDecision: _sodEod.awaitingDecision,
    );
    _saveSodEodInBackground();
    Log.i('SodEod', 'SOD $date by $by');
    unawaited(_runSodCheck(date));
  }

  /// SOD device check, with the leader screen dimmed:
  /// 1. Store status PREPARING.
  /// 2. Waits [_sodCheckWindow], then records every device of the store's
  ///    device list (Device Management): a heartbeat device is online when
  ///    seen within [_heartbeatStaleAfter]; label printer, Caye, Nudof and
  ///    the WLEDs by their connection status.
  /// 3. Saves it with the day, sends the SOD event, store status OPEN.
  Future<void> _runSodCheck(String date) async {
    emit(state.copyWith(sodInProgress: true));
    _publishStatus(StoreStatus.preparing, date);
    await Future<void>.delayed(_sodCheckWindow);
    if (isClosed) return;
    final DateTime now = DateTime.now();
    final Map<String, DateTime> seen = _getFleetSnapshot();
    final Map<String, bool> direct =
        _FlowHubCubitKnownDevicesExtension._directDeviceStatus(state);
    final List<SodDeviceCheck> devices = <SodDeviceCheck>[
      for (final String id in _knownDeviceIds)
        if (direct.containsKey(id))
          SodDeviceCheck(device: id, online: direct[id]!)
        else
          SodDeviceCheck(
            device: id,
            online: seen[id] != null &&
                now.difference(seen[id]!) <= _heartbeatStaleAfter,
            lastSeenAt: seen[id],
          ),
    ];
    final SodEodDay? current = _sodEod.current;
    if (current != null && current.date == date) {
      final SodEodDay checked = current.withDevices(devices);
      _sodEod = SodEodRecord(
        current: checked,
        awaitingDecision: _sodEod.awaitingDecision,
      );
      _saveSodEodInBackground();
      unawaited(_publishSodEodEvent((event: 'SOD', day: checked)));
      if (checked.isOpen) _publishStatus(StoreStatus.open, date);
    }
    final int offline = devices.where((SodDeviceCheck d) => !d.online).length;
    Log.i(
      'SodEod',
      'SOD $date device check: ${devices.length - offline} online, '
          '$offline offline',
    );
    emit(state.copyWith(sodInProgress: false));
  }

  /// EOD of the open day.
  /// 1. A choice still open from an earlier EOD is settled as carry-over
  ///    (its orders are counted again below).
  /// 2. Takes the finished orders off the board and saves (their sync rows
  ///    are kept).
  /// 3. No orders in progress: the EOD event goes out now. Otherwise the
  ///    day waits for staff's choice ([_emitEodPending]).
  void _eod(DateTime at, String by) {
    final SodEodDay? current = _sodEod.current;
    if (current == null || !current.isOpen) return;
    if (_sodEod.awaitingDecision != null) {
      Log.i('SodEod', 'Earlier EOD choice not made — carried over');
      unawaited(_resolveEod(EodOpenOrdersAction.carryOver, at));
    }
    final List<Order> finished =
        state.orders.where((Order o) => o.isFinished).toList();
    final List<Order> open =
        state.orders.where((Order o) => !o.isFinished).toList();
    final List<SubItem> finishedCups = <SubItem>[
      for (final Order o in finished) ...o.items,
    ];
    final EodSummary summary = EodSummary(
      finishedOrders: finished.length,
      cancelledOrders: finished.where((Order o) => o.isCancelled).length,
      dumpedCups: finishedCups.where((SubItem i) => i.isDumped).length,
      recalledCups: finishedCups.where((SubItem i) => i.isRecalled).length,
      openOrders: open.length,
    );
    final SodEodDay closed = current.close(
      at: at,
      by: by,
      summary: summary,
      openOrderNos: <String>[for (final Order o in open) o.orderNo],
    );
    emit(state.copyWith(orders: open));
    unawaited(_persistLiveOrdersNow());
    _publishStatus(StoreStatus.closed, closed.date);
    _sodEod = SodEodRecord(
      current: closed,
      awaitingDecision: closed.awaitsDecision ? closed : null,
    );
    _saveSodEodInBackground();
    Log.i(
      'SodEod',
      'EOD ${closed.date} by $by: ${summary.finishedOrders} finished '
          'order(s) off the board, ${summary.openOrders} in progress',
    );
    if (closed.awaitsDecision) {
      _emitEodPending();
    } else {
      unawaited(_publishEodAfterSync(closed));
    }
  }

  /// The orders of the EOD awaiting a choice that are still in progress.
  List<Order> _eodOpenOrders(SodEodDay day) => state.orders
      .where((Order o) => !o.isFinished && day.openOrderNos.contains(o.orderNo))
      .toList();

  /// Shows (or clears) the EOD choice on the leader. When its orders all
  /// finished meanwhile there is nothing left to choose: carried over.
  void _emitEodPending() {
    final SodEodDay? pending = _sodEod.awaitingDecision;
    if (pending == null) {
      emit(state.copyWith(eodOpenOrderCount: 0, eodPendingDate: null));
      return;
    }
    final int count = _eodOpenOrders(pending).length;
    if (count == 0) {
      unawaited(_resolveEod(EodOpenOrdersAction.carryOver, DateTime.now()));
      return;
    }
    emit(state.copyWith(eodOpenOrderCount: count, eodPendingDate: pending.date));
  }

  /// NEW / BREW / CALL: the stage of [cup] when its order is DUMPed at EOD
  /// (a cup still NEW wasted no drink).
  String _eodDumpStage(SubItem cup) => switch (cup.tab) {
        OrderTab.newOrder => 'NEW',
        OrderTab.brew => 'BREW',
        OrderTab.call => 'CALL',
        OrderTab.done => 'DONE',
      };

  /// Applies staff's choice to the EOD awaiting one, then sends its EOD
  /// event.
  /// - DUMP: the order is DUMPed now ([Order.dumpedAt]) and goes to DONE;
  ///   every cup is marked DUMP with the reason EOD ([eodDumpReasonCode]),
  ///   since EOD itself is the reason and nobody is left to mark cups. The
  ///   orders are saved (synced to Flow Manager) like that, then taken off
  ///   the board like every other finished order at EOD. Their labels and
  ///   queued Caye cups are dropped, and the pickup table gets ORDER_DUMP
  ///   for a CALL order.
  /// - Carry over: the orders stay on the board as they are.
  Future<void> _resolveEod(String action, DateTime at) async {
    SodEodDay? pending = _sodEod.awaitingDecision;
    if (pending == null) return;
    final List<Order> targets = _eodOpenOrders(pending);
    if (action == EodOpenOrdersAction.dump && targets.isNotEmpty) {
      final Set<String> numbers = <String>{
        for (final Order o in targets) o.orderNo,
      };
      for (final Order o in targets) {
        this._dropLabelJobs(o.orderNo, reason: 'EOD DUMP');
        for (int i = _manufacturingQueue.length - 1; i > 0; i--) {
          if (_manufacturingQueue[i].orderNo == o.orderNo) {
            _manufacturingQueue.removeAt(i);
          }
        }
        if (o.currentTab == OrderTab.call) {
          unawaited(_notifyOrderDump(o.displayNumber));
        }
      }
      int dumpedCups = 0;
      emit(state.copyWith(
        orders: <Order>[
          for (final Order o in state.orders)
            if (numbers.contains(o.orderNo))
              o.copyWith(
                stateEnteredAt: at,
                dumpedAt: at,
                // Path EOD; only drinks already in BREW or CALL were made
                // (a NEW cup wasted no drink).
                dumpPath: Order.dumpPathEod,
                dumpedCupCount: o.items
                    .where((SubItem i) =>
                        !i.isFood &&
                        !i.isDumped &&
                        (i.tab == OrderTab.brew || i.tab == OrderTab.call))
                    .length,
                items: <SubItem>[
                  for (final SubItem i in o.items)
                    if (i.isDumped)
                      i
                    else
                      (() {
                        dumpedCups++;
                        return i.copyWith(
                          status: OrderStatus.pickedUp,
                          dumpedAt: at,
                          dumpedBy: FlowHubIdentity.deviceId,
                          dumpReason: eodDumpReasonCode,
                          // The cup's stage at the EOD DUMP.
                          dumpStage: _eodDumpStage(i),
                        );
                      })(),
                ],
              )
            else
              o,
        ],
        manufacturingQueueLength: _manufacturingQueue.length,
      ));
      // Saved (and synced) as DUMP first, then off the board.
      await _persistLiveOrdersNow();
      if (isClosed) return;
      emit(state.copyWith(
        orders: state.orders
            .where((Order o) => !numbers.contains(o.orderNo))
            .toList(),
      ));
      await _persistLiveOrdersNow();
      if (isClosed) return;
      final EodSummary? summary = pending.summary;
      if (summary != null) {
        pending = pending.withSummary(EodSummary(
          finishedOrders: summary.finishedOrders + targets.length,
          cancelledOrders: summary.cancelledOrders,
          dumpedCups: summary.dumpedCups + dumpedCups,
          recalledCups: summary.recalledCups,
          openOrders: summary.openOrders,
        ));
      }
    }
    final SodEodDay decided = pending.decide(action, at);
    _sodEod = SodEodRecord(
      current: _sodEod.current?.date == pending.date &&
              !(_sodEod.current?.isOpen ?? true)
          ? decided
          : _sodEod.current,
    );
    _saveSodEodInBackground();
    unawaited(_publishEodAfterSync(decided));
    Log.i(
      'SodEod',
      'EOD ${pending.date}: ${targets.length} order(s) in progress → $action',
    );
    emit(state.copyWith(eodOpenOrderCount: 0, eodPendingDate: null));
  }

  /// Sends the EOD event once the order sync has caught up: waits until no
  /// order is left to sync, at most [_eodSyncWait], and records how many
  /// were still left (unsyncedOrders).
  Future<void> _publishEodAfterSync(SodEodDay day) async {
    final DateTime deadline = DateTime.now().add(_eodSyncWait);
    int pending = 0;
    while (true) {
      pending = (await _getPendingOrderSyncCount(null)).fold(
        (BaseException e) {
          Log.w('SodEod', 'Sync count failed: ${e.message}');
          return -1;
        },
        (int count) => count,
      );
      if (isClosed) return;
      if (pending <= 0 || !DateTime.now().isBefore(deadline)) break;
      await Future<void>.delayed(_eodSyncPoll);
      if (isClosed) return;
    }
    // Unknown (the count failed): left out.
    final SodEodDay withSync = day.summary == null || pending < 0
        ? day
        : day.withSummary(day.summary!.withUnsyncedOrders(pending));
    if (_sodEod.current?.date == withSync.date && !_sodEod.current!.isOpen) {
      _sodEod = SodEodRecord(
        current: withSync,
        awaitingDecision: _sodEod.awaitingDecision,
      );
      _saveSodEodInBackground();
    }
    unawaited(_publishSodEodEvent((event: 'EOD', day: withSync)));
    Log.i(
      'SodEod',
      'EOD ${day.date} event: ${pending < 0 ? 'sync count unknown' : '$pending order(s) not synced'}',
    );
  }

  /// Saves one after another, so an older record can't overwrite a newer
  /// one.
  void _saveSodEodInBackground() {
    final SodEodRecord record = _sodEod;
    _sodEodSave = _sodEodSave.then((_) async {
      (await _saveSodEodRecord(record)).fold(
        (BaseException e) => Log.e('SodEod', 'Save failed: ${e.message}'),
        (_) {},
      );
    });
  }
}

/// EOD choice on the leader screen.
extension FlowHubCubitSodEodActions on FlowHubCubit {
  /// Staff's choice for the orders still in progress at EOD: [dump] marks
  /// them DUMP and takes them off the board; otherwise they are carried
  /// over to the next day. Leader only.
  Future<void> resolveEodOpenOrders({required bool dump}) {
    if (FlowHubIdentity.role != FlowHubRole.leader) return Future<void>.value();
    return _resolveEod(
      dump ? EodOpenOrdersAction.dump : EodOpenOrdersAction.carryOver,
      DateTime.now(),
    );
  }
}
