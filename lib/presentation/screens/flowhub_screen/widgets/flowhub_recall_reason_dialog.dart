import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flowhub/core/di/di.dart';
import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/presentation/cubit/store_operation/store_operation_cubit.dart';
import 'package:flowhub/presentation/cubit/store_operation/store_operation_state.dart';

/// Popup opened by tapping a cup's RECALLED tag (and right after a manual
/// RECALL): while the cup is being remade, "Cancel RECALL" at the top puts
/// it back where it was; below it staff pick who handled it and why (a
/// reason from the list, or Other with free text) for the latest RECALL.
/// Staff come from the Staff Management screen.
class FlowHubRecallReasonDialog extends StatefulWidget {
  final double scale;
  final SubItem subItem;
  // Null once the latest RECALL is done: it can no longer be cancelled.
  final VoidCallback? onCancelRecall;
  final void Function(RecallReason reason, String? note, String? staff) onSave;

  const FlowHubRecallReasonDialog({
    super.key,
    required this.scale,
    required this.subItem,
    required this.onCancelRecall,
    required this.onSave,
  });

  static Future<void> show({
    required BuildContext context,
    required double scale,
    required SubItem subItem,
    required VoidCallback? onCancelRecall,
    required void Function(RecallReason reason, String? note, String? staff)
        onSave,
  }) {
    return showDialog(
      context: context,
      // Same scrim as FlowHubReprintLabelDialog.
      barrierColor: const Color(0x571A1C1E),
      builder: (_) => BlocProvider<StoreOperationCubit>(
        create: (_) => getIt<StoreOperationCubit>()..load(),
        child: FlowHubRecallReasonDialog(
          scale: scale,
          subItem: subItem,
          onCancelRecall: onCancelRecall,
          onSave: onSave,
        ),
      ),
    );
  }

  @override
  State<FlowHubRecallReasonDialog> createState() =>
      _FlowHubRecallReasonDialogState();
}

class _FlowHubRecallReasonDialogState extends State<FlowHubRecallReasonDialog> {
  static const Color _accent = Color(0xFFA37B42);
  static const Color _subText = Color(0x941A1C1E);

  RecallReason? _reason;
  String? _staff;
  late final TextEditingController _noteController;

  double get _s => widget.scale;

