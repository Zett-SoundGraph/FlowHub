import 'package:flowhub/domain/entities/flow_installation/device_build.dart';
import 'package:flowhub/domain/entities/flow_installation/flow_app_update_progress.dart';
import 'package:flowhub/domain/entities/flow_installation/store_device.dart';
import 'package:flowhub/domain/entities/flow_installation/update_request_result.dart';

/// Flow Installation: installing new Flow App versions on the store's
/// devices from FlowHub (FlowManager REST + the cloud MQTT broker).
abstract class FlowInstallationRepository {
  /// The store's devices and their versions. [storeId] is FlowManager's
  /// store ID (the device record's `storeId`).
  Future<StoreDevices> getStoreDevices(String storeId);

  /// The Active builds [deviceId] can be updated or rolled back to, newest
  /// first.
  Future<List<DeviceBuild>> getDeviceBuilds(String storeId, String deviceId);

  /// Asks FlowManager to update each target to its build (its latest when
  /// the target has no versionId); FlowManager sends the command to each
  /// device's FlowUpdater.
  Future<List<UpdateRequestResult>> requestUpdates(List<UpdateTarget> targets);

  /// Progress reports of [storeId]'s updates; subscribes the store's return
  /// topic on the cloud broker.
  Stream<FlowAppUpdateProgress> watchProgress(String storeId);

  /// Fires when the available Flow App versions may have changed, so the
  /// caller re-reads [getStoreDevices]:
  /// 1. a `flow/system/version` message (retained, so also right after each
  ///    subscribe);
  /// 2. each (re)connection to the cloud broker, for a release published
  ///    while the Hub was offline.
  Stream<void> get versionNotices;

  /// The last device list read from FlowManager in this run, and when; kept
  /// so the screen can show the last known status while offline.
  ({StoreDevices devices, DateTime at})? get lastKnown;

  /// Whether this tablet is connected to Flow Cloud now.
  bool get isConnected;

  /// Connection changes to Flow Cloud.
  Stream<bool> get connection;
}
