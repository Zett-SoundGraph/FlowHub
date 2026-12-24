import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/repositories/mqtt_log_recorder.dart';
import 'package:flowhub/data/repositories/mqtt_log_sync_sender.dart';
import 'package:flowhub/data/sources/remote/mqtt_log_tap_data_source.dart';
import 'package:flowhub/domain/entities/flow_log/flow_log_rejection.dart';
import 'package:flowhub/domain/repositories/flow_log_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: FlowLogRepository)
class FlowLogRepositoryImpl implements FlowLogRepository {
  FlowLogRepositoryImpl(this._tap, this._recorder, this._sender);

  final IMqttLogTapDataSource _tap;
  final MqttLogRecorder _recorder;
  final MqttLogSyncSender _sender;
  bool _started = false;

  /// 1. Starts the recorder before the store connection, so no message is
  ///    missed once it is up.
  /// 2. Starts the sender (it waits for the cloud session on its own).
  /// 3. Connects to the store broker (retries on its own).
  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _recorder.start();
    _sender.start();
    Log.i('FlowLog', 'Flow Log started');
    await _tap.start();
  }

  @override
  Stream<FlowLogRejection> get rejections => _sender.rejections;

  @override
  void resolveCompleteScan(
    String eventId, {
    int? recallScan,
    int? recallScansNeeded,
  }) =>
      _recorder.resolveCompleteScan(
        eventId,
        recallScan: recallScan,
        recallScansNeeded: recallScansNeeded,
      );
}
