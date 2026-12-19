import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/core/utils/cloud_format.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/sources/local/hub_role_data_source.dart';
import 'package:flowhub/data/sources/remote/cloud_mqtt_data_source.dart';
import 'package:flowhub/data/sources/remote/mqtt_data_source.dart';
import 'package:flowhub/domain/entities/cloud/cloud_identity.dart';
import 'package:flowhub/domain/repositories/hub_role_repository.dart';
import 'package:injectable/injectable.dart';

/// Created with the graph (not lazily), so a leader reports itself to Flow
/// Cloud on every cloud connect from app start, without anything else
/// having to ask for it first.
@Singleton(as: HubRoleRepository)
class HubRoleRepositoryImpl implements HubRoleRepository {
  HubRoleRepositoryImpl(this._roleSource, this._localMqtt, this._cloudMqtt) {
    // Only the leader connects to Flow Cloud, so only it reports here; a
    // leader that becomes a follower reports FOLLOWER once, on save.
    if (FlowHubIdentity.role == FlowHubRole.leader) {
      _cloudMqtt.connectionStream
          .where((bool connected) => connected)
          .listen((_) => reportRole(FlowHubRole.leader));
    }
  }

  static const String _tag = 'HubRole';
  static const int _schemaVersion = 1;

  final IHubRoleDataSource _roleSource;
  final IMqttDataSource _localMqtt;
  final ICloudMqttDataSource _cloudMqtt;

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
