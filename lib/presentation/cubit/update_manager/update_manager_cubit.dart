import 'dart:async';

import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/domain/entities/device/device.dart';
import 'package:flowhub/domain/entities/flow_installation/device_build.dart';
import 'package:flowhub/domain/entities/flow_installation/flow_app_update_progress.dart';
import 'package:flowhub/domain/entities/flow_installation/store_device.dart';
import 'package:flowhub/domain/entities/flow_installation/update_request_result.dart';
import 'package:flowhub/domain/repositories/device_repository.dart';
import 'package:flowhub/domain/repositories/flow_installation_repository.dart';
import 'package:flowhub/presentation/cubit/update_manager/update_device_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'update_manager_state.dart';

/// Update Manager screen (Flow Installation, leader only): lists the store's
/// devices with their Flow App versions, lets the operator pick a version,
/// sends update / rollback requests through FlowManager and shows each
/// device's progress live.
@injectable
class UpdateManagerCubit extends Cubit<UpdateManagerState> {
  UpdateManagerCubit(this._devices, this._installation)
    : super(const UpdateManagerState());

  static const String _tag = 'UpdateManager';

  /// Wait after a final report before re-reading the device list, so
  /// FlowManager has stored the new version.
  static const Duration _refreshAfterFinal = Duration(seconds: 3);

  final DeviceRepository _devices;
  final FlowInstallationRepository _installation;

  StreamSubscription<FlowAppUpdateProgress>? _progressSubscription;
  StreamSubscription<void>? _versionSubscription;
  StreamSubscription<bool>? _connectionSubscription;
  Timer? _refreshTimer;

  /// Every device as the screen shows it, with the live reports.
  List<DeviceView> get views => <DeviceView>[
    for (final StoreDevice d in state.devices)
      DeviceViews.of(
        d,
        state.progress[d.deviceId],
        tabletOnline: state.tabletOnline,
      ),
  ];

