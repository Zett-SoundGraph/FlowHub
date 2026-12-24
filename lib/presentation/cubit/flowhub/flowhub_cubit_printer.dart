part of 'flowhub_cubit.dart';

extension _FlowHubCubitPrinterExtension on FlowHubCubit {
  /// Processes one job from the pending print queue. Does NOT recurse to the
  /// next job on its own — the printer only holds one label at a time, so
  /// the next job is only printed once [FlowHubCubit._handlePrinterStatus] sees
  /// this one physically peeled off (DETACHED). Printing ahead of that would
  /// let a single peel promote more than one sub-item to BREW, since the
  /// next label would already be sitting in [_awaitingDetachQueue] before
  /// the operator ever touched it.
  /// 1. Return early if already printing, queue is empty, or a previously
  ///    printed label is still awaiting its DETACHED signal — the printer
  ///    only holds one label at a time, so starting the next print before
  ///    the current one is physically removed would let two jobs sit in
  ///    [_awaitingDetachQueue] at once with nothing but print order to tell
  ///    them apart.
  /// 2. Resolve menu name, sequence numbers, recipe, and dispenser data for the task
  /// 3. Capture [OrderLabelWidget] to PNG bytes via [ScreenshotController]
  /// 4. Send bytes to [_printLabel] use case and log the result
  Future<void> _processPrintQueue() async {
    // Every queue change ends up here: keep the Label Queue screen current.
    this._refreshLabelQueue();
    // if (_isPrinting || _pendingPrintJobs.isEmpty || _awaitingDetachQueue.isNotEmpty) {
    // Also waits while printing is stopped (printer lost or a label failed,
    // see flowhub_cubit_label_queue.dart). Not gated on the connection
    // flag itself: a missed CONNECTED would then block printing for good,
    // while a label sent to an off printer just fails and stops printing.
    if (_isPrinting ||
        _pendingPrintJobs.isEmpty ||
        _awaitingDetachQueue.isNotEmpty ||
        state.labelPrintPaused) {
      return;
    }

    _isPrinting = true;
    final task = _pendingPrintJobs.removeAt(0);
    // No longer waiting: a RECALL label (if it was one) is printing now.
    _recallPrintKeys.remove('${task.orderNo}#${task.subItemIndex}');
    // Tag the label so the printer's printed report can be matched to it.
    _nextLabelId = _nextLabelId % 255 + 1;
    final int labelId = _nextLabelId;
    _inFlightPrintJob = task;
    _inFlightLabelId = labelId;
    _inFlightDropped = false;
    _earlyPrintedLabelId = null;
    this._refreshLabelQueue();

    final orderIndex = state.orders.indexWhere((o) => o.orderNo == task.orderNo);
    final subItem = orderIndex != -1 && task.subItemIndex < state.orders[orderIndex].items.length
        ? state.orders[orderIndex].items[task.subItemIndex]
        : null;
    final menuName = subItem?.menuName ?? '';
    // Every item on this label: one drink, or up to two food items.
    final List<int> group = orderIndex != -1
        ? state.orders[orderIndex].labelGroupOf(task.subItemIndex)
        : <int>[task.subItemIndex];
    final List<String> groupMenus = <String>[
      for (final int index in group)
        if (orderIndex != -1 && index < state.orders[orderIndex].items.length)
          state.orders[orderIndex].items[index].menuName,
    ];

    // final String seq = (task.subItemIndex + 1).toString().padLeft(2, '0');
    // A food pair shows both numbers, e.g. 02-03.
    final String seq = group
        .map((int index) => (index + 1).toString().padLeft(2, '0'))
        .join('-');
    final String totSeq = orderIndex != -1
        ? state.orders[orderIndex].items.length.toString().padLeft(2, '0')
        : '01';

    // The label never prints recipe data (unlike the order-list tags/recipe
    // popup) — just the customer's actual added-beyond-default options, in
    // "{name} {volume}g[ x{count}]" form (see GetLabelOptionsUseCase).
    final ingredients = labelOptionsFor(menuName, subItem?.selectedOptions ?? const []);

    try {
      final Uint8List captured = await _screenshotController.captureFromWidget(
        OrderLabelWidget(
          props: OrderLabelWidgetProps(
            // orderNo: task.orderNo,
            // The printed number is the one the customer has (POS displayNo);
            // the label QR keeps the unique orderNo.
            orderNo: orderIndex != -1
                ? state.orders[orderIndex].displayNumber
                : task.orderNo,
            sequence: seq,
            totalSequence: totSeq,
            // menus: menuName.isNotEmpty ? [menuName] : [],
            menus: groupMenus.isNotEmpty
                ? groupMenus
                : (menuName.isNotEmpty ? [menuName] : []),
            qrData: task.qrData,
            ingredients: ingredients,
            version: subItem != null ? recipeVersionFor(subItem) ?? '' : '',
            temp: subItem?.temp ?? '',
          ),
        ),
        pixelRatio: 1.0,
        delay: const Duration(milliseconds: 100),
      );
      // (await _printLabel(captured)).fold(
      (await _printLabel((pngBytes: captured, labelId: labelId))).fold(
        // (e) => Log.e('Printer', 'Print failed: ${e.message}'),
        // Not lost: back to the front of the queue, and printing stops
        // until staff press Reprint (Label Queue).
        (e) {
          Log.e('Printer', 'Print failed: ${e.message}');
          if (_inFlightDropped) return;
          _pendingPrintJobs.insert(0, task);
          this._pauseLabelPrinting('label ${task.orderNo} failed to print');
        },
        (_) {
          if (_inFlightDropped) {
            // Released by hand while it was being sent — nothing to wait for.
            Log.i('Printer', 'Label $labelId sent after being released — not waiting for it');
            return;
          }
          // _awaitingDetachQueue.add((
          //   orderNo: task.orderNo,
          //   subItemIndex: task.subItemIndex,
          //   sawAttached: false,
          // ));
          _awaitingDetachQueue.add((
            orderNo: task.orderNo,
            subItemIndex: task.subItemIndex,
            labelId: labelId,
            printed: _earlyPrintedLabelId == labelId,
            sawAttached: false,
          ));
          // Queue is capped at length 1 by the gate above, so this print is
          // always the 0→1 transition — tell native to start forwarding
          // every poll tick until this job's DETACHED is resolved.
          unawaited(_setAwaitingDetach(true));
          // Log.d('Printer', 'Print complete — ${task.orderNo} $seq/$totSeq');
          Log.i('Printer', 'Label $labelId sent — ${task.orderNo} $seq/$totSeq');
        },
      );
    } catch (e) {
      Log.e('Printer', 'Print error: $e');
    } finally {
      _isPrinting = false;
      final bool dropped = _inFlightDropped;
      _inFlightPrintJob = null;
      _inFlightDropped = false;
      _earlyPrintedLabelId = null;
      // A label released mid-send leaves nothing waiting: go on to the next.
      if (dropped) {
        unawaited(this._processPrintQueue());
      } else {
        this._refreshLabelQueue();
      }
    }
  }

