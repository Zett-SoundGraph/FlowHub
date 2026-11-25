/// One Active build a device can be updated (or rolled back) to
/// (`GET /api/v2/rest/store/version/builds`).
class DeviceBuild {
  const DeviceBuild({
    required this.versionId,
    required this.versionNo,
    required this.group,
    required this.releaseNote,
    required this.current,
    required this.latest,
    required this.differentGroup,
    required this.olderThanCurrent,
    this.uploadedAt,
  });

  final int versionId;
  final String versionNo;

  /// Version group (e.g. `0.3X`).
  final String group;
  final String releaseNote;

  /// Installed on the device now.
  final bool current;

  /// The device's target build ("Latest").
  final bool latest;
  final bool differentGroup;

  /// Installing it is a rollback.
  final bool olderThanCurrent;

  /// Release date.
  final DateTime? uploadedAt;
}

/// A device and the build to send it; no [versionId] means its latest.
class UpdateTarget {
  const UpdateTarget({required this.deviceId, this.versionId});

  final String deviceId;
  final int? versionId;
}
