import 'dart:async';

import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/core/utils/cloud_format.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/sources/local/hub_role_data_source.dart';
import 'package:flowhub/data/sources/remote/cloud_mqtt_data_source.dart';
import 'package:flowhub/data/sources/remote/flow_manager_api_data_source.dart';
import 'package:flowhub/data/sources/remote/mqtt_data_source.dart';
import 'package:flowhub/domain/entities/cloud/cloud_identity.dart';
import 'package:flowhub/domain/entities/device/device.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/device_repository.dart';
import 'package:flowhub/domain/repositories/hub_role_repository.dart';
import 'package:injectable/injectable.dart';

/// Created with the graph (not lazily), so a leader reports itself to Flow
/// Cloud on every cloud connect from app start, without anything else
/// having to ask for it first.
@Singleton(as: HubRoleRepository)
class HubRoleRepositoryImpl implements HubRoleRepository {
  HubRoleRepositoryImpl(
    this._roleSource,
    this._localMqtt,
    this._cloudMqtt,
    this._api,
    this._devices,
  ) {
    // Only the leader connects to Flow Cloud, so only it reports here; a
    // leader that becomes a follower reports FOLLOWER once, on save.
    if (FlowHubIdentity.role == FlowHubRole.leader) {
      _cloudMqtt.connectionStream
          .where((bool connected) => connected)
          .listen((_) => reportRole(FlowHubRole.leader));
    }
    // A report left from before the restart (a save just before it, or the
    // step-down at start, see setupLocator), and again once FlowUpdater has
    // the device record (the CloneID).
    unawaited(_sendPendingReport());
    _devices.deviceInfoChanges.listen((_) => unawaited(_sendPendingReport()));
  }

  static const String _tag = 'HubRole';
  static const int _schemaVersion = 1;

  /// Retry interval for a report that hit a network error or a 5xx.
  static const Duration _retryInterval = Duration(seconds: 30);

  final IHubRoleDataSource _roleSource;
  final IMqttDataSource _localMqtt;
  final ICloudMqttDataSource _cloudMqtt;
  final IFlowManagerApiDataSource _api;
  final DeviceRepository _devices;
  Timer? _retryTimer;
  bool _sending = false;

  String _roleTopic(CloudIdentity identity) =>
      '${identity.hubTopicPrefix}/role';

  @override
  Future<void> saveRole(FlowHubRole role) => _roleSource.saveRole(role);

  @override
  bool get isLocalBrokerConnected => _localMqtt.isConnected;

  @override
  bool isLeaderOnline({required Duration within}) {
    final DateTime? lastSeen =
        _localMqtt.fleetLiveLastSeen[FlowHubIdentity.leaderDeviceId];
    return lastSeen != null && DateTime.now().difference(lastSeen) <= within;
  }

  @override
  Future<void> reportRoleToServer(FlowHubRole role) async {
    await _roleSource.savePendingReport(role);
    unawaited(_sendPendingReport());
  }

  /// Sends the pending report, if any.
  /// 1. Not registered to a store yet (or the record can't be read): waits
  ///    for the next retry or `device.changed`.
  /// 2. Network error, 429 or 5xx: retries in [_retryInterval].
  /// 3. Anything else (sent, 400, 409, noData, API not configured): done.
  /// A role saved while sending is sent next, as it replaced the pending one.
  Future<void> _sendPendingReport() async {
    if (_sending) return;
    _sending = true;
    _retryTimer?.cancel();
    try {
      final FlowHubRole? role = await _roleSource.readPendingReport();
      if (role == null) return;
      final String hubRole = role.name.toUpperCase();
      final String? cloneId = await _registeredCloneId();
      if (cloneId == null) {
        Log.w(_tag, 'hub-role $hubRole waits for the device registration');
        _scheduleRetry();
        return;
      }
      try {
        final String? now = await _api.putHubRole(
          cloneId: cloneId,
          hubRole: hubRole,
        );
        Log.i(
          _tag,
          now == null
              ? 'hub-role $hubRole: $cloneId unknown to FlowManager (noData) — not retried'
              : 'hub-role $hubRole sent for $cloneId (now $now)',
        );
      } catch (e) {
        final int status = e is ServerException ? e.statusCode : 0;
        final bool retry = status == -1 || status == 429 || status >= 500;
        Log.w(
          _tag,
          'hub-role $hubRole failed (HTTP $status): $e'
          '${retry ? ' — retrying in ${_retryInterval.inSeconds}s' : ' — not retried'}',
        );
        if (retry) {
          _scheduleRetry();
          return;
        }
      }
      if (await _roleSource.readPendingReport() == role) {
        await _roleSource.clearPendingReport();
      }
    } finally {
      _sending = false;
    }
    // A newer role saved while this one was in flight.
    if (_retryTimer?.isActive != true &&
        await _roleSource.readPendingReport() != null) {
      unawaited(_sendPendingReport());
    }
  }

  /// The CloneID, once the device is registered to a store; `null` before
  /// that, or when the record can't be read. FlowUpdater generates a device
  /// ID even for an unregistered device, so a non-empty ID alone is not
  /// enough: the same check as the Flow Cloud session
  /// ([CloudIdentity.fromDevice]).
  Future<String?> _registeredCloneId() async {
    try {
      final Device device = await _devices.getDeviceInfo();
      return CloudIdentity.fromDevice(device)?.hubId;
    } catch (e) {
      Log.w(_tag, 'Device info not available: $e');
      return null;
    }
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = Timer(_retryInterval, () => unawaited(_sendPendingReport()));
  }

  @override
  bool reportRole(FlowHubRole role) {
    final CloudIdentity? identity = _cloudMqtt.identity;
    if (identity == null) {
      Log.w(_tag, 'Role ${role.name} not reported: no cloud session');
      return false;
    }
    final bool sent = _cloudMqtt.publish(
      _roleTopic(identity),
      <String, dynamic>{
        'schemaVersion': _schemaVersion,
        'eventId': CloudFormat.uuidV4(),
        'storeId': identity.storeId,
        'hubId': identity.hubId,
        'role': role.name.toUpperCase(),
        'occurredAt': CloudFormat.timestamp(DateTime.now()),
      },
      retain: true,
    );
    Log.i(_tag, 'Role ${role.name} reported as $identity${sent ? '' : ' (not connected)'}');
    return sent;
  }
}
