import 'package:flowhub/core/constants/flowhub_identity.dart';

/// The Hub's leader / follower role: saved on this device, checked against
/// the other Hubs in the store, and reported to Flow Cloud.
abstract class HubRoleRepository {
  /// Saves [role]; it applies from the next app start.
  Future<void> saveRole(FlowHubRole role);

  /// Whether the store's local broker is connected (the other Hubs are only
  /// visible through it).
  bool get isLocalBrokerConnected;

  /// Whether a leader Hub sent a live heartbeat within [within].
  bool isLeaderOnline({required Duration within});

  /// Reports [role] to Flow Cloud on `flow/hub/{storeId}/{hubId}/role`
  /// (retained). Returns `false` when not connected to Flow Cloud.
  bool reportRole(FlowHubRole role);

  /// Reports [role] to FlowManager (`PUT /clone/hub-role`), which decides
  /// where the cloud sends orders: the latest LEADER wins. Kept and retried
  /// (also across restarts) until it is sent or refused for good.
  Future<void> reportRoleToServer(FlowHubRole role);
}
