part of 'flowhub_cubit.dart';

/// RECALL: a CALL or DONE cup sent back to BREW to be remade, one cup at a
/// time. Food is not recalled (decided later).
///
/// - QR: the cup's label scanned [_recallScansNeeded] times on the QR
///   reader (Call) within [_recallScanWindow] while the cup is CALL or
///   DONE. The complete scan that moves a BREW cup to CALL is not counted.
///   Each scan shows its progress on the cup (RECALL 1/3).
/// - Manual: staff long-press the cup's status label on FlowHub.
///
/// A recalled cup goes back to BREW with a new [RecallRecord]; its label
/// prints ahead of the other queued labels (recalled labels in recall
/// order), the pickup table drops the order (ORDER_RECALL), and the board
/// shows it in progress again. The next complete scan (or manual CALL)
/// closes the round, and ORDER_READY brings the order back to the table.
/// Until then staff can cancel the RECALL, which puts the cup back where it
/// was.
///
/// Leader only; a follower asks the leader (`recall_item`,
/// `cancel_recall`, `recall_reason`).
extension _FlowHubCubitRecallExtension on FlowHubCubit {
  /// Scans within [_recallScanWindow] that recall a cup.
  static const int _recallScansNeeded = FlowHubCubit.recallScansNeeded;

  /// How long the scans of one RECALL may take, counted from the first.
  static const Duration _recallScanWindow = FlowHubCubit.recallScanWindow;

  /// Whether a complete scan of [order]'s cup at [index] counts toward a
  /// RECALL instead of completing it: the cup is CALL or DONE, not food,
  /// and the order was not cancelled.
  bool _isRecallScanTarget(Order order, int index) {
    if (order.isCancelled) return false;
    if (index < 0 || index >= order.items.length) return false;
    final SubItem item = order.items[index];
    if (item.isFood) return false;
    return item.tab == OrderTab.call || item.tab == OrderTab.done;
  }

  /// Counts one RECALL scan of [order]'s cup at [index] from [source] (the
  /// QR reader); the [_recallScansNeeded]th scan within the window recalls
  /// it. Returns the scan's place in the count (1 ~ [_recallScansNeeded]).
  // void _countRecallScan(Order order, int index, String source) {
  int _countRecallScan(Order order, int index, String source) {
    final SubItem item = order.items[index];
    final DateTime now = DateTime.now();
    final DateTime? firstAt = item.recallScanAt;
    final bool inWindow = firstAt != null &&
        item.recallScanCount > 0 &&
        now.difference(firstAt) <= _recallScanWindow;
    final int count = (inWindow ? item.recallScanCount : 0) + 1;
    final String key = _recallScanKey(order.orderNo, index);
    if (count >= _recallScansNeeded) {
      _recallScanTimers.remove(key)?.cancel();
      Log.i(
        'FlowHub',
        'Order ${order.displayNumber} cup #${index + 1} scanned '
            '$count times — RECALL',
      );
      _recallCup(
        order.orderNo,
        index,
        method: RecallRecord.methodQr,
        by: source.isEmpty ? null : source,
      );
      // return;
      return count;
    }
    final DateTime windowStart = inWindow ? firstAt : now;
    _updateSubItemByIndex(
      order.orderNo,
      index,
      (SubItem s) => s.copyWith(
        recallScanCount: count,
        recallScanAt: windowStart,
      ),
    );
    Log.i(
      'FlowHub',
      'Order ${order.displayNumber} cup #${index + 1} RECALL scan '
          '$count/$_recallScansNeeded',
    );
    // Clears the progress once the window has passed without a RECALL.
    _recallScanTimers.remove(key)?.cancel();
    _recallScanTimers[key] = Timer(
      _recallScanWindow - now.difference(windowStart),
      () {
        _recallScanTimers.remove(key);
        if (isClosed) return;
        final Order? current = _orderByNo(order.orderNo);
        if (current == null || index >= current.items.length) return;
        final SubItem cup = current.items[index];
        if (cup.recallScanAt != windowStart) return;
        _updateSubItemByIndex(
          order.orderNo,
          index,
          (SubItem s) => s.copyWith(recallScanCount: 0, recallScanAt: null),
        );
      },
    );
    return count;
  }

  String _recallScanKey(String orderNo, int index) => '$orderNo#$index';

