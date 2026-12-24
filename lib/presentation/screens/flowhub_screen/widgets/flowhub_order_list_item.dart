import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/presentation/cubit/flowhub/flowhub_cubit.dart';
import 'package:flowhub/presentation/enums/index.dart';
import 'package:flowhub/domain/enums/order_type.dart';

import 'flowhub_dump_reason_dialog.dart';
import 'flowhub_recall_reason_dialog.dart';
import 'flowhub_recipe_dialog.dart';
import 'flowhub_reprint_label_dialog.dart';

/// A single order row card, matching the Figma list-item layout.
///
/// The avatar/order-no/badge cluster on the left is laid out with absolute
/// (Positioned) offsets rather than a Row, by design request: the drink/food
/// badges are anchored a fixed distance from the card's left edge so they
/// never shift if the order number's width changes.
class FlowHubOrderListItem extends StatelessWidget {
  final double scale;
  final Order order;
  final OrderTab tab;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onPrint;
  final void Function(int subItemIndex) onPrintItem;
  final Future<void> Function(Order order, SubItem subItem) onCompleteCooking;
  // Held for [_cancelPressDuration] on the row: asks to cancel the order.
  // Only offered while the order can still be cancelled (not DONE, not
  // already cancelled).
  final VoidCallback? onRequestCancel;

  /// How long the row must be held before the cancel popup opens.
  static const Duration _cancelPressDuration = Duration(seconds: 2);

  const FlowHubOrderListItem({
    super.key,
    required this.scale,
    required this.order,
    required this.tab,
    required this.expanded,
    required this.onTap,
    required this.onPrint,
    required this.onPrintItem,
    required this.onCompleteCooking,
    this.onRequestCancel,
  });

  String get _drinkBadgeAsset => switch (tab) {
    OrderTab.newOrder => 'assets/images/new-drink.png',
    OrderTab.brew => 'assets/images/brew-drink.png',
    OrderTab.call => 'assets/images/call-drink.png',
    OrderTab.done => 'assets/images/done-drink.png',
  };

  String get _foodBadgeAsset => switch (tab) {
    OrderTab.newOrder => 'assets/images/new-food.png',
    OrderTab.brew => 'assets/images/brew-food.png',
    OrderTab.call => 'assets/images/call-food.png',
    OrderTab.done => 'assets/images/done-food.png',
  };

  // Native asset pixel sizes (identical across the 4 tab color variants).
  static const _drinkBadgeSize = Size(60, 62);
  static const _foodBadgeSize = Size(65, 63);

