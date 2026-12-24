part of 'flowhub_cubit.dart';

/// DUMP: a picked-up cup that was thrown away. The cup stays DONE; only its
/// dump fields mark it (see [SubItem.dumpedAt]), and the order stays DONE.
///
/// Always two steps, however the order got there:
/// 1. DUMP is processed for the order ([Order.dumpedAt]): its label reads
///    DUMP, its cups stay DONE.
/// 2. In that order, staff tap a DONE cup to mark it DUMP, and tap it again
///    to record the reason.
///
/// How DUMP is processed for an order:
/// - Manual: staff swipe a DONE order right ([FlowHubCubitDumpActions.dumpOrder]).
/// - Automatic: an order that has waited in CALL past the DUMP time is
///   marked [Order.dumpDueAt] (shown as DUMP, dropped from the board, and
///   ORDER_DUMP goes to the pickup table). DUMP is processed when it then
///   reaches DONE (cups cleared from the table, or moved by hand).
/// - EOD: DUMP chosen for the orders still in progress marks them the same
///   way (see flowhub_cubit_sod_eod.dart).
///
/// Leader only; a follower asks the leader (`dump_order`, `dump_item`,
/// `undo_dump_item`, `dump_reason`).
extension _FlowHubCubitDumpExtension on FlowHubCubit {
  /// How often the leader looks for CALL orders past the DUMP time.
  static const Duration _dumpCheckInterval = Duration(seconds: 10);

  void _startDumpCheck() {
    _dumpCheckTimer?.cancel();
    _dumpCheckTimer = Timer.periodic(
      _dumpCheckInterval,
      (_) => unawaited(_checkDumpDue()),
    );
  }

  /// Marks every CALL order that entered CALL more than the DUMP time ago
  /// as due for DUMP, and tells the pickup table about each one.
  Future<void> _checkDumpDue() async {
    if (isClosed) return;
    final StoreOperationSettings settings =
        (await _getStoreOperationSettings(null)).fold(
      (_) => const StoreOperationSettings(),
      (StoreOperationSettings s) => s,
    );
    if (isClosed) return;
    final DateTime now = DateTime.now();
    final List<String> due = <String>[];
    final List<Order> updated = state.orders.map((Order o) {
      if (o.isDumpDue || o.isCancelled || o.currentTab != OrderTab.call) {
        return o;
      }
      final DateTime? enteredAt = o.stateEnteredAt;
      if (enteredAt == null || now.difference(enteredAt) < settings.dumpAfter) {
        return o;
      }
      due.add(o.displayNumber);
      return o.copyWith(dumpDueAt: now);
    }).toList();
    if (due.isEmpty) return;
    emit(state.copyWith(orders: updated));
    for (final String number in due) {
      Log.i(
        'FlowHub',
        'Order $number passed the DUMP time '
            '(${settings.dumpAfterMinutes} min in CALL)',
      );
      unawaited(_notifyOrderDump(number));
    }
  }

