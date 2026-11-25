import 'package:flowhub/domain/entities/flow_log/flow_log_rejection.dart';

/// The Flow Log (leader only): records the store's MQTT traffic in a local
/// buffer and syncs it to Flow Manager.
abstract interface class FlowLogRepository {
  /// Starts recording and sending (once; later calls do nothing).
  Future<void> start();

  /// Log batches Flow Manager rejected for good.
  Stream<FlowLogRejection> get rejections;
}