  /// Sends [orderNo]'s CALL / DONE cup at [index] back to BREW to be
  /// remade (see the extension doc). [by] is the QR reader or this Hub.
  void _recallCup(
    String orderNo,
    int index, {
    required String method,
    String? by,
  }) {
    final Order? order = _orderByNo(orderNo);
    if (order == null || !_isRecallScanTarget(order, index)) return;
    final SubItem item = order.items[index];
    final RecallRecord record = RecallRecord(
      recalledAt: DateTime.now(),
      recalledBy: by,
      method: method,
      fromStage: item.tab == OrderTab.done ? 'DONE' : 'CALL',
    );
    _updateSubItemByIndex(
      orderNo,
      index,
      (SubItem s) => _subItemForBrewTab(s).copyWith(
        recalls: <RecallRecord>[...s.recalls, record],
        recallScanCount: 0,
        recallScanAt: null,
        stage: ProductionStage.none,
      ),
      extraLog: 'RECALL (${record.method}) from ${record.fromStage}',
    );
    _enqueueRecallLabel(orderNo, index);
    unawaited(_notifyOrderRecall((
      orderNo: order.displayNumber,
      seq: index + 1,
      menuName: item.menuName,
    )));
    Log.i(
      'FlowHub',
      'Order ${order.displayNumber} cup #${index + 1} recalled '
          '(${record.method}, from ${record.fromStage}, round '
          '${item.recalls.length + 1})',
    );
  }

  /// Puts the label of [orderNo]'s cup at [index] ahead of the other
  /// queued labels, behind the labels recalled before it. A label already
  /// out at the printer stays first: this one prints once it is removed.
  void _enqueueRecallLabel(String orderNo, int index) {
    final Order? order = _orderByNo(orderNo);
    if (order == null) return;
    final String totSeq = order.items.length.toString().padLeft(2, '0');
    final ManufacturingQueueItem job = _buildPrintJob(order, index, totSeq);
    int insertAt = 0;
    while (insertAt < _pendingPrintJobs.length &&
        _recallPrintKeys.contains(_recallScanKey(
          _pendingPrintJobs[insertAt].orderNo,
          _pendingPrintJobs[insertAt].subItemIndex,
        ))) {
      insertAt++;
    }
    _pendingPrintJobs.insert(insertAt, job);
    _recallPrintKeys.add(_recallScanKey(orderNo, index));
    Log.i(
      'Printer',
      'RECALL label ${order.displayNumber} #${index + 1} queued at '
          '${insertAt + 1}/${_pendingPrintJobs.length}',
    );
    unawaited(this._processPrintQueue());
  }

  /// [s]'s RECALL rounds with the open round's making started now by
  /// [by]: the reprinted label was peeled. Unchanged when no round is open
  /// or its start is already set (the first peel counts).
  List<RecallRecord> _recallsWithRoundStarted(SubItem s, String? by) {
    if (!s.isBeingRemade || s.recalls.last.brewStartedAt != null) {
      return s.recalls;
    }
    return <RecallRecord>[
      ...s.recalls.sublist(0, s.recalls.length - 1),
      s.recalls.last.copyWith(brewStartedAt: DateTime.now(), brewStartedBy: by),
    ];
  }

  /// Closes [s]'s open RECALL round: the remade cup is complete (complete
  /// scan or manual CALL) by [by] now. [s] unchanged when no round is open.
  SubItem _closeRecallRound(SubItem s, String? by) {
    if (!s.isBeingRemade) return s;
    return s.copyWith(
      recalls: <RecallRecord>[
        ...s.recalls.sublist(0, s.recalls.length - 1),
        s.recalls.last.copyWith(
          brewCompletedAt: DateTime.now(),
          brewCompletedBy: by,
        ),
      ],
    );
  }
}