  /// Applied on every order tab change (see [_restampIfTabChanged]):
  /// 1. A DUMP order taken back out of DONE by hand is no longer DUMP. One
  ///    that left DONE because a cup was recalled (a late customer's
  ///    remake) keeps every DUMP field: the wasted drinks stay in the
  ///    reports, and the remake is recorded in the cup's recalls.
  /// 2. An order due for DUMP that reaches DONE (cups cleared): DUMP is
  ///    processed now — the time staff cleared it (its cups stay DONE until
  ///    staff mark them), path AUTO, counting the drinks that were still in
  ///    CALL. One that goes back before CALL, or is cancelled, is no longer
  ///    due (unless DUMP was already processed).
  /// The DUMP time passing only sets dumpDueAt ([_checkDumpDue]); dumpedAt
  /// is set only here (clearance), on the swipe, or at EOD.
  Order _applyDumpOnTabChange(Order oldOrder, Order newOrder) {
    final OrderTab tab = newOrder.currentTab;
    // if (newOrder.isDumped && tab != OrderTab.done) {
    //   newOrder = newOrder.copyWith(dumpedAt: null);
    // }
    if (newOrder.isDumped && tab != OrderTab.done && newOrder.isDumpActive) {
      newOrder = newOrder.copyWith(
        dumpedAt: null,
        dumpPath: null,
        dumpedCupCount: null,
      );
    }
    if (!oldOrder.isDumpDue) return newOrder;
    if (tab == OrderTab.call) return newOrder;
    if (tab == OrderTab.done && !newOrder.isCancelled) {
      // Log.i(
      //   'FlowHub',
      //   'Order ${newOrder.displayNumber} cleared after the DUMP time '
      //       '— DUMP (cups stay DONE until staff mark them)',
      // );
      // return newOrder.isDumped
      //     ? newOrder
      //     : newOrder.copyWith(dumpedAt: DateTime.now());
      if (newOrder.isDumped) return newOrder;
      final int leftOnTable = oldOrder.items
          .where((SubItem i) => !i.isFood && i.tab == OrderTab.call)
          .length;
      Log.i(
        'FlowHub',
        'Order ${newOrder.displayNumber} cleared after the DUMP time '
            '— DUMP AUTO, $leftOnTable drink(s) left on the table '
            '(cups stay DONE until staff mark them)',
      );
      return newOrder.copyWith(
        dumpedAt: DateTime.now(),
        dumpPath: Order.dumpPathAuto,
        dumpedCupCount: leftOnTable,
      );
    }
    // return newOrder.copyWith(dumpDueAt: null);
    return newOrder.isDumped ? newOrder : newOrder.copyWith(dumpDueAt: null);
  }

  /// The DONE cup at [subItemIndex] of [orderNo], or null when there is no
  /// such cup, it is not DONE, or the order was cancelled.
  SubItem? _doneCup(String orderNo, int subItemIndex) {
    final Order? order = _orderByNo(orderNo);
    if (order == null || order.isCancelled) return null;
    if (subItemIndex < 0 || subItemIndex >= order.items.length) return null;
    final SubItem item = order.items[subItemIndex];
    return item.tab == OrderTab.done ? item : null;
  }
}