  @override
  Widget build(BuildContext context) {
    // Ticks once a second so the elapsed-in-tab text counts up live (DONE
    // included, just without the delayed red styling — see _build). Only the
    // currently selected tab's rows exist in the tree at all (flowhub_main_screen
    // builds one ListView for _selectedTab), so switching away from DONE
    // disposes these timers immediately — the growing DONE backlog never
    // costs anything while it's off-screen.
    return StreamBuilder<void>(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final now = DateTime.now();
    final receivedAt = order.receivedAt ?? now;
    final elapsed = now.difference(order.stateEnteredAt ?? now);
    final isDelayed = tab != OrderTab.done && elapsed >= kDelayThreshold;
    final bool cancelled = order.isCancelled;
    // A cancelled order's number is struck through and faded, so it stands
    // out in DONE even while the row is collapsed.
    final orderNoColor = cancelled
        ? FlowHubColors.orderNoText.withValues(alpha: 0.35)
        : isDelayed
            ? const Color(0xFFE93C3C)
            : FlowHubColors.orderNoText;
    final TextDecoration orderNoDecoration =
        cancelled ? TextDecoration.lineThrough : TextDecoration.none;
    // final bool canCancel =
    //     onRequestCancel != null && !cancelled && tab != OrderTab.done;
    // A DONE order can be cancelled too (staff long press).
    final bool canCancel = onRequestCancel != null && !cancelled;
    // Past its DUMP time, or a cup marked DUMP: the time pill reads DUMP,
    // so it shows while the row is collapsed too.
    // final bool showDump = !cancelled &&
    //     (order.isDumpDue || order.items.any((SubItem i) => i.isDumped));
    // A cup being remade (RECALL): the time pill reads RECALL instead.
    final bool showRecall = !cancelled && order.hasCupBeingRemade;
    // final bool showDump = !cancelled &&
    //     !showRecall &&
    //     (order.isDumpDue ||
    //         order.isDumped ||
    //         order.items.any((SubItem i) => i.isDumped));
    // A DUMP order whose cup was recalled since keeps its DUMP fields, but
    // shows as the remake it is now.
    final bool showDump = !cancelled &&
        !showRecall &&
        (order.isDumpDueActive ||
            order.isDumpActive ||
            order.items.any((SubItem i) => i.isDumpActive));
    final avgProgress = order.aggregateProgress;
    // No brew reader sends to a machine: the progress can't be known.
    final bool showBrewProgress = context.select<FlowHubCubit, bool>(
      (FlowHubCubit cubit) => cubit.state.showBrewProgress,
    );

    const drinkBadgeLeft = 405.0;
    final foodBadgeLeft = drinkBadgeLeft + _drinkBadgeSize.width + 43;
    const dividerLeft = 682.0;
    const receivedTimeLeft = dividerLeft + 4 + 58;

    // Expanded rows drop their own card background/shadow and blend straight
    // into the page — the same trick the Figma reference uses: the selected
    // row's tint is just the page's own background color showing through,
    // with the menu breakdown panel (white) sitting underneath it.
    final rowRadius = expanded
        ? BorderRadius.vertical(top: Radius.circular(24 * scale))
        : BorderRadius.circular(24 * scale);

    return Material(
      color: expanded ? tab.expandedCardTint : FlowHubColors.cardBg,
      borderRadius: BorderRadius.circular(24 * scale),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // A 2-second press asks to cancel; a plain tap still expands.
          RawGestureDetector(
            gestures: <Type, GestureRecognizerFactory>{
              if (canCancel)
                LongPressGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                        LongPressGestureRecognizer>(
                  () => LongPressGestureRecognizer(
                    duration: _cancelPressDuration,
                  ),
                  (LongPressGestureRecognizer r) =>
                      r.onLongPress = onRequestCancel,
                ),
            },
            child: InkWell(
            borderRadius: rowRadius,
            onTap: onTap,
            child: Container(
              height: 122 * scale,
              decoration: BoxDecoration(
                // Without an opaque color here, the shadow below paints
                // straight over the Material fill across the whole card
                // instead of just its edges (a pre-existing bug — 4% black
                // blended uniformly into #FFFCF7 measures as #F5F2ED, which
                // is exactly what was showing up as "slightly darker").
                color: expanded ? null : FlowHubColors.cardBg,
                borderRadius: rowRadius,
                boxShadow: expanded
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8 * scale,
                          offset: Offset(0, 2 * scale),
                        ),
                      ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 32 * scale,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _MenuThumbnail(
                        scale: scale,
                        menuName: order.items.isNotEmpty ? order.items.first.menuName : '',
                        size: 74,
                        painterSize: const Size(32, 39),
                      ),
                    ),
                  ),
                  Positioned(
                    left: (32 + 74 + 16) * scale,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Fixed-width channel-letter box: "K" and "M" render at
                          // different natural widths, which used to shift the
                          // digits after it — pinning both to the same 46px box
                          // keeps the number's start position constant.
                          SizedBox(
                            width: 46 * scale,
                            child: Text(
                              // splitOrderNoForDisplay(order.orderNo).prefix,
                              splitOrderNoForDisplay(order.displayNumber).prefix,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                              style: TextStyle(
                                fontFamily: flowhubFontFamily,
                                fontWeight: FontWeight.w700,
                                fontSize: 44 * scale,
                                height: 1.35,
                                letterSpacing: -0.66 * scale,
                                color: orderNoColor,
                                decoration: orderNoDecoration,
                                decorationColor: orderNoColor,
                                decorationThickness: 2,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 126 * scale,
                            child: Text(
                              // splitOrderNoForDisplay(order.orderNo).number,
                              splitOrderNoForDisplay(order.displayNumber).number,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                              style: TextStyle(
                                fontFamily: flowhubFontFamily,
                                fontWeight: FontWeight.w700,
                                fontSize: 44 * scale,
                                height: 1.35,
                                letterSpacing: -0.66 * scale,
                                color: orderNoColor,
                                decoration: orderNoDecoration,
                                decorationColor: orderNoColor,
                                decorationThickness: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: drinkBadgeLeft * scale,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _ImageBadge(
                        scale: scale,
                        asset: _drinkBadgeAsset,
                        nativeSize: _drinkBadgeSize,
                        count: order.drinkCount,
                      ),
                    ),
                  ),
                  if (order.foodCount > 0)
                    Positioned(
                      left: foodBadgeLeft * scale,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _ImageBadge(
                          scale: scale,
                          asset: _foodBadgeAsset,
                          nativeSize: _foodBadgeSize,
                          count: order.foodCount,
                        ),
                      ),
                    ),

                  // Progress gauge (BREW tab only): sits under the drink/food
                  // badge cluster, 7 below its bottom edge (drink=62 tall,
                  // food=63 — using the taller one to derive the icons' shared
                  // bottom within the vertically-centered 122-tall card).
                  // if (tab == OrderTab.brew)
                  if (tab == OrderTab.brew && showBrewProgress)
                    Positioned(
                      left: drinkBadgeLeft * scale,
                      top: ((122 + _foodBadgeSize.height) / 2 + 7) * scale,
                      child: Container(
                        width: 176 * scale,
                        height: 10 * scale,
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          color: const Color(0x0F1A1C1E),
                          borderRadius: BorderRadius.circular(5 * scale),
                          border: Border.all(
                            color: const Color(0x1F1A1C1E),
                            width: 1 * scale,
                          ),
                        ),
                        child: FractionallySizedBox(
                          widthFactor: avgProgress.clamp(0.0, 1.0),
                          child: Container(
                            height: 10 * scale,
                            decoration: BoxDecoration(
                              color: isDelayed
                                  ? const Color(0xFFE93C3C)
                                  : (expanded
                                        ? Colors.white
                                        : FlowHubColors.progressFill),
                              borderRadius: BorderRadius.circular(5 * scale),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: dividerLeft * scale,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Container(
                        width: 4 * scale,
                        height: 80 * scale,
                        color: FlowHubColors.divider,
                      ),
                    ),
                  ),
                  // Received-time text is anchored from the divider (left side),
                  // right-aligned within a 166-wide slot. The designer's exact
                  // spec: letter-spacing -30% PLUS the 'fwid' (full-width
                  // forms) font feature — 'fwid' is what was missing earlier,
                  // which is why -30% letter-spacing alone looked squished
                  // (it was pulling normal-width digits together with nothing
                  // widening them first).
                  Positioned(
                    left: receivedTimeLeft * scale,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: SizedBox(
                        width: 166 * scale,
                        child: Text(
                          '${receivedAt.hour.toString().padLeft(2, '0')}:${receivedAt.minute.toString().padLeft(2, '0')}:${receivedAt.second.toString().padLeft(2, '0')}',
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: TextStyle(
                            fontFamily: flowhubFontFamily,
                            fontWeight: FontWeight.w700,
                            fontSize: 28 * scale,
                            height: 36 / 28,
                            letterSpacing: -0.3 * 28 * scale,
                            fontFeatures: const [FontFeature('fwid')],
                            color: const Color(0x941A1C1E),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Pill and print button are anchored from the card's right
                  // edge directly, so the print button's 32 margin can never
                  // drift even if the received-time text's measured width is off.
                  Positioned(
                    right: (32 + 80 + 24) * scale,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Container(
                        width: 162 * scale,
                        height: 68 * scale,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          // color: isDelayed
                          // color: showDump
                          color: showRecall
                              ? _StatusPill._recallColor
                              : showDump
                              ? _StatusPill._dumpColor
                              : isDelayed
                              ? const Color(0xFFE93C3C)
                              : (expanded
                                    ? Colors.white
                                    : const Color(0x0DA37B42)),
                          borderRadius: BorderRadius.circular(34 * scale),
                        ),
                        child: Text(
                          // '${elapsed.inMinutes.toString().padLeft(2, '0')}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}',
                          // showDump
                          showRecall
                              ? 'RECALL'
                              : showDump
                              ? 'DUMP'
                              : '${elapsed.inMinutes.toString().padLeft(2, '0')}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: TextStyle(
                            fontFamily: flowhubFontFamily,
                            fontWeight: FontWeight.w700,
                            fontSize: 36 * scale,
                            height: 50 / 36,
                            letterSpacing: -0.36 * scale,
                            // color: isDelayed
                            // color: showDump || isDelayed
                            color: showRecall || showDump || isDelayed
                                ? Colors.white
                                : FlowHubColors.orderNoText,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 32 * scale,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(40 * scale),
                        onTap: () => FlowHubReprintLabelDialog.show(
                          context: context,
                          scale: scale,
                          title: 'Reprint All Labels?',
                          subtitle:
                              'This will reprint the labels for all beverages in this order.',
                          onReprint: onPrint,
                        ),
                        child: Container(
                          width: 80 * scale,
                          height: 80 * scale,
                          decoration: BoxDecoration(
                            color: expanded
                                ? const Color(0x4DFFFFFF)
                                : const Color(0x0F1A1C1E),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Image.asset(
                              'assets/images/print.png',
                              width: 40 * scale,
                              height: 36 * scale,
                              color: const Color(0x941A1C1E),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ),
          if (expanded)
            _OrderExpandPanel(
              scale: scale,
              order: order,
              elapsed: elapsed,
              onPrintItem: onPrintItem,
              onCompleteCooking: onCompleteCooking,
            ),
        ],
      ),
    );
  }
}

/// Menu thumbnail from the Menu List sheet's Google Drive image, falling
/// back to a generic drink-glass illustration when there's no thumbnail URL
/// (menu not found) or the network image fails to load.
class _MenuThumbnail extends StatelessWidget {
  final double scale;
  final String menuName;
  final double size;
  final Size painterSize;

  const _MenuThumbnail({
    required this.scale,
    required this.menuName,
    required this.size,
    required this.painterSize,
  });

  @override
  Widget build(BuildContext context) {
    final thumbnailUrl = context.read<FlowHubCubit>().menuInfoFor(menuName)?.thumbnailImageUrl;
    final placeholder = CustomPaint(
      size: Size(painterSize.width * scale, painterSize.height * scale),
      painter: _DrinkGlassPainter(),
    );
    return ClipOval(
      child: Container(
        width: size * scale,
        height: size * scale,
        color: FlowHubColors.avatarBg,
        alignment: Alignment.center,
        child: thumbnailUrl == null
            ? placeholder
            : Image.network(
                thumbnailUrl,
                width: size * scale,
                height: size * scale,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder,
              ),
      ),
    );
  }
}

class _DrinkGlassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glass = Path()
      ..moveTo(size.width * 0.12, size.height * 0.18)
      ..lineTo(size.width * 0.88, size.height * 0.18)
      ..lineTo(size.width * 0.76, size.height)
      ..lineTo(size.width * 0.24, size.height)
      ..close();

    canvas.drawPath(glass, Paint()..color = const Color(0xFF3B1E12));
    canvas.drawPath(
      glass,
      Paint()
        ..color = const Color(0xFF5C4033)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.05,
    );

    final icePaint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    final iceSize = size.width * 0.28;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.28, size.height * 0.06, iceSize, iceSize),
        Radius.circular(size.width * 0.07),
      ),
      icePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.5, 0, iceSize * 0.9, iceSize * 0.9),
        Radius.circular(size.width * 0.07),
      ),
      icePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Drink/food quantity badge: the pre-colored PNG asset with the count
/// centered on top.
class _ImageBadge extends StatelessWidget {
  final double scale;
  final String asset;
  final Size nativeSize;
  final int count;

  const _ImageBadge({
    required this.scale,
    required this.asset,
    required this.nativeSize,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: nativeSize.width * scale,
      height: nativeSize.height * scale,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            asset,
            width: nativeSize.width * scale,
            height: nativeSize.height * scale,
          ),
          Padding(
            padding: EdgeInsets.only(top: 6 * scale),
            child: Text(
              '$count',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: TextStyle(
                fontFamily: flowhubFontFamily,
                fontWeight: FontWeight.w700,
                fontSize: 36 * scale,
                height: 50 / 36,
                letterSpacing: -0.36 * scale,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menu breakdown panel shown below an expanded order row
/// (figmaImage/4_orderSpread-*.png). Each cup shows its own time from its
/// own stage timestamps (see [_itemTime]); [elapsed] is the order-level
/// time. The option tags are a structural placeholder derived only from the
/// menu name, since customization data (ice/hot, size, shots, flavors) isn't
/// modeled anywhere yet. Food sub-items aren't rendered: [Order.items] only
/// ever contains drink entries today (foodCount is a bare count with no
/// backing SubItem), so there's nothing real to show for them.
///
/// NOTE: the old grid-icon button (manual complete-cooking / extraction
/// monitor trigger) was replaced by the spec'd per-item QR print button —
/// [onCompleteCooking] and the extraction monitor dialog have no trigger
/// point in this panel anymore until told where they should live instead.
class _OrderExpandPanel extends StatelessWidget {
  final double scale;
  final Order order;
  final Duration elapsed;
  final void Function(int subItemIndex) onPrintItem;
  final Future<void> Function(Order order, SubItem subItem) onCompleteCooking;

  const _OrderExpandPanel({
    required this.scale,
    required this.order,
    required this.elapsed,
    required this.onPrintItem,
    required this.onCompleteCooking,
  });

  /// This cup's time, counted from when it entered its own stage — the
  /// same times the order sync sends (see SubItemSyncMapper.toSyncItem):
  /// - NEW: since the order arrived ([Order.receivedAt]).
  /// - BREW: since its label was detached ([SubItem.brewStartedAt]).
  /// - CALL: since brewing completed ([SubItem.brewCompletedAt]).
  /// - DONE: frozen at order-to-complete (receivedAt → brewCompletedAt, or
  ///   the order's pickup time when the cup never went through CALL).
  /// A cancelled order freezes its unfinished cups at [Order.cancelledAt].
  /// Only a running time past [kDelayThreshold] is delayed, like the order.
  static ({Duration elapsed, bool delayed}) _itemTime(
    Order order,
    SubItem item,
    DateTime now,
  ) {
    final DateTime received = order.receivedAt ?? now;
    final OrderTab itemTab = item.tab;
    final bool running = itemTab != OrderTab.done && !order.isCancelled;
    final DateTime start = switch (itemTab) {
      OrderTab.newOrder => received,
      OrderTab.brew => item.brewStartedAt ?? received,
      OrderTab.call => item.brewCompletedAt ?? received,
      OrderTab.done => received,
    };
    final DateTime end = itemTab == OrderTab.done
        ? (item.brewCompletedAt ?? order.stateEnteredAt ?? now)
        : (order.cancelledAt ?? now);
    final Duration diff = end.difference(start);
    final Duration elapsed = diff.isNegative ? Duration.zero : diff;
    return (
      elapsed: elapsed,
      delayed: running && elapsed >= kDelayThreshold,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilt every second with the order row (its StreamBuilder), so the
    // per-cup times count up live.
    final DateTime now = DateTime.now();
    return Container(
      // Card content is 1232 wide (screen 1280 minus the list's 24+24
      // padding); a 20 margin on each side lands the panel at exactly 1192.
      margin: EdgeInsets.fromLTRB(20 * scale, 0, 20 * scale, 32 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < order.items.length; i++) ...[
            if (i != 0)
              const Divider(height: 1, thickness: 1, color: FlowHubColors.divider),
            _OrderItemRow(
              scale: scale,
              index: i + 1,
              orderNo: order.orderNo,
              subItemIndex: i,
              subItem: order.items[i],
              cancelled: order.isCancelled,
              // dumpDue: order.isDumpDue,
              // dumped: order.isDumped,
              dumpDue: order.isDumpDueActive,
              dumped: order.isDumpActive,
              itemTime: _itemTime(order, order.items[i], now),
              onPrint: () => onPrintItem(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  final double scale;
  final int index;
  final String orderNo;
  final int subItemIndex;
  final SubItem subItem;
  // The order was cancelled: the pill reads "Canceled" and stops cycling.
  final bool cancelled;
  // The order passed its DUMP time in CALL (Order.isDumpDue): its CALL
  // cups show DUMP.
  final bool dumpDue;
  // DUMP was processed for the order (Order.isDumped): its DONE cups can be
  // marked DUMP.
  final bool dumped;
  // This cup's own time and delay (see _OrderExpandPanel._itemTime).
  final ({Duration elapsed, bool delayed}) itemTime;
  final VoidCallback onPrint;

  const _OrderItemRow({
    required this.scale,
    required this.index,
    required this.orderNo,
    required this.subItemIndex,
    required this.subItem,
    required this.cancelled,
    required this.dumpDue,
    required this.dumped,
    required this.itemTime,
    required this.onPrint,
  });

  // Every element in row 1 (circle/icon/name/status/time/qr) is centered on
  // this same vertical line, derived from the two exactly-given offsets:
  // circle (top 28, height 48) and the qr button (top 24, height 56) both
  // center at 52.
  static const _row1Center = 52.0;
  static const _row1Height = 80.0;

  /// Status label tap: in an order marked DUMP, a DONE cup becomes DUMP and
  /// a DUMP cup opens the DUMP popup (reason); a DONE cup of any other order
  /// does nothing; any other cup steps forward as before.
  void _onStatusTap(BuildContext context) {
    final FlowHubCubit cubit = context.read<FlowHubCubit>();
    // if (subItem.isDumped) {
    if (subItem.isDumpActive) {
      FlowHubDumpReasonDialog.show(
        context: context,
        scale: scale,
        subItem: subItem,
        onBackToDone: () => cubit.undoDumpItem(orderNo, subItemIndex),
        onSave: (DumpReason reason, String? note, String? staff) =>
            cubit.saveDumpReason(
          orderNo,
          subItemIndex,
          reason: reason,
          note: note,
          staff: staff,
        ),
      );
      return;
    }
    if (subItem.tab == OrderTab.done) {
      if (dumped) cubit.dumpItem(orderNo, subItemIndex);
      return;
    }
    cubit.cycleItemStatus(orderNo, subItemIndex);
  }

  /// RECALL scans of this cup still within the scan window (the row is
  /// rebuilt every second); 0 once it has passed, even if the count was
  /// never cleared (e.g. the app restarted meanwhile).
  int get _recallScanCount {
    final DateTime? at = subItem.recallScanAt;
    if (subItem.recallScanCount <= 0 || at == null) return 0;
    return DateTime.now().difference(at) <= FlowHubCubit.recallScanWindow
        ? subItem.recallScanCount
        : 0;
  }

  /// Whether a long press on the status label recalls this cup: CALL or
  /// DONE, not food, order not cancelled.
  bool get _canRecall =>
      !cancelled &&
      !subItem.isFood &&
      (subItem.tab == OrderTab.call || subItem.tab == OrderTab.done);

  /// Status label long press: RECALL by hand. Staff add the reason from
  /// the RECALLED tag that then appears, where it can also be cancelled.
  void _onStatusLongPress(BuildContext context) {
    context.read<FlowHubCubit>().recallItem(orderNo, subItemIndex);
  }

  /// RECALLED tag tap: the RECALL popup (reason, and Cancel RECALL while
  /// the cup is being remade).
  void _openRecall(BuildContext context) {
    final FlowHubCubit cubit = context.read<FlowHubCubit>();
    FlowHubRecallReasonDialog.show(
      context: context,
      scale: scale,
      subItem: subItem,
      onCancelRecall: subItem.isBeingRemade && !cancelled
          ? () => cubit.cancelRecall(orderNo, subItemIndex)
          : null,
      onSave: (RecallReason reason, String? note, String? staff) =>
          cubit.saveRecallReason(
        orderNo,
        subItemIndex,
        reason: reason,
        note: note,
        staff: staff,
      ),
    );
  }

  void _openRecipe(BuildContext context) {
    final cubit = context.read<FlowHubCubit>();
    FlowHubRecipeDialog.show(
      context: context,
      scale: scale,
      subItem: subItem,
      menuInfo: cubit.menuInfoFor(subItem.menuName),
      ingredients: cubit.recipePopupIngredientsFor(subItem),
      recipeImageUrl: cubit.recipeImageFor(subItem),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A store without any Flow Light (WLED) online never shows the tag.
    final bool flowLightOnline = context.select<FlowHubCubit, bool>(
      (FlowHubCubit cubit) =>
          cubit.state.isNudofWledOnline || cubit.state.isCayeWledOnline,
    );
    const circleLeft = 24.0;
    const circleSize = 48.0;
    const iconSize = 56.0;
    const iconLeft = circleLeft + circleSize + 16;
    const nameLeft = iconLeft + iconSize + 16;
    const statusRight = 294.0;
    const statusWidth = 176.0;
    const elapsedRight = statusRight - 16 - 162;
    const nameMaxWidth = 1192 - nameLeft - (statusRight + statusWidth);
    // Reserves the same 16px breathing room the status pill already keeps
    // from the elapsed-time chip on ITS right (see elapsedRight above) —
    // without this, nameMaxWidth's right edge lands exactly on the status
    // pill's left edge, so a Flow Light badge long enough to reach it would
    // sit flush against the pill with no gap at all.
    const nameRowWidth = nameMaxWidth - 16;

    // The whole row opens the recipe popup on tap, EXCEPT the QR button and
    // the status pill — their own gesture detectors are more specific
    // (nested deeper) and win the gesture arena for taps within their own
    // bounds, so they don't also trigger this outer handler.
    return GestureDetector(
      onTap: () => _openRecipe(context),
      behavior: HitTestBehavior.translucent,
      child: Container(
        width: 1192 * scale,
        constraints: BoxConstraints(minHeight: 240 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: _row1Height * scale,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: circleLeft * scale,
                    top: 28 * scale,
                    child: _CircleIndex(scale: scale, number: index),
                  ),
                  Positioned(
                    left: iconLeft * scale,
                    top: (_row1Center - iconSize / 2) * scale,
                    child: _MenuThumbnail(
                      scale: scale,
                      menuName: subItem.menuName,
                      size: 56,
                      painterSize: const Size(24, 29),
                    ),
                  ),
                  Positioned(
                    left: nameLeft * scale,
                    top: (_row1Center - 25) * scale,
                    width: nameRowWidth * scale,
                    height: 50 * scale,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              subItem.menuName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: flowhubFontFamily,
                                fontWeight: FontWeight.w700,
                                fontSize: 36 * scale,
                                height: 50 / 36,
                                letterSpacing: -0.36 * scale,
                                color: const Color(0xFF262E32),
                              ),
                            ),
                          ),
                        ),
                        // Takeout / dine-in: T / D (nothing when unknown).
                        if (subItem.orderType == OrderType.takeout ||
                            subItem.orderType == OrderType.dineIn) ...[
                          SizedBox(width: 12 * scale),
                          _OrderTypeTag(
                            scale: scale,
                            dineIn: subItem.orderType == OrderType.dineIn,
                          ),
                        ],
                        // if (subItem.tab == OrderTab.brew && subItem.ledColorHex != null) ...[
                        if (flowLightOnline &&
                            subItem.tab == OrderTab.brew &&
                            subItem.ledColorHex != null) ...[
                          SizedBox(width: 12 * scale),
                          _FlowLightTag(scale: scale, colorHex: subItem.ledColorHex!),
                        ],
                        if (subItem.isRecalled) ...[
                          SizedBox(width: 12 * scale),
                          _RecallTag(
                            scale: scale,
                            subItem: subItem,
                            onTap: () => _openRecall(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    // The pill's touch target is padded beyond its visible
                    // bounds ([_StatusPill.touchPadding]) — offset by the
                    // same amount here so the visible pill stays exactly
                    // where the 176x54 geometry above expects it.
                    right: (statusRight - _StatusPill.touchPadding) * scale,
                    top: ((_row1Center - 27) - _StatusPill.touchPadding) * scale,
                    child: _StatusPill(
                      scale: scale,
                      tab: subItem.tab,
                      progress: subItem.progress,
                      cancelled: cancelled,
                      // dumped: subItem.isDumped,
                      dumped: subItem.isDumpActive,
                      dumpReasoned: subItem.hasDumpReason,
                      dumpDue: dumpDue && subItem.tab == OrderTab.call,
                      // onTap: cancelled
                      //     ? null
                      //     : () => context
                      //         .read<FlowHubCubit>()
                      //         .cycleItemStatus(orderNo, subItemIndex),
                      onTap: cancelled ? null : () => _onStatusTap(context),
                      recallScanCount: _recallScanCount,
                      onLongPress:
                          _canRecall ? () => _onStatusLongPress(context) : null,
                    ),
                  ),
                  Positioned(
                    right: elapsedRight * scale,
                    top: (_row1Center - 28) * scale,
                    // child: _ElapsedChip(scale: scale),
                    child: _ElapsedChip(
                      scale: scale,
                      elapsed: itemTime.elapsed,
                      delayed: itemTime.delayed,
                    ),
                  ),
                  Positioned(
                    right: 24 * scale,
                    top: 24 * scale,
                    child: _QrButton(
                      scale: scale,
                      onTap: () => FlowHubReprintLabelDialog.show(
                        context: context,
                        scale: scale,
                        title: 'Reprint Label?',
                        subtitle:
                            'This will reprint the label for this specific beverage.',
                        onReprint: onPrint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24 * scale),
            Padding(
              padding: EdgeInsets.only(left: 88 * scale, right: 24 * scale),
              child: Wrap(
                spacing: 12 * scale,
                runSpacing: 8 * scale,
                children: _tagsFor(context, subItem, scale),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Size is fixed at MD until real per-order size data exists — the Menu List
/// sheet only says which sizes a menu *can* be sold as, not which one a
/// given order actually picked. HOT/ICE is now real per-menu availability
/// (Menu List's HOT/ICED columns), defaulting to ICE when both are possible
/// since which one a customer actually chose isn't recorded anywhere yet.
/// The remaining tags are, in order: the item's base recipe (Caye + Nudof
/// device/ingredient labels, resolved from "Recipe List" + "CAYE PKey List")
/// followed by the customer's actual added options beyond that base recipe
/// (resolved from Menu List + Option List) — both shown by name only, no
/// amounts.
List<Widget> _tagsFor(BuildContext context, SubItem subItem, double scale) {
  final cubit = context.read<FlowHubCubit>();
  final menuInfo = cubit.menuInfoFor(subItem.menuName);
  // Prefer the real per-order temp/size a kiosk order carries; only fall
  // back to the static hot-only/"MD" placeholder for orders with no real
  // data yet (e.g. the dev test-order button).
  final isHot = subItem.temp.isNotEmpty
      ? subItem.temp.toUpperCase() == 'HOT'
      : (menuInfo != null && menuInfo.hot && !menuInfo.iced);
  final sizeLabel = subItem.size.isNotEmpty ? subItem.size.toUpperCase() : 'MD';

  final tags = <Widget>[
    isHot
        ? _Tag(
            text: 'HOT',
            scale: scale,
            bg: const Color(0xFFE93C3C),
            fg: const Color(0xFFFCFCFC),
            hPadding: 20,
          )
        : _Tag(
            text: 'ICE',
            scale: scale,
            bg: const Color(0xFF3895C4),
            fg: const Color(0xFFFCFCFC),
            hPadding: 20,
          ),
    _Tag(
      text: sizeLabel,
      scale: scale,
      bg: FlowHubColors.navy,
      fg: const Color(0xFFFCFCFC),
      hPadding: 15,
    ),
  ];

  for (final label in cubit.recipeIngredientLabelsFor(subItem)) {
    tags.add(_ingredientTag(label, scale));
  }
  for (final ingredient in cubit.ingredientsFor(subItem.menuName, subItem.selectedOptions)) {
    tags.add(_ingredientTag(_rowTagLabel(ingredient), scale));
  }
  return tags;
}

/// Matches figmaImage/4_orderSpread-*.png's style: quantity-type options show
/// as "{count} {shortLabel}" (e.g. "2 Shot", not "2 Espresso Shot (60g)"),
/// single/multi options show their plain name (e.g. "Regular Ice") — no
/// amounts in this compact row view (those only show in the recipe popup).
String _rowTagLabel(MenuIngredient ingredient) {
  if (ingredient.quantity > 0) {
    final shortLabel = switch (ingredient.groupName) {
      'Espresso' => 'Shot',
      'Syrup' => ingredient.name.replaceAll(' Syrup', ''),
      _ => ingredient.name,
    };
    return '${ingredient.quantity} $shortLabel';
  }
  return _titleCase(ingredient.name);
}

String _titleCase(String s) => s
    .split(' ')
    .map(
      (w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
    )
    .join(' ');

Widget _ingredientTag(String text, double scale) => _Tag(
  text: text,
  scale: scale,
  bg: const Color(0x0F1A1C1E),
  fg: const Color(0xFF1A1C1E),
  hPadding: 12,
  fontWeight: FontWeight.w400,
);

class _Tag extends StatelessWidget {
  final String text;
  final double scale;
  final Color bg;
  final Color fg;
  final double hPadding;
  final FontWeight fontWeight;

  const _Tag({
    required this.text,
    required this.scale,
    required this.bg,
    required this.fg,
    required this.hPadding,
    this.fontWeight = FontWeight.w700,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // No `alignment` here on purpose: Container.alignment wraps the child
      // in an Align, which expands to fill all available width under loose
      // (but bounded) constraints — exactly what a Wrap hands its children —
      // stretching every tag full-width instead of shrink-wrapping to its
      // text. The height + padding math (4+4+40 line-height = 48) already
      // centers the text vertically without needing Align at all.
      height: 48 * scale,
      padding: EdgeInsets.symmetric(
        horizontal: hPadding * scale,
        vertical: 4 * scale,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(2 * scale),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: flowhubFontFamily,
          fontWeight: fontWeight,
          fontSize: 24 * scale,
          height: 40 / 24,
          letterSpacing: -0.48 * scale,
          color: fg,
        ),
      ),
    );
  }
}

/// Shown next to a sub-item's menu name while it's brewing (see
/// [SubItemTabClassifier.tab]) — [colorHex] is the exact color this drink's
/// WLED guidance light (Nudof or Caye, whichever is currently lit for it;
/// see FlowHubCubit's ledColorHex assignment/consumption) is blinking, so staff
/// can match "this order row's Flow Light color" to the physical light to
/// follow for this cup. Disappears once the drink leaves BREW (scanned at
/// Scanner Call, the same moment its status flips to ready) — see the
/// `subItem.tab == OrderTab.brew` guard at this tag's call site.
class _FlowLightTag extends StatelessWidget {
  final double scale;
  final String colorHex;

  const _FlowLightTag({required this.scale, required this.colorHex});

  Color get _bg {
    final value = int.parse(colorHex.replaceFirst('#', ''), radix: 16);
    return Color(0xFF000000 | value);
  }

  @override
  Widget build(BuildContext context) {
    final bg = _bg;
    final fg = bg.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;
    return _Tag(text: 'Flow Light', scale: scale, bg: bg, fg: fg, hPadding: 20);
  }
}

class _CircleIndex extends StatelessWidget {
  final double scale;
  final int number;

  const _CircleIndex({required this.scale, required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48 * scale,
      height: 48 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x611A1C1E), width: 2 * scale),
      ),
      child: Text(
        '$number',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: flowhubFontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 28 * scale,
          height: 36 / 28,
          letterSpacing: -0.28 * scale,
          color: const Color(0xFF353D40),
        ),
      ),
    );
  }
}

/// Per-item status pill — shows the same 4 buckets as the main tabs
/// (New/Brew/Call/Done) and doubles as a manual override: tapping it cycles
/// New→Brew→Call→Done→New for whenever automatic production tracking
/// doesn't (or can't) advance an item on its own.
class _StatusPill extends StatelessWidget {
  final double scale;
  final OrderTab tab;
  final double progress;
  // A cancelled order shows a red "Canceled" pill instead of its tab.
  final bool cancelled;
  // DUMP cup (SubItem.isDumped): "DUMP", with a check once its reason was
  // recorded (dumpReasoned).
  final bool dumped;
  final bool dumpReasoned;
  // CALL cup of an order past its DUMP time: an outlined "DUMP".
  final bool dumpDue;
  // Null: not tappable (a cancelled order no longer cycles).
  final VoidCallback? onTap;
  // RECALL by QR in progress (SubItem.recallScanCount): "RECALL n/3".
  final int recallScanCount;
  // RECALL by hand (CALL / DONE cups); null when the cup can't be recalled.
  final VoidCallback? onLongPress;

  const _StatusPill({
    required this.scale,
    required this.tab,
    required this.progress,
    this.cancelled = false,
    this.dumped = false,
    this.dumpReasoned = false,
    this.dumpDue = false,
    required this.onTap,
    this.recallScanCount = 0,
    this.onLongPress,
  });

  static const Color _dumpColor = Color(0xFF8B3A3A);
  static const Color _recallColor = Color(0xFF5B4BB7);

  /// The pill's visible geometry (176x54) is small relative to a finger, so
  /// the tap target extends this far beyond it on every side — the caller
  /// ([_OrderItemRow.build]) shrinks its Positioned offsets by the same
  /// amount so the visible pill doesn't shift.
  static const touchPadding = 16.0;

  // Geometry (176x54, radius16, padding 5 vertical/24 horizontal) is shared
  // across tabs. Padding(5)*2 + line-height(44) = 54, exactly filling the
  // pill's fixed height.
  Widget _solid(String text, Color bg, Color fg) {
    return Container(
      width: 176 * scale,
      height: 54 * scale,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(
        horizontal: 24 * scale,
        vertical: 5 * scale,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: flowhubFontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 24 * scale,
          height: 44 / 24,
          color: fg,
        ),
      ),
    );
  }

  /// DUMP label: solid for a DUMP cup (with a check once a reason was
  /// recorded), outlined for a CALL cup past the DUMP time.
  Widget _dump({required bool solid, required bool checked}) {
    final Color fg = solid ? Colors.white : _dumpColor;
    return Container(
      width: 176 * scale,
      height: 54 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: solid ? _dumpColor : Colors.white,
        border: solid ? null : Border.all(color: _dumpColor, width: 3 * scale),
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'DUMP',
            style: TextStyle(
              fontFamily: flowhubFontFamily,
              fontWeight: FontWeight.w700,
              fontSize: 24 * scale,
              height: 44 / 24,
              color: fg,
            ),
          ),
          if (checked) ...<Widget>[
            SizedBox(width: 8 * scale),
            Icon(Icons.check_circle, size: 28 * scale, color: fg),
          ],
        ],
      ),
    );
  }

  /// RECALL scan progress, outlined: "RECALL 1/3".
  Widget _recallProgress() {
    return Container(
      width: 176 * scale,
      height: 54 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _recallColor, width: 3 * scale),
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: Text(
        'RECALL $recallScanCount/${FlowHubCubit.recallScansNeeded}',
        maxLines: 1,
        style: TextStyle(
          fontFamily: flowhubFontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 22 * scale,
          height: 44 / 22,
          color: _recallColor,
        ),
      ),
    );
  }

  Widget _pill() {
    if (cancelled) {
      return _solid('Canceled', FlowHubColors.cancelRed, Colors.white);
    }
    if (recallScanCount > 0) return _recallProgress();
    if (dumped) return _dump(solid: true, checked: dumpReasoned);
    if (dumpDue) return _dump(solid: false, checked: false);
    switch (tab) {
      case OrderTab.newOrder:
        return _solid('New', const Color(0xFFE5F0F7), const Color(0x941A1C1E));
      case OrderTab.brew:
        return _BrewPill(scale: scale, progress: progress);
      case OrderTab.call:
        return _solid('Call', const Color(0xFF6BC467), Colors.white);
      case OrderTab.done:
        return _solid('Done', const Color(0x421A1C1E), Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.all(touchPadding * scale),
        child: _pill(),
      ),
    );
  }
}

/// RECALLED tag next to a recalled cup's name: solid while the cup is being
/// remade, outlined once done; "×n" after more than one RECALL, and a check
/// once a reason was recorded for the latest. Tapping it opens the RECALL
/// popup.
class _RecallTag extends StatelessWidget {
  final double scale;
  final SubItem subItem;
  final VoidCallback onTap;

  const _RecallTag({
    required this.scale,
    required this.subItem,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool open = subItem.isBeingRemade;
    final Color fg = open ? Colors.white : _StatusPill._recallColor;
    final int count = subItem.recalls.length;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 48 * scale,
        padding: EdgeInsets.symmetric(horizontal: 16 * scale),
        decoration: BoxDecoration(
          color: open ? _StatusPill._recallColor : Colors.white,
          border: open
              ? null
              : Border.all(color: _StatusPill._recallColor, width: 2 * scale),
          borderRadius: BorderRadius.circular(8 * scale),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              count > 1 ? 'RECALLED ×$count' : 'RECALLED',
              maxLines: 1,
              style: TextStyle(
                fontFamily: flowhubFontFamily,
                fontWeight: FontWeight.w700,
                fontSize: 22 * scale,
                height: 40 / 22,
                color: fg,
              ),
            ),
            if (subItem.lastRecall?.hasReason ?? false) ...<Widget>[
              SizedBox(width: 6 * scale),
              Icon(Icons.check_circle, size: 24 * scale, color: fg),
            ],
          ],
        ),
      ),
    );
  }
}

/// The Brew pill doubles as a mini progress gauge — track/fill match the
/// figma spec (#FFEDD5 track, #EEB123 fill), pill-shaped. Geometry matches
/// [_StatusPill._solid] (176x54, radius16) — only colors differ per phase.
class _BrewPill extends StatelessWidget {
  final double scale;
  final double progress;

  const _BrewPill({required this.scale, required this.progress});

  @override
  Widget build(BuildContext context) {
    // No brew reader sends to a machine: the progress can't be known.
    final bool showProgress = context.select<FlowHubCubit, bool>(
      (FlowHubCubit cubit) => cubit.state.showBrewProgress,
    );
    return Container(
      width: 176 * scale,
      height: 54 * scale,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDD5),
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Positioned.fill forces this to occupy the whole pill (tight
          // constraints) instead of shrinking itself to widthFactor and
          // letting the Stack's own alignment (center) place that smaller
          // box in the middle — which is what made the fill visually grow
          // from the center instead of the left.
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              // widthFactor: progress.clamp(0.0, 1.0),
              widthFactor: showProgress ? progress.clamp(0.0, 1.0) : 0.0,
              child: Container(color: FlowHubColors.progressFill),
            ),
          ),
          Text(
            'Brew',
            style: TextStyle(
              fontFamily: flowhubFontFamily,
              fontWeight: FontWeight.w700,
              fontSize: 24 * scale,
              height: 44 / 24,
              color: FlowHubColors.textPrimary87,
            ),
          ),
        ],
      ),
    );
  }
}

// /// Static "00:00" for now — the per-tab elapsed-time design for this pill
// /// needs to be reconfirmed before wiring it to anything real.
/// One cup's time as `mm:ss` (see _OrderExpandPanel._itemTime). Delayed
/// uses the order header's red pill with white text.
class _ElapsedChip extends StatelessWidget {
  final double scale;
  final Duration elapsed;
  final bool delayed;

  // const _ElapsedChip({required this.scale});
  const _ElapsedChip({
    required this.scale,
    required this.elapsed,
    required this.delayed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 162 * scale,
      height: 56 * scale,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(
        horizontal: 24 * scale,
        vertical: 5 * scale,
      ),
      decoration: BoxDecoration(
        // color: const Color(0x0A1A1C1E),
        color: delayed ? const Color(0xFFE93C3C) : const Color(0x0A1A1C1E),
        borderRadius: BorderRadius.circular(28 * scale),
      ),
      child: Text(
        // '00:00',
        '${elapsed.inMinutes.toString().padLeft(2, '0')}:'
        '${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: flowhubFontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 32 * scale,
          height: 40 / 32,
          letterSpacing: 0.32 * scale,
          fontFeatures: const [FontFeature.tabularFigures()],
          // color: const Color(0x421A1C1E),
          color: delayed ? Colors.white : const Color(0x421A1C1E),
        ),
      ),
    );
  }
}

/// Prints just this one sub-item's label (unlike the header print button,
/// which prints every item in the order).
class _QrButton extends StatelessWidget {
  final double scale;
  final VoidCallback onTap;

  const _QrButton({required this.scale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28 * scale),
      onTap: onTap,
      child: Container(
        width: 56 * scale,
        height: 56 * scale,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0x0A1A1C1E),
          shape: BoxShape.circle,
        ),
        child: Image.asset(
          'assets/images/QR.png',
          width: 24.89 * scale,
          height: 24.89 * scale,
        ),
      ),
    );
  }
}

/// T (takeout) or D (dine-in) next to a cup's menu name: a hint for the cup
/// and lid. From the tax rate staff chose at the POS, so it can be wrong.
class _OrderTypeTag extends StatelessWidget {
  const _OrderTypeTag({required this.scale, required this.dineIn});

  final double scale;
  final bool dineIn;

  @override
  Widget build(BuildContext context) {
    final Color color =
        dineIn ? const Color(0xFF2E6B3F) : const Color(0xFF34506E);
    return Container(
      width: 40 * scale,
      height: 40 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 2 * scale),
        borderRadius: BorderRadius.circular(8 * scale),
      ),
      child: Text(
        dineIn ? 'D' : 'T',
        style: TextStyle(
          fontFamily: flowhubFontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 26 * scale,
          height: 1,
          color: color,
        ),
      ),
    );
  }
}
