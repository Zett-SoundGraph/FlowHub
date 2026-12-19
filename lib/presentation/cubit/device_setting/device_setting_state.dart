import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/domain/usecases/get_leader_status_usecase.dart';
import 'package:flowhub/domain/usecases/save_hub_role_usecase.dart';

class DeviceSettingState {
  const DeviceSettingState({
    required this.currentRole,
    required this.selectedRole,
    required this.isRoleFromSetting,
    this.isSaving = false,
    this.result,
    this.leaderStatus = LeaderStatus.unknown,
  });

  /// The role this Hub runs as now.
  final FlowHubRole currentRole;

  /// The role picked on the screen (not saved yet).
  final FlowHubRole selectedRole;

  /// Whether [currentRole] came from a saved setting (else from the IP).
  final bool isRoleFromSetting;

  final bool isSaving;

  /// The last save's outcome; `null` before a save or after a new pick.
  final SaveHubRoleResult? result;

  /// Whether a leader is online in this store (refreshed while open).
  final LeaderStatus leaderStatus;

  /// Becoming the leader is blocked while a leader is online, or while that
  /// can't be checked. Never blocked for the leader itself.
  bool get canBecomeLeader =>
      currentRole == FlowHubRole.leader || leaderStatus == LeaderStatus.offline;

  /// Save is offered unless it would make a second leader.
  bool get canSave =>
      !isSaving && (selectedRole != FlowHubRole.leader || canBecomeLeader);

  DeviceSettingState copyWith({
    FlowHubRole? selectedRole,
    bool? isSaving,
    SaveHubRoleResult? Function()? result,
    LeaderStatus? leaderStatus,
  }) =>
      DeviceSettingState(
        currentRole: currentRole,
        selectedRole: selectedRole ?? this.selectedRole,
        isRoleFromSetting: isRoleFromSetting,
        isSaving: isSaving ?? this.isSaving,
        result: result != null ? result() : this.result,
        leaderStatus: leaderStatus ?? this.leaderStatus,
      );
}
