import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flowhub/domain/entities/recall/recall_record.dart';
import 'package:flowhub/domain/entities/selected_option/selected_option.dart';
import 'package:flowhub/domain/enums/order_status.dart';
import 'package:flowhub/domain/enums/order_type.dart';
import 'package:flowhub/domain/enums/production_stage.dart';

part 'sub_item.freezed.dart';
part 'sub_item.g.dart';

@freezed
abstract class SubItem with _$SubItem {
  const SubItem._();

  const factory SubItem({
    @Default('') String menuName,
    @Default(OrderStatus.pending) OrderStatus status,
    @Default(0.0) double progress,
    @Default([]) List<String> logs,
    @Default(false) bool isExtracting,
    @Default(false) bool isError,
    String? errorCode,
    @Default('Pending') String currentStage,
    // Real per-order customer selections, from a real kiosk order — e.g.
    // 'ICED'/'HOT', 'MD'/'LG', and the exact options+quantities picked.
    // Empty for orders with no real data yet (e.g. the dev test-order
    // button), in which case the UI falls back to the menu's static
    // default-recipe resolution instead.
    @Default('') String skuNo,
    @Default('') String temp,
    @Default('') String size,
    @Default([]) List<SelectedOption> selectedOptions,
    // Estimated-time gauge phase tracking (see GetRecipeTimingUseCase) — ALL
    // production types use this same estimated-duration engine, not real
    // hardware telemetry (Caye's own 0x24 packets only carry meaningful
    // values for straight espresso, so they're display-text-only now — see
    // _applyProgressToSubItem). The leader's periodic tick interpolates
    // `progress` between phaseStartProgress and phaseTargetProgress over
    // phaseDurationSeconds: the Nudof phase starts at label-DETACH (no real
    // signal exists at all for it), the Caye phase starts at Caye's real
    // 0x22 status=1 signal, and both hold just below their target until a
    // real signal (Caye 0x22 status=3, or the QR complete scan for the
    // final 1.0) snaps the value exactly. Null phaseStartedAt means no
    // phase is currently active (e.g. still Pending, or already finalized).
    DateTime? phaseStartedAt,
    @Default(0.0) double phaseStartProgress,
    @Default(0.0) double phaseTargetProgress,
    @Default(0) int phaseDurationSeconds,
    // Bottom-bar-message-worthy production event — see ProductionStage.
    @Default(ProductionStage.none) ProductionStage stage,
    // WLED guidance-light color for this one drink (e.g. "#FF0000") — assigned
    // once, in order, from a fixed 16-color rotation when the order's items
    // are first created from a real kiosk order (see FlowHubCubit's kiosk-order
    // handling), so two drinks in the SAME order never collide. Null for
    // orders that never went through that path (e.g. synthetic test orders).
    String? ledColorHex,
    // POS (Smaregi) items: true = made by hand, never sent to a machine
    // (Caye or the Nudof dispenser). Also true for an UNMAPPED SKU, which
    // has no recipe.
    @Default(false) bool manual,
    // POS item type (COFFEE, TEA, FOOD) and this cup's amount, kept for
    // order sync; null for kiosk items.
    String? itemType,
    // Takeout or dine-in for this cup (POS / kiosk `items[].orderType`, or
    // the order's own when it has one value); null when unknown. Shown as
    // T / D next to the menu name, a hint for preparing the cup only.
    // ignore: invalid_annotation_target
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    OrderType? orderType,
    int? amount,
    // Order sync times, each set once: brewing started when this cup's
    // label was detached (or it was moved into BREW by hand); brewing
    // completed at the complete-station scan (or a manual CALL). *By is
    // the device that did it (e.g. `flow-qr-reader-call`, or this Hub).
    DateTime? brewStartedAt,
    String? brewStartedBy,
    DateTime? brewCompletedAt,
    String? brewCompletedBy,
    // DUMP (a picked-up cup that was thrown away): set when staff mark the
    // cup DUMP on its DONE label (also in an order marked DUMP as a whole,
    // Order.dumpDueAt). The cup stays DONE (pickedUp); only these fields
    // mark it. dumpedBy is the Hub that marked it.
    DateTime? dumpedAt,
    String? dumpedBy,
    // The reason staff picked in the DUMP popup (DumpReason.code), the
    // free text for OTHER, and the staff member (name) who recorded it.
    String? dumpReason,
    String? dumpNote,
    String? dumpStaff,
    // The cup's stage (NEW / BREW / CALL) when its order was DUMPed at EOD:
    // a cup still NEW wasted no drink. Null for any other DUMP.
    String? dumpStage,
    // RECALL (remake): one record per round, oldest first (see
    // RecallRecord). The cup's own brew times above stay the first making.
    @Default([]) List<RecallRecord> recalls,
    // RECALL rounds staff cancelled (recalled by mistake), oldest first:
    // kept for audit with their cancelledAt, never counted as a RECALL.
    @Default([]) List<RecallRecord> cancelledRecalls,
    // RECALL by QR: complete scans of this cup's label while it is CALL or
    // DONE, counted within FlowHubCubit's RECALL scan window. FlowHub shows
    // the progress (RECALL 1/3); reset when the window passes. Not sent to
    // the cloud.
    @Default(0) int recallScanCount,
    DateTime? recallScanAt,
  }) = _SubItem;

  factory SubItem.initial(String menuName) => SubItem(
        menuName: menuName,
        logs: ['⏳ Pending...'],
      );

  factory SubItem.fromJson(Map<String, dynamic> json) =>
      _$SubItemFromJson(json);

  /// Food item (POS item type FOOD): no machine, and two of them share one
  /// label (see [Order.labelGroups]).
  bool get isFood => itemType == 'FOOD';

  /// Whether this cup was marked DUMP.
  bool get isDumped => dumpedAt != null;

  /// Whether this cup is DUMP as it stands: marked DUMP and not recalled
  /// since. A DUMP cup recalled for a remake keeps its DUMP fields (the
  /// wasted drink stays in the reports), but the remade cup is not DUMP.
  bool get isDumpActive {
    final DateTime? at = dumpedAt;
    if (at == null) return false;
    final RecallRecord? last = lastRecall;
    return last == null || last.recalledAt.isBefore(at);
  }

  /// Whether a DUMP reason was recorded for this cup (DUMP ✓).
  bool get hasDumpReason => dumpReason != null && dumpReason!.isNotEmpty;

  /// Whether this cup was ever recalled.
  bool get isRecalled => recalls.isNotEmpty;

  /// The latest RECALL round, or null when never recalled.
  RecallRecord? get lastRecall => recalls.isEmpty ? null : recalls.last;

  /// Whether this cup is being remade (its latest RECALL round is open).
  bool get isBeingRemade => lastRecall?.isOpen ?? false;
}
