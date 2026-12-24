import 'package:flowhub/domain/entities/flow_log/flow_log_rejection.dart';

/// The Flow Log (leader only): records the store's MQTT traffic in a local
/// buffer and syncs it to Flow Manager.
abstract interface class FlowLogRepository {
  /// Starts recording and sending (once; later calls do nothing).
  Future<void> start();

  /// Log batches Flow Manager rejected for good.
  Stream<FlowLogRejection> get rejections;

  /// Tells the Flow Log what the complete scan [eventId] (`beta/qr/complete`)
  /// turned out to be. With [recallScan] (1 ~ [recallScansNeeded]) it was a
  /// RECALL scan of a CALL / DONE cup: it is filed as `beta/qr/recall`, so
  /// Flow Cloud never takes it as the cup's Call time. Without, it stays
  /// `beta/qr/complete`.
  void resolveCompleteScan(
    String eventId, {
    int? recallScan,
    int? recallScansNeeded,
  });
}