  /// Manual fallback for a label whose removal was never detected: drops
  /// [orderNo]'s label jobs — only [subItemIndex]'s when given — wherever
  /// they are, then prints the next label.
  /// 1. Waiting for removal ([_awaitingDetachQueue]) → removed; native stops
  ///    the fast status reports when nothing is left waiting.
  /// 2. Not printed yet ([_pendingPrintJobs]) → removed.
  /// 3. Being sent right now → marked, so it is not waited for once sent.
  /// 4. Starts the next queued label (no-op while another is still waiting).
  void _dropLabelJobs(String orderNo, {int? subItemIndex, required String reason}) {
    bool matches(String o, int i) =>
        o == orderNo && (subItemIndex == null || i == subItemIndex);
    final bool wasWaiting = _awaitingDetachQueue.isNotEmpty;
    final List<int> released = <int>[
      for (final job in _awaitingDetachQueue)
        if (matches(job.orderNo, job.subItemIndex)) job.labelId,
    ];
    _awaitingDetachQueue.removeWhere((job) => matches(job.orderNo, job.subItemIndex));
    final int queuedBefore = _pendingPrintJobs.length;
    _pendingPrintJobs.removeWhere(
      (ManufacturingQueueItem job) => matches(job.orderNo, job.subItemIndex),
    );
    final int queuedDropped = queuedBefore - _pendingPrintJobs.length;
    final ManufacturingQueueItem? inFlight = _inFlightPrintJob;
    final bool inFlightDropped = _isPrinting &&
        inFlight != null &&
        matches(inFlight.orderNo, inFlight.subItemIndex);
    if (inFlightDropped) {
      _inFlightDropped = true;
    }
    if (released.isNotEmpty || queuedDropped > 0 || inFlightDropped) {
      final String target =
          subItemIndex == null ? orderNo : '$orderNo #${subItemIndex + 1}';
      Log.i(
        'Printer',
        'Labels of $target dropped ($reason): waiting $released, '
            'queued $queuedDropped${inFlightDropped ? ', sending 1' : ''}',
      );
    }
    if (wasWaiting && _awaitingDetachQueue.isEmpty) {
      unawaited(_setAwaitingDetach(false));
    }
    unawaited(this._processPrintQueue());
  }

}