/// Public RECALL actions (status label long-press and the RECALL popup).
extension FlowHubCubitRecallActions on FlowHubCubit {
  /// Recalls the CALL / DONE cup at [subItemIndex] by hand.
  void recallItem(String orderNo, int subItemIndex) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('recall_item', <String, dynamic>{
        'orderNo': orderNo,
        'subItemIndex': subItemIndex,
      });
      return;
    }
    _recallCup(
      orderNo,
      subItemIndex,
      method: RecallRecord.methodManual,
      by: FlowHubIdentity.deviceId,
    );
  }

  /// Cancels the open RECALL of the cup at [subItemIndex] (recalled by
  /// mistake): the cup goes back to CALL or DONE, its RECALL label is
  /// dropped, and a CALL cup goes back to the pickup table.
  void cancelRecall(String orderNo, int subItemIndex) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('cancel_recall', <String, dynamic>{
        'orderNo': orderNo,
        'subItemIndex': subItemIndex,
      });
      return;
    }
    final Order? order = _orderByNo(orderNo);
    if (order == null) return;
    if (subItemIndex < 0 || subItemIndex >= order.items.length) return;
    final SubItem item = order.items[subItemIndex];
    if (!item.isBeingRemade) return;
    final OrderTab backTo =
        item.lastRecall!.fromStage == 'DONE' ? OrderTab.done : OrderTab.call;
    _updateSubItemByIndex(
      orderNo,
      subItemIndex,
      // (SubItem s) => _subItemForTab(
      //   s.copyWith(recalls: s.recalls.sublist(0, s.recalls.length - 1)),
      //   backTo,
      // ),
      // The cancelled round is kept for audit (with its cancelledAt), and
      // is not counted as a RECALL.
      (SubItem s) => _subItemForTab(
        s.copyWith(
          recalls: s.recalls.sublist(0, s.recalls.length - 1),
          cancelledRecalls: <RecallRecord>[
            ...s.cancelledRecalls,
            s.recalls.last.copyWith(cancelledAt: DateTime.now()),
          ],
        ),
        backTo,
      ),
      extraLog: 'RECALL cancelled',
    );
    _recallPrintKeys.remove(this._recallScanKey(orderNo, subItemIndex));
    this._dropLabelJobs(
      orderNo,
      subItemIndex: subItemIndex,
      reason: 'RECALL cancelled',
    );
    if (backTo == OrderTab.call) {
      unawaited(this._autoSendOrderReady(orderNo, subItemIndex));
    }
    Log.i(
      'FlowHub',
      'Order ${order.displayNumber} cup #${subItemIndex + 1} RECALL '
          'cancelled — back to ${backTo.label}',
    );
  }

  /// Records why the cup at [subItemIndex] was recalled (its latest round)
  /// and by whom. [note] is kept only for [RecallReason.other].
  void saveRecallReason(
    String orderNo,
    int subItemIndex, {
    required RecallReason reason,
    String? note,
    String? staff,
  }) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('recall_reason', <String, dynamic>{
        'orderNo': orderNo,
        'subItemIndex': subItemIndex,
        'reason': reason.code,
        if (note != null) 'note': note,
        if (staff != null) 'staff': staff,
      });
      return;
    }
    final Order? order = _orderByNo(orderNo);
    if (order == null) return;
    if (subItemIndex < 0 || subItemIndex >= order.items.length) return;
    if (!order.items[subItemIndex].isRecalled) return;
    final String? trimmedNote =
        reason == RecallReason.other ? note?.trim() : null;
    final String? trimmedStaff = staff?.trim();
    _updateSubItemByIndex(
      orderNo,
      subItemIndex,
      (SubItem s) => s.copyWith(
        recalls: <RecallRecord>[
          ...s.recalls.sublist(0, s.recalls.length - 1),
          s.recalls.last.copyWith(
            reason: reason.code,
            note: trimmedNote == null || trimmedNote.isEmpty
                ? null
                : trimmedNote,
            staff: trimmedStaff == null || trimmedStaff.isEmpty
                ? null
                : trimmedStaff,
          ),
        ],
      ),
    );
    Log.i(
      'FlowHub',
      'Order $orderNo cup #${subItemIndex + 1} RECALL reason ${reason.code}',
    );
  }

  /// Handles a follower's RECALL request on the leader; false when [sync]
  /// is not a RECALL request.
  bool _handleRecallSyncRequest(String sync, Map<String, dynamic> params) {
    final String orderNo = params['orderNo']?.toString() ?? '';
    final int? subItemIndex = (params['subItemIndex'] as num?)?.toInt();
    switch (sync) {
      case 'recall_item':
        if (orderNo.isNotEmpty && subItemIndex != null) {
          recallItem(orderNo, subItemIndex);
        }
        return true;
      case 'cancel_recall':
        if (orderNo.isNotEmpty && subItemIndex != null) {
          cancelRecall(orderNo, subItemIndex);
        }
        return true;
      case 'recall_reason':
        final RecallReason? reason =
            RecallReason.fromCode(params['reason']?.toString());
        if (orderNo.isNotEmpty && subItemIndex != null && reason != null) {
          saveRecallReason(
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
