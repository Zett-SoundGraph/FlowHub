import 'package:flowhub/domain/entities/flow_installation/flow_app_update_progress.dart';
import 'package:flowhub/domain/entities/flow_installation/store_device.dart';

/// Which section of the Update Manager a device card sits in.
enum DeviceCardKind {
  /// The last update failed and the device is still behind.
  failed,

  /// Behind its latest build, online, nothing running.
  available,

  /// An update request is running.
  inProgress,

  /// The device is offline.
  offline,

  /// On its latest build.
  upToDate,

  /// This tablet is offline: last known state only.
  unknown,
}

/// Step of a running update, as the four-step bar shows it.
enum UpdatePhase { requested, downloading, installing, confirming }

/// One device as the screen shows it: the FlowManager row plus the newest
/// live progress report.
class DeviceView {
  const DeviceView({
    required this.device,
    required this.kind,
    this.phase,
    this.percent,
    this.attempt,
    this.maxAttempts,
    this.reason,
    this.waitReason,
    this.targetVersion,
    this.updatedRecently = false,
  });

  final StoreDevice device;
  final DeviceCardKind kind;

  /// While [DeviceCardKind.inProgress] (also kept for an offline device that
  /// lost its connection mid-update).
  final UpdatePhase? phase;
  final int? percent;
  final int? attempt;
  final int? maxAttempts;

  /// Failure reason (failed, or the previous attempt of a retry).
  final String? reason;
  final String? waitReason;

  /// The version a running or failed update installs.
  final String? targetVersion;

  /// Its update completed within [DeviceViews.recentWindow].
  final bool updatedRecently;

  String get deviceId => device.deviceId;
}

/// The header of the Update Manager.
class UpdateSummary {
  const UpdateSummary({
    required this.failed,
    required this.ready,
    required this.updating,
    required this.finishing,
    required this.offline,
    required this.updatedRecently,
  });

  final int failed;
  final int ready;
  final int updating;

  /// Of [updating], those only waiting for the device to confirm.
  final int finishing;
  final int offline;
  final int updatedRecently;

  /// Devices that need an update and can get one now (Update all).
  int get needUpdate => failed + ready;

  bool get allUpToDate => needUpdate == 0 && updating == 0 && offline == 0;
}

/// Builds [DeviceView]s and the [UpdateSummary] from FlowManager's device
/// rows and the live progress reports.
class DeviceViews {
  DeviceViews._();

  static const Duration recentWindow = Duration(minutes: 10);

  static const Set<String> _requestedStates = <String>{
    'QUEUED',
    'REQUESTED',
    'SENT',
    'RECEIVED',
    'WAITING',
  };
  static const Set<String> _confirmingStates = <String>{
    'INSTALLED',
    'CONFIRMING',
  };

  /// One device.
  /// 1. This tablet offline → [DeviceCardKind.unknown].
  /// 2. The newest report of the device's request wins over the row's
  ///    `update`; a COMPLETED report whose version the row does not show yet
  ///    is still confirming.
  /// 3. Offline device → offline (the running step is kept).
  /// 4. Running → in progress; FAILED and still behind → failed; behind →
  ///    available; else up to date.
  static DeviceView of(
    StoreDevice device,
    FlowAppUpdateProgress? report, {
    required bool tabletOnline,
    DateTime? now,
  }) {
    final DateTime clock = now ?? DateTime.now();
    final bool recent =
        device.installedAt != null &&
        clock.difference(device.installedAt!) < recentWindow;
    if (!tabletOnline) {
      return DeviceView(device: device, kind: DeviceCardKind.unknown);
    }
    final DeviceUpdateInfo? update = device.update;
    final bool reportIsCurrent =
        report != null &&
        (update == null ||
            report.requestId.isEmpty ||
            report.requestId == update.requestId ||
            !update.isFinished);
    String status = update?.status ?? '';
    int? percent = update?.progressPercent;
    int? attempt = update?.attemptNo;
    int? maxAttempts = update?.maxAttempts;
    String? reason = update?.failureReason;
    String? waitReason = update?.waitReason;
    String? target = update?.targetVersion;
    if (reportIsCurrent) {
      status = report.state;
      percent = report.progress ?? percent;
      attempt = report.attempt ?? attempt;
      maxAttempts = report.maxAttempts ?? maxAttempts;
      reason = report.reason ?? reason;
      waitReason = report.waitReason;
      target = report.targetVersion ?? target;
      if (status == 'COMPLETED' &&
          report.installedVersion != null &&
          report.installedVersion != device.currentVersion) {
        status = 'CONFIRMING';
      }
    }
    final UpdatePhase? phase = _phase(status);
    if (!device.isOnline) {
      return DeviceView(
        device: device,
        kind: DeviceCardKind.offline,
        phase: phase,
        percent: percent,
        targetVersion: target,
      );
    }
    if (phase != null) {
      return DeviceView(
        device: device,
        kind: DeviceCardKind.inProgress,
        phase: phase,
        percent: percent,
        attempt: attempt,
        maxAttempts: maxAttempts,
        reason: reason,
        waitReason: waitReason,
        targetVersion: target,
      );
    }
    if (status == 'FAILED' && device.updateAvailable) {
      return DeviceView(
        device: device,
        kind: DeviceCardKind.failed,
        attempt: attempt,
        maxAttempts: maxAttempts,
        reason: reason,
        targetVersion: target,
      );
    }
    return DeviceView(
      device: device,
      kind: device.updateAvailable
          ? DeviceCardKind.available
          : DeviceCardKind.upToDate,
      updatedRecently: recent && !device.updateAvailable,
    );
  }

  static UpdatePhase? _phase(String status) {
    if (_requestedStates.contains(status)) return UpdatePhase.requested;
    if (status == 'DOWNLOADING') return UpdatePhase.downloading;
    if (status == 'INSTALLING') return UpdatePhase.installing;
    if (_confirmingStates.contains(status)) return UpdatePhase.confirming;
    return null;
  }

  static UpdateSummary summary(List<DeviceView> views) => UpdateSummary(
    failed: _count(views, DeviceCardKind.failed),
    ready: _count(views, DeviceCardKind.available),
    updating: _count(views, DeviceCardKind.inProgress),
    finishing: views
        .where(
          (DeviceView v) =>
              v.kind == DeviceCardKind.inProgress &&
              v.phase == UpdatePhase.confirming,
        )
        .length,
    offline: _count(views, DeviceCardKind.offline),
    updatedRecently: views.where((DeviceView v) => v.updatedRecently).length,
  );

  static int _count(List<DeviceView> views, DeviceCardKind kind) =>
      views.where((DeviceView v) => v.kind == kind).length;
}
