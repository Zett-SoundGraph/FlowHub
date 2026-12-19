import 'package:flowhub/domain/repositories/hub_role_repository.dart';
import 'package:flowhub/domain/usecases/save_hub_role_usecase.dart';
import 'package:injectable/injectable.dart';

enum LeaderStatus {
  /// A leader's live heartbeat was seen within [SaveHubRoleUseCase.leaderTimeout].
  online,

  /// No leader heartbeat: a follower may be promoted.
  offline,

  /// The local broker is down, so the other Hubs can't be seen.
  unknown,
}

/// Whether a leader Hub is online in this store, for the Device Setting
/// screen (the same check [SaveHubRoleUseCase] applies on save). On the
/// leader itself, "online" is its own heartbeat.
@injectable
class GetLeaderStatusUseCase {
  const GetLeaderStatusUseCase(this._repository);

  final HubRoleRepository _repository;

  LeaderStatus call() {
    if (!_repository.isLocalBrokerConnected) return LeaderStatus.unknown;
    return _repository.isLeaderOnline(within: SaveHubRoleUseCase.leaderTimeout)
        ? LeaderStatus.online
        : LeaderStatus.offline;
  }
}
