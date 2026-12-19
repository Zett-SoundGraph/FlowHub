import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/domain/repositories/hub_role_repository.dart';
import 'package:injectable/injectable.dart';

enum SaveHubRoleResult {
  /// Saved; the Hub already runs as this role.
  saved,

  /// Saved; the app must restart to run as the new role.
  restartRequired,

  /// Not saved: another leader Hub is online in this store.
  leaderExists,

  /// Not saved: the local broker is down, so other leaders can't be seen.
  brokerOffline,

  /// Not saved: writing the setting failed.
  failed,
}

/// Saves the Hub's role from the Device Setting screen.
/// 1. Becoming the leader: refused while the local broker is down, or while
///    another leader's live heartbeat was seen within [leaderTimeout].
/// 2. Saves the role.
/// 3. Reports it to FlowManager (`/clone/hub-role`) on every save: the cloud
///    sends orders to the latest LEADER.
/// 4. Leader → follower: also reports FOLLOWER on the Flow Cloud MQTT role
///    topic now, as a follower does not connect to Flow Cloud after the
///    restart.
@injectable
class SaveHubRoleUseCase {
  const SaveHubRoleUseCase(this._repository);

  /// Three missed 5 s heartbeats.
  static const Duration leaderTimeout = Duration(seconds: 15);

  final HubRoleRepository _repository;

  Future<SaveHubRoleResult> call({
    required FlowHubRole role,
    required FlowHubRole current,
  }) async {
    if (role == FlowHubRole.leader && current != FlowHubRole.leader) {
      if (!_repository.isLocalBrokerConnected) {
        return SaveHubRoleResult.brokerOffline;
      }
      if (_repository.isLeaderOnline(within: leaderTimeout)) {
        return SaveHubRoleResult.leaderExists;
      }
    }
    try {
      await _repository.saveRole(role);
    } catch (_) {
      return SaveHubRoleResult.failed;
    }
    try {
      await _repository.reportRoleToServer(role);
    } catch (_) {
      // The role is saved; only keeping the report for a retry failed. The
      // next save reports again.
    }
    if (current == FlowHubRole.leader && role == FlowHubRole.follower) {
      _repository.reportRole(FlowHubRole.follower);
    }
    return role == current
        ? SaveHubRoleResult.saved
        : SaveHubRoleResult.restartRequired;
  }
}
