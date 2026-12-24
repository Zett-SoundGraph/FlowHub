import 'package:freezed_annotation/freezed_annotation.dart';

part 'recall_record.freezed.dart';
part 'recall_record.g.dart';

/// One RECALL (remake) of a cup. A cup keeps every round: its own
/// brewStartedAt / brewCompletedAt stay the first making, and each RECALL
/// adds one of these, so a cup recalled twice has three records in all.
@freezed
abstract class RecallRecord with _$RecallRecord {
  const RecallRecord._();

  const factory RecallRecord({
    // When the cup was sent back to BREW.
    required DateTime recalledAt,
    // The QR reader that read the 3 scans (e.g. `flow-qr-reader-call01`),
    // or the Hub where staff recalled it by hand.
    String? recalledBy,
    // [methodQr] or [methodManual].
    @Default(RecallRecord.methodManual) String method,
    // The stage the cup was recalled from: CALL or DONE.
    @Default('CALL') String fromStage,
    // RecallReason.code, the free text for OTHER, and the staff member
    // (name) who recorded it — set later in the RECALL popup.
    String? reason,
    String? note,
    String? staff,
    // The remade cup's complete scan (or manual CALL): the end of this
    // round's making. Null while it is being remade.
    DateTime? brewCompletedAt,
    String? brewCompletedBy,
    // The reprinted label's peel: the start of this round's making, so the
    // remake time can be told apart from the time it waited in the queue.
    // Null when the cup was moved on without its label being peeled.
    DateTime? brewStartedAt,
    String? brewStartedBy,
    // When staff cancelled this round (recalled by mistake). A cancelled
    // round is kept for audit (SubItem.cancelledRecalls) and not counted.
    DateTime? cancelledAt,
  }) = _RecallRecord;

  /// Recalled with 3 scans on the QR reader (Call).
  static const String methodQr = 'QR';

  /// Recalled by staff on FlowHub.
  static const String methodManual = 'MANUAL';

  factory RecallRecord.fromJson(Map<String, dynamic> json) =>
      _$RecallRecordFromJson(json);

  /// Whether the cup is still being remade for this round.
  // bool get isOpen => brewCompletedAt == null;
  bool get isOpen => brewCompletedAt == null && cancelledAt == null;

  /// Whether a reason was recorded (RECALLED ✓).
  bool get hasReason => reason != null && reason!.isNotEmpty;
}
