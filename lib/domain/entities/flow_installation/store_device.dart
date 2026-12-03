/// One device of the store and its Flow App version, as FlowManager reports
/// it (`GET /api/v2/rest/device/state`).
class StoreDevice {
  const StoreDevice({
    required this.deviceId,
    required this.deviceName,
    required this.appType,
    required this.deviceStatus,
    required this.currentVersion,
    required this.latestVersionId,
    required this.latestVersion,
    required this.releaseNote,
    required this.updateAvailable,
    required this.updateStatus,
    this.releaseDate,
    this.installedAt,
    this.update,
  });

  final String deviceId;
  final String deviceName;

  /// FlowManager app type (e.g. `FLOW_HUB`, `FLOW_KIOSK`).
  final String appType;

  /// Online state FlowManager holds for the device (e.g. `ONLINE`).
  final String deviceStatus;

  /// Installed Flow App version; empty when unknown.
  final String currentVersion;

  /// Version ID of the build this device should run (its "Latest").
  final int? latestVersionId;
  final String latestVersion;

  /// Release note of [latestVersion].
  final String releaseNote;

  /// The device is behind [latestVersion].
  final bool updateAvailable;

  /// Status of the device's latest update request (e.g. `QUEUED`,
  /// `COMPLETED`, `FAILED`); empty when there was none.
  final String updateStatus;

  /// When [latestVersion] was released.
  final DateTime? releaseDate;

  /// When the device's latest update completed.
  final DateTime? installedAt;

  /// The device's latest update request, if any.
  final DeviceUpdateInfo? update;

  /// Reachable: any status but OFFLINE (e.g. SERVING_ORDER while an update
  /// waits for the orders to finish). An empty status counts as offline.
  // bool get isOnline => deviceStatus == 'ONLINE';
  bool get isOnline => deviceStatus.isNotEmpty && deviceStatus != 'OFFLINE';
}

/// The latest update request of a device (`update` of a device/state row).
class DeviceUpdateInfo {
  const DeviceUpdateInfo({
    required this.requestId,
    required this.status,
    required this.isRollback,
    required this.targetVersion,
    this.progressPercent,
    this.attemptNo,
    this.maxAttempts,
    this.failureReason,
    this.waitReason,
    this.finishedAt,
  });

  final String requestId;

  /// e.g. QUEUED, RECEIVED, WAITING, DOWNLOADING, INSTALLING, COMPLETED,
  /// FAILED.
  final String status;
  final bool isRollback;
  final String targetVersion;
  final int? progressPercent;
  final int? attemptNo;
  final int? maxAttempts;

  /// Why it failed (e.g. `INSTALL_FAILED`).
  final String? failureReason;

  /// Why it waits (e.g. `SERVING_ORDER`).
  final String? waitReason;
  final DateTime? finishedAt;

  bool get isFinished => status == 'COMPLETED' || status == 'FAILED';
}

/// The store's devices plus how many are behind.
class StoreDevices {
  const StoreDevices({required this.pending, required this.devices});

  /// Devices that are behind.
  final int pending;
  final List<StoreDevice> devices;

  /// Devices that can be updated now.
  List<StoreDevice> get updatable =>
      devices.where((StoreDevice d) => d.updateAvailable).toList();
}