/// Public DUMP actions (DONE / DUMP label on each cup and the DUMP popup).
extension FlowHubCubitDumpActions on FlowHubCubit {
  /// Marks a DONE order DUMP (swiped right in DONE): its label reads DUMP,
  /// its cups stay DONE until staff mark the ones thrown away.
  void dumpOrder(String orderNo) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('dump_order', <String, dynamic>{'orderNo': orderNo});
      return;
    }
    final Order? order = _orderByNo(orderNo);
    if (order == null ||
        order.isCancelled ||
        order.isDumped ||
        order.currentTab != OrderTab.done) {
      return;
    }
    // emit(state.copyWith(
    //   orders: state.orders
    //       .map((Order o) =>
    //           o.orderNo == orderNo ? o.copyWith(dumpedAt: DateTime.now()) : o)
    //       .toList(),
    // ));
    // The order is DONE: every drink of it counts as thrown away.
    final int drinks = order.items.where((SubItem i) => !i.isFood).length;
    emit(state.copyWith(
      orders: state.orders
          .map((Order o) => o.orderNo == orderNo
              ? o.copyWith(
                  dumpedAt: DateTime.now(),
                  dumpPath: Order.dumpPathManual,
                  dumpedCupCount: drinks,
                )
              : o)
          .toList(),
    ));
    Log.i('FlowHub', 'Order ${order.displayNumber} marked DUMP (swiped, $drinks drink(s))');
  }

  /// Marks the DONE cup at [subItemIndex] as DUMP (its DONE label tapped),
  /// only in an order marked DUMP.
  void dumpItem(String orderNo, int subItemIndex) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('dump_item', <String, dynamic>{
        'orderNo': orderNo,
        'subItemIndex': subItemIndex,
      });
      return;
    }
    final SubItem? item = _doneCup(orderNo, subItemIndex);
    if (item == null || item.isDumped) return;
    if (!(_orderByNo(orderNo)?.isDumped ?? false)) return;
    _updateSubItemByIndex(
      orderNo,
      subItemIndex,
      (SubItem s) => s.copyWith(
        dumpedAt: DateTime.now(),
        dumpedBy: FlowHubIdentity.deviceId,
      ),
    );
    Log.i('FlowHub', 'Order $orderNo cup #${subItemIndex + 1} marked DUMP');
  }

  /// Turns the cup at [subItemIndex] back to plain DONE ("Back to DONE" in
  /// the DUMP popup), dropping its reason too. When no DUMP cup is left,
  /// the order goes back to plain DONE as well.
  void undoDumpItem(String orderNo, int subItemIndex) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('undo_dump_item', <String, dynamic>{
        'orderNo': orderNo,
        'subItemIndex': subItemIndex,
      });
      return;
    }
    final SubItem? item = _doneCup(orderNo, subItemIndex);
    if (item == null || !item.isDumped) return;
    _updateSubItemByIndex(
      orderNo,
      subItemIndex,
      (SubItem s) => s.copyWith(
        dumpedAt: null,
        dumpedBy: null,
        dumpReason: null,
        dumpNote: null,
        dumpStaff: null,
      ),
    );
    Log.i('FlowHub', 'Order $orderNo cup #${subItemIndex + 1} back to DONE');
    // The last DUMP cup back to DONE: nothing in the order was thrown away,
    // so the order is no longer DUMP either (also undoes a DUMP swipe made
    // by mistake).
    final Order? order = _orderByNo(orderNo);
    if (order != null &&
        order.isDumped &&
        !order.items.any((SubItem i) => i.isDumped)) {
      emit(state.copyWith(
        orders: state.orders
            .map((Order o) =>
                o.orderNo == orderNo
                    // ? o.copyWith(dumpedAt: null, dumpDueAt: null)
                    ? o.copyWith(
                        dumpedAt: null,
                        dumpDueAt: null,
                        dumpPath: null,
                        dumpedCupCount: null,
                      )
                    : o)
            .toList(),
      ));
      Log.i('FlowHub', 'Order ${order.displayNumber} back to DONE');
    }
  }

  /// Records why the DUMP cup at [subItemIndex] was dumped and by whom.
  /// [note] is kept only for [DumpReason.other].
  void saveDumpReason(
    String orderNo,
    int subItemIndex, {
    required DumpReason reason,
    String? note,
    String? staff,
  }) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('dump_reason', <String, dynamic>{
        'orderNo': orderNo,
        'subItemIndex': subItemIndex,
        'reason': reason.code,
        if (note != null) 'note': note,
        if (staff != null) 'staff': staff,
      });
      return;
    }
    final SubItem? item = _doneCup(orderNo, subItemIndex);
    if (item == null || !item.isDumped) return;
    final String? trimmedNote = reason == DumpReason.other ? note?.trim() : null;
    final String? trimmedStaff = staff?.trim();
    _updateSubItemByIndex(
      orderNo,
      subItemIndex,
      (SubItem s) => s.copyWith(
        dumpReason: reason.code,
        dumpNote:
            trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote,
        dumpStaff:
            trimmedStaff == null || trimmedStaff.isEmpty ? null : trimmedStaff,
      ),
    );
    Log.i(
      'FlowHub',
      'Order $orderNo cup #${subItemIndex + 1} DUMP reason ${reason.code}',
    );
  }

  /// Handles a follower's DUMP request on the leader; false when [sync] is
  /// not a DUMP request.
  bool _handleDumpSyncRequest(String sync, Map<String, dynamic> params) {
    final String orderNo = params['orderNo']?.toString() ?? '';
    final int? subItemIndex = (params['subItemIndex'] as num?)?.toInt();
    switch (sync) {
      case 'dump_order':
        if (orderNo.isNotEmpty) {
          dumpOrder(orderNo);
        }
        return true;
      case 'dump_item':
        if (orderNo.isNotEmpty && subItemIndex != null) {
          dumpItem(orderNo, subItemIndex);
        }
        return true;
      case 'undo_dump_item':
        if (orderNo.isNotEmpty && subItemIndex != null) {
          undoDumpItem(orderNo, subItemIndex);
        }
        return true;
      case 'dump_reason':
        final DumpReason? reason =
            DumpReason.fromCode(params['reason']?.toString());
        if (orderNo.isNotEmpty && subItemIndex != null && reason != null) {
          saveDumpReason(
            orderNo,
            subItemIndex,
            reason: reason,
            note: params['note']?.toString(),
            staff: params['staff']?.toString(),
          );
        }
        return true;
      default:
        return false;
    }
  }
}
