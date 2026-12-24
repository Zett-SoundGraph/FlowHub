import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/presentation/cubit/flowhub/flowhub_cubit.dart';
import 'package:flowhub/presentation/cubit/flowhub/flowhub_state.dart';
import 'package:flowhub/presentation/cubit/flowhub/label_queue_entry.dart';
import 'package:flowhub/presentation/widgets/flowhub_sub_screen_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Label Queue (leader only): every label in the label printer queue by
/// order number (display number) and cup — printed but not removed first,
/// then the one being sent, then the waiting ones, which can be dragged
/// into another order. Each has Delete; Reprint (top right) prints from
/// the first label again.
///
/// Needs [FlowHubCubit] above it.
class LabelQueueScreen extends StatelessWidget {
  const LabelQueueScreen({super.key});

  static const Color _textColor = Color(0xFF1A1C1E);
  static const Color _subTextColor = Color(0xFF5C646C);
  static const Color _accent = Color(0xFFA37B42);
  static const Color _warn = Color(0xFFE93C3C);

  static TextStyle _style(
    double scale,
    double size,
    FontWeight weight,
    Color color,
  ) =>
      TextStyle(
        fontFamily: flowhubFontFamily,
        fontSize: size * scale,
        fontWeight: weight,
        height: 1.3,
        color: color,
      );

  @override
  Widget build(BuildContext context) {
    final double scale = FlowHubScale.of(context);
    return FlowHubSubScreenScaffold(
      scale: scale,
      title: 'Label Queue',
      headerIconAsset: 'assets/images/print.png',
      headerIconWidth: 40,
      headerIconHeight: 36,
      headerIconLeft: 54,
      headerTitleGap: 46,
      body: BlocBuilder<FlowHubCubit, FlowHubState>(
        buildWhen: (FlowHubState a, FlowHubState b) =>
            a.labelQueue != b.labelQueue ||
            a.labelPrintPaused != b.labelPrintPaused ||
            a.isPrinterConnected != b.isPrinterConnected,
        builder: (BuildContext context, FlowHubState state) {
          final FlowHubCubit cubit = context.read<FlowHubCubit>();
          final List<LabelQueueEntry> queue = state.labelQueue;
          final int fixedCount = queue
              .where((LabelQueueEntry e) => e.status != LabelQueueStatus.queued)
              .length;
          return Padding(
            padding: EdgeInsets.fromLTRB(48 * scale, 40 * scale, 48 * scale, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: _status(scale, state)),
                    SizedBox(width: 24 * scale),
                    SizedBox(
                      width: 220 * scale,
                      height: 88 * scale,
                      child: ElevatedButton(
                        onPressed:
                            queue.isEmpty ? null : cubit.resumeLabelPrinting,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16 * scale),
                          ),
                        ),
                        child: Text(
                          'Reprint',
                          style:
                              _style(scale, 32, FontWeight.w700, Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 32 * scale),
                Expanded(
                  child: queue.isEmpty
                      ? Center(
                          child: Text(
                            'No labels waiting.',
                            style: _style(
                              scale,
                              30,
                              FontWeight.w400,
                              _subTextColor,
                            ),
                          ),
                        )
                      : ReorderableListView.builder(
                          buildDefaultDragHandles: false,
                          padding: EdgeInsets.only(bottom: 40 * scale),
                          itemCount: queue.length,
                          onReorder: (int from, int to) {
                            // Only waiting labels move, among themselves.
                            if (from < fixedCount) return;
                            final int target = to > from ? to - 1 : to;
                            cubit.moveQueuedLabel(
                              from - fixedCount,
                              (target - fixedCount).clamp(
                                0,
                                queue.length - fixedCount - 1,
                              ),
                            );
                          },
                          itemBuilder: (BuildContext context, int index) =>
                              _row(
                            context,
                            scale,
                            cubit,
                            index,
                            queue[index],
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Printer on/off and whether printing is stopped.
  Widget _status(double scale, FlowHubState state) {
    final String printer =
        state.isPrinterConnected ? 'Label printer: ON' : 'Label printer: OFF';
    final String printing = state.labelPrintPaused
        ? 'Printing stopped — check the labels below, then press Reprint.'
        : 'Printing in order.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          printer,
          style: _style(
            scale,
            30,
            FontWeight.w700,
            state.isPrinterConnected ? _textColor : _warn,
          ),
        ),
        SizedBox(height: 8 * scale),
        Text(
          printing,
          style: _style(
            scale,
            24,
            FontWeight.w400,
            state.labelPrintPaused ? _warn : _subTextColor,
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    double scale,
    FlowHubCubit cubit,
    int index,
    LabelQueueEntry entry,
  ) {
    final bool movable = entry.status == LabelQueueStatus.queued;
    final String statusText = switch (entry.status) {
      LabelQueueStatus.waitingRemoval => 'Printed · not removed',
      LabelQueueStatus.printing => 'Printing',
      LabelQueueStatus.queued => 'Waiting',
    };
    return Container(
      key: ValueKey<String>(
        '${entry.status.name}-${entry.orderNo}-${entry.subItemIndex}-$index',
      ),
      margin: EdgeInsets.only(bottom: 12 * scale),
      padding: EdgeInsets.symmetric(horizontal: 24 * scale, vertical: 16 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 64 * scale,
            child: Text(
              '${index + 1}',
              style: _style(scale, 30, FontWeight.w700, _subTextColor),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'NO.${entry.displayNo}  #${entry.cups}',
                  style: _style(scale, 34, FontWeight.w700, _textColor),
                ),
                if (entry.menus.isNotEmpty)
                  Text(
                    entry.menus.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(scale, 24, FontWeight.w400, _subTextColor),
                  ),
              ],
            ),
          ),
          Text(
            statusText,
            style: _style(
              scale,
              24,
              FontWeight.w700,
              entry.status == LabelQueueStatus.waitingRemoval
                  ? _warn
                  : _subTextColor,
            ),
          ),
          SizedBox(width: 24 * scale),
          SizedBox(
            height: 72 * scale,
            child: OutlinedButton(
              onPressed: () => cubit.deleteLabelJob(index, entry),
              style: OutlinedButton.styleFrom(
                foregroundColor: _warn,
                side: BorderSide(color: _warn, width: 2 * scale),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12 * scale),
                ),
              ),
              child: Text(
                'Delete',
                style: _style(scale, 26, FontWeight.w700, _warn),
              ),
            ),
          ),
          SizedBox(width: 16 * scale),
          // Waiting labels are dragged by this handle.
          SizedBox(
            width: 56 * scale,
            child: movable
                ? ReorderableDragStartListener(
                    index: index,
                    child: Icon(
                      Icons.drag_handle,
                      size: 48 * scale,
                      color: _subTextColor,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
