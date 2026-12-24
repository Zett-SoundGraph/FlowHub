part of 'flowhub_cubit.dart';

/// The store's device list for Device Management: the leader adds a device
/// the first time it is seen connected, and it stays until staff remove it.
/// The list goes to followers in leader/update and they show the same one;
/// a removal on a follower is done by the leader.
/// - Heartbeat devices: a live (not retained) heartbeat adds it.
/// - Devices this Hub connects to itself (label printer, Caye, Nudof,
///   WLEDs; see [KnownDeviceIds]): added while their status is on. A device
///   staff removed comes back only when it is seen turning on after the
///   start-up settles ([_knownDevicesSettleTime]), not from a retained
///   status on the broker.
extension _FlowHubCubitKnownDevicesExtension on FlowHubCubit {
  static const Duration _knownDevicesSettleTime = Duration(seconds: 15);

  void _startKnownDevices() {
    _knownDevicesSubscription =
        _observeKnownDevices().listen((List<KnownDevice> devices) {
      _knownDeviceIds = <String>[for (final KnownDevice d in devices) d.id];
      this._refreshBrewProgress();
      if (FlowHubIdentity.role == FlowHubRole.leader) {
        _scheduleLeaderBroadcast();
      }
      if (_knownDevicesLoaded) return;
      _knownDevicesLoaded = true;
      _registerConnectedDevices(null, state);
    });
    if (FlowHubIdentity.role == FlowHubRole.follower) return;
    _knownDeviceHeartbeatSubscription =
        _observeFleetHeartbeats().listen((FleetHeartbeatEvent event) {
      if (event.retain || _knownDeviceIds.contains(event.deviceId)) return;
      unawaited(
        _registerKnownDevice((id: event.deviceId, connectedNow: true)),
      );
    });
    Timer(_knownDevicesSettleTime, () => _knownDevicesSettled = true);
  }

  /// The devices this Hub connects to itself, with their status in [s].
  static Map<String, bool> _directDeviceStatus(FlowHubState s) =>
      <String, bool>{
        KnownDeviceIds.labelPrinter: s.isPrinterConnected,
        KnownDeviceIds.caye: s.isCayeConnected,
        KnownDeviceIds.nudof: s.isNudofOnline,
        KnownDeviceIds.wledNudof: s.isNudofWledOnline,
        KnownDeviceIds.wledCaye: s.isCayeWledOnline,
      };

  /// Adds the devices on in [now] that are not listed yet (see the
  /// extension doc); [before] tells which ones just turned on.
  void _registerConnectedDevices(FlowHubState? before, FlowHubState now) {
    if (!_knownDevicesLoaded) return;
    if (FlowHubIdentity.role == FlowHubRole.follower) return;
    final Map<String, bool> on = _directDeviceStatus(now);
    final Map<String, bool>? wasOn =
        before == null ? null : _directDeviceStatus(before);
    for (final MapEntry<String, bool> e in on.entries) {
      if (!e.value || _knownDeviceIds.contains(e.key)) continue;
      final bool turnedOn = wasOn != null && !(wasOn[e.key] ?? false);
      unawaited(_registerKnownDevice((
        id: e.key,
        connectedNow: turnedOn && _knownDevicesSettled,
      )));
    }
  }

  /// Follower: the leader's list from leader/update (null: an older leader
  /// without it, the list stays).
  void _mirrorKnownDevices(List<String>? ids) {
    if (ids == null) return;
    if (_knownDevicesLoaded && _sameIds(ids, _knownDeviceIds)) return;
    unawaited(_replaceKnownDevices(ids));
  }

  static bool _sameIds(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Leader: a follower's device removal; false when [sync] is not one.
  bool _handleKnownDeviceSyncRequest(
    String sync,
    Map<String, dynamic> params,
  ) {
    if (sync != 'remove_known_device') return false;
    final String id = params['id']?.toString() ?? '';
    if (id.isNotEmpty) removeKnownDevice(id);
    return true;
  }
}

/// Device Management: removing a device (the leader keeps the list).
extension FlowHubCubitKnownDeviceActions on FlowHubCubit {
  void removeKnownDevice(String id) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('remove_known_device', <String, dynamic>{'id': id});
      return;
    }
    unawaited(_removeKnownDevice(id));
  }
}