  @override
  void initState() {
    super.initState();
    final RecallRecord? recall = widget.subItem.lastRecall;
    _reason = RecallReason.fromCode(recall?.reason);
    _staff = recall?.staff;
    _noteController = TextEditingController(text: recall?.note ?? '');
    _noteController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _reason != null &&
      (_reason != RecallReason.other || _noteController.text.trim().isNotEmpty);

  TextStyle _text(double size, {FontWeight weight = FontWeight.w400, Color? color}) =>
      TextStyle(
        fontFamily: flowhubFontFamily,
        fontWeight: weight,
        fontSize: size * _s,
        height: 1.3,
        color: color ?? FlowHubColors.textPrimary87,
      );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      elevation: 0,
      child: Container(
        width: 720 * _s,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        padding: EdgeInsets.fromLTRB(48 * _s, 32 * _s, 48 * _s, 40 * _s),
        decoration: BoxDecoration(
          color: FlowHubColors.cardBg,
          borderRadius: BorderRadius.circular(40 * _s),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (widget.onCancelRecall != null) ...<Widget>[
                _cancelRecall(context),
                SizedBox(height: 24 * _s),
              ],
              Text('RECALL Reason', style: _text(36, weight: FontWeight.w700)),
              SizedBox(height: 8 * _s),
              Text(_recallSummary(), style: _text(22, color: _subText)),
              SizedBox(height: 32 * _s),
              Text('Staff', style: _text(26, weight: FontWeight.w700)),
              SizedBox(height: 12 * _s),
              _staffDropdown(),
              SizedBox(height: 32 * _s),
              Text('Reason', style: _text(26, weight: FontWeight.w700)),
              SizedBox(height: 8 * _s),
              for (final RecallReason reason in RecallReason.values)
                _reasonTile(reason),
              if (_reason == RecallReason.other) ...<Widget>[
                SizedBox(height: 8 * _s),
                TextField(
                  controller: _noteController,
                  autofocus: true,
                  maxLength: 200,
                  style: _text(26),
                  decoration: InputDecoration(
                    hintText: 'Enter the reason',
                    hintStyle: _text(26, color: _subText),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
              SizedBox(height: 32 * _s),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _button(
                      label: 'Cancel',
                      bg: const Color(0x0DA37B42),
                      fg: _subText,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                  SizedBox(width: 16 * _s),
                  Expanded(
                    child: _button(
                      label: 'Save',
                      bg: _canSave ? FlowHubColors.navy : const Color(0x421A1C1E),
                      fg: Colors.white,
                      onTap: _canSave
                          ? () {
                              Navigator.of(context).pop();
                              widget.onSave(
                                _reason!,
                                _reason == RecallReason.other
                                    ? _noteController.text.trim()
                                    : null,
                                _staff,
                              );
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// e.g. "RECALL 2 · by QR from DONE at 14:05".
  String _recallSummary() {
    final RecallRecord? recall = widget.subItem.lastRecall;
    if (recall == null) return '';
    final DateTime at = recall.recalledAt;
    final String time = '${at.hour.toString().padLeft(2, '0')}:'
        '${at.minute.toString().padLeft(2, '0')}';
    final String method =
        recall.method == RecallRecord.methodQr ? 'QR' : 'hand';
    return 'RECALL ${widget.subItem.recalls.length} · by $method from '
        '${recall.fromStage} at $time';
  }

  /// Small hint plus the underlined "Cancel RECALL" link.
  Widget _cancelRecall(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12 * _s,
      children: <Widget>[
        Text('Recalled by mistake?', style: _text(22, color: _subText)),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            Navigator.of(context).pop();
            widget.onCancelRecall!();
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8 * _s),
            child: Text(
              'Cancel RECALL',
              style: _text(22, weight: FontWeight.w700, color: _accent).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: _accent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _staffDropdown() {
    return BlocBuilder<StoreOperationCubit, StoreOperationState>(
      builder: (BuildContext context, StoreOperationState state) {
        final List<String> names = <String>[
          for (final Staff s in state.staff) s.name,
          // A name saved earlier but since removed from the list stays
          // selectable, so opening the popup doesn't lose it.
          if (_staff != null && !state.staff.any((Staff s) => s.name == _staff))
            _staff!,
        ];
        if (names.isEmpty) {
          return Text(
            state.isLoaded
                ? 'No staff yet — add staff in Staff Management.'
                : 'Loading staff…',
            style: _text(24, color: _subText),
          );
        }
        return DropdownButtonFormField<String>(
          value: _staff,
          isExpanded: true,
          // Long lists scroll inside the menu.
          menuMaxHeight: 480 * _s,
          hint: Text('Select staff', style: _text(26, color: _subText)),
          style: _text(26),
          decoration: const InputDecoration(border: OutlineInputBorder()),
          // The app theme is dark, so the menu was black with dark text:
          // a white menu like the dialog.
          dropdownColor: Colors.white,
          items: <DropdownMenuItem<String>>[
            for (final String name in names)
              DropdownMenuItem<String>(value: name, child: Text(name)),
          ],
          onChanged: (String? value) => setState(() => _staff = value),
        );
      },
    );
  }

  Widget _reasonTile(RecallReason reason) {
    return RadioListTile<RecallReason>(
      value: reason,
      groupValue: _reason,
      onChanged: (RecallReason? value) => setState(() => _reason = value),
      contentPadding: EdgeInsets.zero,
      dense: false,
      activeColor: FlowHubColors.navy,
      title: Text(reason.label, style: _text(26)),
    );
  }

  Widget _button({
    required String label,
    required Color bg,
    required Color fg,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(48 * _s),
      onTap: onTap,
      child: Container(
        height: 96 * _s,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(48 * _s),
        ),
        child: Text(label, style: _text(32, weight: FontWeight.w700, color: fg)),
      ),
    );
  }
}