  /// 1. Shows the last known device list of this run right away, if any.
  /// 2. Reads the store ID from the FlowUpdater device record; an
  ///    unregistered device shows an error.
  /// 3. Watches progress reports, new releases and the connection (once).
  /// 4. Loads the device list.
  Future<void> load() async {
    final ({StoreDevices devices, DateTime at})? last = _installation.lastKnown;
    emit(state.copyWith(
      status: last == null
          ? UpdateManagerStatus.loading
          : UpdateManagerStatus.ready,
      devices: last?.devices.devices ?? state.devices,
      loadedAt: last?.at ?? state.loadedAt,
      tabletOnline: _installation.isConnected,
    ));
    final Device device;
    try {
      device = await _devices.getDeviceInfo();
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(
          status: UpdateManagerStatus.error,
          banner: UpdateBanner(
            kind: UpdateBannerKind.error,
            message: 'Device info unavailable: $e',
          ),
        ));
      }
      return;
    }
    if (isClosed) {
      return;
    }
    final String storeId = device.storeId;
    if (storeId.isEmpty) {
      emit(state.copyWith(
        status: UpdateManagerStatus.error,
        banner: const UpdateBanner(
          kind: UpdateBannerKind.error,
          message: 'This device is not registered to a store yet.',
        ),
      ));
      return;
    }
    if (_progressSubscription == null || state.storeId != storeId) {
      await _progressSubscription?.cancel();
      _progressSubscription =
          _installation.watchProgress(storeId).listen(_onProgress);
    }
    _versionSubscription ??= _installation.versionNotices.listen(
      (_) => unawaited(refresh()),
    );
    _connectionSubscription ??= _installation.connection.listen(_onConnection);
    emit(state.copyWith(storeId: storeId));
    await refresh();
  }

  /// Re-reads the device list.
  /// 1. This tablet offline: keeps the last known list and shows the offline
  ///    banner.
  /// 2. A latest version that changed since the last read shows the
  ///    new-release banner, and those devices go back to their latest.
  /// 3. A failed read keeps the last list and shows the error banner.
  Future<void> refresh() async {
    if (state.storeId.isEmpty) {
      return;
    }
    if (!_installation.isConnected) {
      emit(state.copyWith(
        tabletOnline: false,
        status: state.devices.isEmpty
            ? UpdateManagerStatus.error
            : UpdateManagerStatus.ready,
        banner: UpdateBanner(
          kind: UpdateBannerKind.offline,
          message:
              'This tablet is not connected to the network. Showing the last '
              'known status from ${_hm(state.loadedAt)}. Updates are paused '
              'until it reconnects.',
        ),
      ));
      return;
    }
    try {
      final StoreDevices r = await _installation.getStoreDevices(state.storeId);
      if (isClosed) {
        return;
      }
      final UpdateBanner? release = _releaseBanner(state.devices, r.devices);
      final Map<String, int> selected = <String, int>{...state.selected};
      if (release != null) {
        for (final StoreDevice d in r.devices) {
          final StoreDevice? before = _find(state.devices, d.deviceId);
          if (before != null && before.latestVersion != d.latestVersion) {
            selected.remove(d.deviceId);
          }
        }
      }
      final bool clearOffline =
          state.banner?.kind == UpdateBannerKind.offline ||
          state.banner?.kind == UpdateBannerKind.error;
      emit(state.copyWith(
        status: UpdateManagerStatus.ready,
        devices: r.devices,
        loadedAt: DateTime.now(),
        tabletOnline: true,
        selected: selected,
        banner: release ?? (clearOffline ? null : state.banner),
      ));
    } catch (e) {
      if (isClosed) {
        return;
      }
      Log.w(_tag, 'Device list failed: $e');
      emit(state.copyWith(
        status: state.devices.isEmpty
            ? UpdateManagerStatus.error
            : UpdateManagerStatus.ready,
        banner: UpdateBanner(
          kind: UpdateBannerKind.error,
          message: state.loadedAt == null
              ? 'Could not check for updates. Check the store network, then '
                    'try again.'
              : 'Could not check for updates. Showing results from '
                    '${_hm(state.loadedAt)}.\nCheck the store network, then '
                    'try again.',
        ),
      ));
    }
  }

  /// "New version X was released today for APP" for an app whose latest
  /// version changed since [before] (none on the first read).
  UpdateBanner? _releaseBanner(
    List<StoreDevice> before,
    List<StoreDevice> after,
  ) {
    if (before.isEmpty) {
      return null;
    }
    for (final StoreDevice d in after) {
      final StoreDevice? old = _find(before, d.deviceId);
      if (old == null ||
          old.latestVersion.isEmpty ||
          old.latestVersion == d.latestVersion ||
          !d.updateAvailable) {
        continue;
      }
      final DateTime? released = d.releaseDate;
      final DateTime now = DateTime.now();
      final bool today =
          released != null &&
          released.year == now.year &&
          released.month == now.month &&
          released.day == now.day;
      return UpdateBanner(
        kind: UpdateBannerKind.info,
        message:
            'New version ${d.latestVersion} was released'
            '${today ? ' today' : ''} for ${d.appType}.\nIt is now marked '
            'Latest and selected by default.',
      );
    }
    return null;
  }

  /// Opens or closes a card; opening reads the device's builds once.
  void toggleExpanded(String deviceId) {
    final Set<String> expanded = <String>{...state.expanded};
    if (!expanded.remove(deviceId)) {
      expanded.add(deviceId);
      unawaited(loadBuilds(deviceId));
    }
    emit(state.copyWith(expanded: expanded));
  }

  /// Reads the builds of [deviceId] (once per screen).
  Future<void> loadBuilds(String deviceId) async {
    if (state.builds.containsKey(deviceId) || state.storeId.isEmpty) {
      return;
    }
    try {
      final List<DeviceBuild> builds = await _installation.getDeviceBuilds(
        state.storeId,
        deviceId,
      );
      if (isClosed) {
        return;
      }
      emit(state.copyWith(
        builds: <String, List<DeviceBuild>>{...state.builds, deviceId: builds},
      ));
    } catch (e) {
      Log.w(_tag, 'Builds of $deviceId failed: $e');
    }
  }

  /// Picks the build [versionId] for [deviceId].
  void selectVersion(String deviceId, int versionId) {
    emit(state.copyWith(
      selected: <String, int>{...state.selected, deviceId: versionId},
    ));
  }

  /// Back to the device's latest build.
  void useLatest(String deviceId) {
    emit(state.copyWith(
      selected: <String, int>{...state.selected}..remove(deviceId),
    ));
  }

  /// The build picked for [deviceId] to update to: the operator's pick, or
  /// its latest.
  int? updateTargetOf(StoreDevice device) =>
      state.selected[device.deviceId] ?? device.latestVersionId;

  /// The build picked for a rollback: the operator's pick, or the newest
  /// build older than the installed one.
  int? rollbackTargetOf(String deviceId) {
    final int? picked = state.selected[deviceId];
    if (picked != null) {
      return picked;
    }
    for (final DeviceBuild b in state.builds[deviceId] ?? <DeviceBuild>[]) {
      if (b.olderThanCurrent) {
        return b.versionId;
      }
    }
    return null;
  }

  /// Updates one device to its picked build (also "Retry").
  Future<void> update(String deviceId) async {
    final StoreDevice? device = _find(state.devices, deviceId);
    if (device == null) {
      return;
    }
    final int? picked = state.selected[deviceId];
    await _request(<UpdateTarget>[
      UpdateTarget(
        deviceId: deviceId,
        versionId: picked == device.latestVersionId ? null : picked,
      ),
    ]);
  }

  /// Updates every device that needs an update and can get one now, each to
  /// its picked build.
  Future<void> updateAll() async {
    final List<UpdateTarget> targets = <UpdateTarget>[
      for (final DeviceView v in views)
        if (v.kind == DeviceCardKind.available ||
            v.kind == DeviceCardKind.failed)
          UpdateTarget(
            deviceId: v.deviceId,
            versionId: state.selected[v.deviceId] == v.device.latestVersionId
                ? null
                : state.selected[v.deviceId],
          ),
    ];
    await _request(targets);
  }

  /// Rolls one device back to its picked older build.
  Future<void> rollBack(String deviceId) async {
    final int? versionId = rollbackTargetOf(deviceId);
    if (versionId == null) {
      return;
    }
    await _request(<UpdateTarget>[
      UpdateTarget(deviceId: deviceId, versionId: versionId),
    ], rollback: true);
  }

  /// 1. Marks the devices as requesting and sends the request.
  /// 2. Shows the result as a banner, then reloads the list.
  Future<void> _request(
    List<UpdateTarget> targets, {
    bool rollback = false,
  }) async {
    if (targets.isEmpty || !state.tabletOnline) {
      return;
    }
    final List<String> ids = <String>[
      for (final UpdateTarget t in targets) t.deviceId,
    ];
    emit(state.copyWith(requesting: <String>{...state.requesting, ...ids}));
    UpdateBanner banner;
    try {
      banner = _resultBanner(
        await _installation.requestUpdates(targets),
        rollback: rollback,
      );
    } catch (e) {
      banner = UpdateBanner(
        kind: UpdateBannerKind.error,
        message: 'Update request failed: $e',
      );
    }
    if (isClosed) {
      return;
    }
    emit(state.copyWith(
      requesting: <String>{...state.requesting}..removeAll(ids),
      banner: banner,
    ));
    await refresh();
  }

  UpdateBanner _resultBanner(
    List<UpdateRequestResult> results, {
    required bool rollback,
  }) {
    final List<UpdateRequestResult> queued = results
        .where((UpdateRequestResult r) => r.isQueued)
        .toList();
    final List<String> others = <String>[
      for (final UpdateRequestResult r in results)
        if (!r.isQueued)
          '${r.deviceName.isEmpty ? r.deviceId : r.deviceName}: ${r.result}'
              '${r.message.isEmpty ? '' : ' (${r.message})'}',
    ];
    if (queued.isEmpty) {
      return UpdateBanner(
        kind: UpdateBannerKind.error,
        message: others.isEmpty
            ? 'The update was not requested.'
            : others.join('\n'),
      );
    }
    final String action = rollback ? 'Roll back' : 'Update';
    final String first = queued.length == 1
        ? '$action to ${queued.first.targetVersion} requested for '
              '${_name(queued.first)}.'
        : '$action requested for ${queued.length} devices.';
    return UpdateBanner(
      kind: UpdateBannerKind.info,
      message: <String>[first, ...others].join('\n'),
      deviceId: queued.length == 1 ? queued.first.deviceId : null,
    );
  }

  /// Dismisses the banner.
  void dismissBanner() => emit(state.copyWith(banner: null));

  /// Opens [deviceId]'s card and asks the screen to scroll to it.
  void viewDevice(String deviceId) {
    unawaited(loadBuilds(deviceId));
    emit(state.copyWith(
      expanded: <String>{...state.expanded, deviceId},
      focusDeviceId: deviceId,
      focusSeq: state.focusSeq + 1,
    ));
  }

  /// Back online re-reads the list; offline shows the offline banner.
  void _onConnection(bool connected) {
    if (connected) {
      unawaited(refresh());
    } else {
      emit(state.copyWith(tabletOnline: false));
      unawaited(refresh());
    }
  }

  /// Keeps the highest-seq report per device; a final report re-reads the
  /// device list shortly after, and COMPLETED shows the success banner.
  void _onProgress(FlowAppUpdateProgress report) {
    final FlowAppUpdateProgress? current = state.progress[report.deviceId];
    if (current != null &&
        current.requestId == report.requestId &&
        current.seq > report.seq) {
      return;
    }
    Log.d(
      _tag,
      '${report.deviceId} ${report.state}'
      '${report.progress == null ? '' : ' ${report.progress}%'}',
    );
    final StoreDevice? device = _find(state.devices, report.deviceId);
    emit(state.copyWith(
      progress: <String, FlowAppUpdateProgress>{
        ...state.progress,
        report.deviceId: report,
      },
      banner: report.state == 'COMPLETED' && device != null
          ? UpdateBanner(
              kind: UpdateBannerKind.success,
              message:
                  '${device.deviceName} was updated to '
                  '${report.installedVersion ?? report.targetVersion ?? ''}.',
              deviceId: device.deviceId,
            )
          : state.banner,
    ));
    if (report.isFinal) {
      _refreshTimer?.cancel();
      _refreshTimer = Timer(_refreshAfterFinal, () => unawaited(refresh()));
    }
  }

  static StoreDevice? _find(List<StoreDevice> devices, String deviceId) {
    for (final StoreDevice d in devices) {
      if (d.deviceId == deviceId) {
        return d;
      }
    }
    return null;
  }

  static String _name(UpdateRequestResult r) =>
      r.deviceName.isEmpty ? r.deviceId : r.deviceName;

  static String _hm(DateTime? time) => time == null
      ? '-'
      : '${time.hour.toString().padLeft(2, '0')}:'
            '${time.minute.toString().padLeft(2, '0')}';

  @override
  Future<void> close() async {
    _refreshTimer?.cancel();
    await _progressSubscription?.cancel();
    await _versionSubscription?.cancel();
    await _connectionSubscription?.cancel();
    return super.close();
  }
}
