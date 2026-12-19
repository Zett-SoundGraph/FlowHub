import 'dart:async';

import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/domain/usecases/get_leader_status_usecase.dart';
import 'package:flowhub/domain/usecases/save_hub_role_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'device_setting_state.dart';

/// Device Setting screen: picks and saves this Hub's leader / follower role.
/// The restart that applies a new role is left to the screen (through
/// FlowHubCubit.rebootPreservingOrders, which keeps the live orders).
@injectable
class DeviceSettingCubit extends Cubit<DeviceSettingState> {
  DeviceSettingCubit(this._saveHubRole, this._getLeaderStatus)
      : super(DeviceSettingState(
          currentRole: FlowHubIdentity.role,
          selectedRole: FlowHubIdentity.role,
          isRoleFromSetting: FlowHubIdentity.isRoleFromSetting,
          leaderStatus: _getLeaderStatus(),
        )) {
    _statusTimer = Timer.periodic(_statusInterval, (_) => _refreshStatus());
  }

  /// Under the 5 s heartbeat, so a leader going down shows within ~17 s.
  static const Duration _statusInterval = Duration(seconds: 2);

  final SaveHubRoleUseCase _saveHubRole;
  final GetLeaderStatusUseCase _getLeaderStatus;
  Timer? _statusTimer;

  void _refreshStatus() {
    final LeaderStatus status = _getLeaderStatus();
    if (status != state.leaderStatus) {
      emit(state.copyWith(leaderStatus: status));
    }
  }

  @override
  Future<void> close() {
    _statusTimer?.cancel();
    return super.close();
  }

  void select(FlowHubRole role) {
    if (state.isSaving) return;
    emit(state.copyWith(selectedRole: role, result: () => null));
  }

  /// Saves the picked role and returns the outcome (also kept in state).
  Future<SaveHubRoleResult> save() async {
    _refreshStatus();
    emit(state.copyWith(isSaving: true, result: () => null));
    final SaveHubRoleResult result = await _saveHubRole(
      role: state.selectedRole,
      current: state.currentRole,
    );
    if (!isClosed) {
      emit(state.copyWith(isSaving: false, result: () => result));
    }
    return result;
  }
}
