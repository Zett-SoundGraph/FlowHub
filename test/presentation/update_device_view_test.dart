import 'package:flowhub/domain/entities/flow_installation/flow_app_update_progress.dart';
import 'package:flowhub/domain/entities/flow_installation/store_device.dart';
import 'package:flowhub/presentation/cubit/update_manager/update_device_view.dart';
import 'package:flutter_test/flutter_test.dart';

StoreDevice _device({
  String id = 'D1',
  bool online = true,
  bool behind = false,
  String current = '0.40.1',
  String latest = '0.41.1',
  DeviceUpdateInfo? update,
  DateTime? installedAt,
}) => StoreDevice(
  deviceId: id,
  deviceName: 'FlowHub-Leader',
  appType: 'FLOW_HUB',
  deviceStatus: online ? 'ONLINE' : 'OFFLINE',
  currentVersion: current,
  latestVersionId: 1,
  latestVersion: latest,
  releaseNote: 'note',
  updateAvailable: behind,
  updateStatus: update?.status ?? '',
  installedAt: installedAt,
  update: update,
);

DeviceUpdateInfo _update(String status, {String id = 'R1', String? reason}) =>
    DeviceUpdateInfo(
      requestId: id,
      status: status,
      isRollback: false,
      targetVersion: '0.41.1',
      attemptNo: 3,
      maxAttempts: 3,
      failureReason: reason,
    );

FlowAppUpdateProgress _report(
  String state, {
  String id = 'R1',
  int? progress,
  String? installed,
}) => FlowAppUpdateProgress(
  deviceId: 'D1',
  requestId: id,
  seq: 1,
  state: state,
  progress: progress,
  installedVersion: installed,
  targetVersion: '0.41.1',
);

void main() {
  test('behind and nothing running: available', () {
    expect(
      DeviceViews.of(_device(behind: true), null, tabletOnline: true).kind,
      DeviceCardKind.available,
    );
  });

  test('on the latest: up to date, recently when installed lately', () {
    final DateTime now = DateTime(2026, 11, 25, 12);
    final DeviceView v = DeviceViews.of(
      _device(installedAt: now.subtract(const Duration(minutes: 2))),
      null,
      tabletOnline: true,
      now: now,
    );
    expect(v.kind, DeviceCardKind.upToDate);
    expect(v.updatedRecently, isTrue);
  });

  test('a failed update while still behind needs attention', () {
    final DeviceView v = DeviceViews.of(
      _device(
        behind: true,
        update: _update('FAILED', reason: 'INSTALL_FAILED'),
      ),
      null,
      tabletOnline: true,
    );
    expect(v.kind, DeviceCardKind.failed);
    expect(v.reason, 'INSTALL_FAILED');
    expect(v.attempt, 3);
  });

  test('a live report wins over the device row', () {
    final DeviceView v = DeviceViews.of(
      _device(behind: true, update: _update('QUEUED')),
      _report('DOWNLOADING', progress: 35),
      tabletOnline: true,
    );
    expect(v.kind, DeviceCardKind.inProgress);
    expect(v.phase, UpdatePhase.downloading);
    expect(v.percent, 35);
  });

  test('COMPLETED not yet shown by the row is still confirming', () {
    final DeviceView v = DeviceViews.of(
      _device(behind: true, update: _update('INSTALLING')),
      _report('COMPLETED', installed: '0.41.1'),
      tabletOnline: true,
    );
    expect(v.kind, DeviceCardKind.inProgress);
    expect(v.phase, UpdatePhase.confirming);
  });

  test('an old report of a finished request is ignored', () {
    final DeviceView v = DeviceViews.of(
      _device(update: _update('COMPLETED', id: 'R2')),
      _report('DOWNLOADING', id: 'R1'),
      tabletOnline: true,
    );
    expect(v.kind, DeviceCardKind.upToDate);
  });

  test('an offline device is offline, keeping its running step', () {
    final DeviceView v = DeviceViews.of(
      _device(online: false, behind: true, update: _update('INSTALLING')),
      null,
      tabletOnline: true,
    );
    expect(v.kind, DeviceCardKind.offline);
    expect(v.phase, UpdatePhase.installing);
  });

  test('this tablet offline: unknown', () {
    expect(
      DeviceViews.of(_device(behind: true), null, tabletOnline: false).kind,
      DeviceCardKind.unknown,
    );
  });

  test('summary counts', () {
    final List<DeviceView> views = <DeviceView>[
      DeviceViews.of(_device(id: 'A', behind: true), null, tabletOnline: true),
      DeviceViews.of(
        _device(id: 'B', behind: true, update: _update('FAILED')),
        null,
        tabletOnline: true,
      ),
      DeviceViews.of(
        _device(id: 'C', behind: true, update: _update('INSTALLING')),
        null,
        tabletOnline: true,
      ),
      DeviceViews.of(_device(id: 'D', online: false), null, tabletOnline: true),
    ];
    final UpdateSummary s = DeviceViews.summary(views);
    expect(s.ready, 1);
    expect(s.failed, 1);
    expect(s.needUpdate, 2);
    expect(s.updating, 1);
    expect(s.offline, 1);
    expect(s.allUpToDate, isFalse);
  });
}
