import 'dart:async';

import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/domain/usecases/get_leader_status_usecase.dart';
import 'package:flowhub/domain/usecases/save_hub_role_usecase.dart';
import 'package:flowhub/presentation/cubit/device_setting/device_setting_cubit.dart';
import 'package:flowhub/presentation/cubit/device_setting/device_setting_state.dart';
import 'package:flowhub/presentation/cubit/flowhub/flowhub_cubit.dart';
import 'package:flowhub/presentation/widgets/flowhub_sub_screen_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Leader / follower picker. A changed role restarts the app (through
/// [FlowHubCubit.rebootPreservingOrders]), since the role decides what the
/// Hub connects and subscribes to at start.
///
/// Needs [DeviceSettingCubit] and [FlowHubCubit] above it.
class DeviceSettingScreen extends StatelessWidget {
  const DeviceSettingScreen({super.key});

  static const Color _textColor = Color(0xFF1A1C1E);
  static const Color _subTextColor = Color(0xFF5C646C);
  static const Color _accent = Color(0xFFA37B42);
  static const Color _warnColor = Color(0xFFE93C3C);

  /// On the leader itself the heartbeat seen is its own, so nothing to say.
  static String _leaderStatusText(DeviceSettingState state) {
    if (state.currentRole == FlowHubRole.leader) {
      return 'This FlowHub is the Leader.';
    }
    return switch (state.leaderStatus) {
      LeaderStatus.online =>
        'A Leader is online — this FlowHub cannot become the Leader.',
      LeaderStatus.offline =>
        'No Leader is online — this FlowHub can become the Leader.',
      LeaderStatus.unknown =>
        'Local MQTT broker not connected — the Leader cannot be checked.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final double scale = FlowHubScale.of(context);
    return FlowHubSubScreenScaffold(
      scale: scale,
      title: 'Device Setting',
      headerIconAsset: 'assets/images/flowhub.png',
      headerIconWidth: 37,
      headerIconHeight: 30,
      headerIconLeft: 56,
      headerTitleGap: 48,
      body: BlocBuilder<DeviceSettingCubit, DeviceSettingState>(
        builder: (BuildContext context, DeviceSettingState state) {
          final DeviceSettingCubit cubit = context.read<DeviceSettingCubit>();
          return Padding(
            padding: EdgeInsets.fromLTRB(48 * scale, 40 * scale, 48 * scale, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'FlowHub Role',
                  style: _style(scale, 36, FontWeight.w700, _textColor),
                ),
                SizedBox(height: 8 * scale),
                Text(
                  'Current: ${_label(state.currentRole)} '
                  '(${state.isRoleFromSetting ? 'set on this device' : 'from IP address'})',
                  style: _style(scale, 26, FontWeight.w400, _subTextColor),
                ),
                SizedBox(height: 8 * scale),
                Text(
                  _leaderStatusText(state),
                  style: _style(
                    scale,
                    26,
                    FontWeight.w700,
                    state.canBecomeLeader ? _subTextColor : _warnColor,
                  ),
                ),
                SizedBox(height: 24 * scale),
                for (final FlowHubRole role in FlowHubRole.values)
                  RadioListTile<FlowHubRole>(
                    value: role,
                    groupValue: state.selectedRole,
                    // Leader can't even be picked while it would be a second.
                    onChanged: state.isSaving ||
                            (role == FlowHubRole.leader &&
                                !state.canBecomeLeader)
                        ? null
                        : (FlowHubRole? picked) {
                            if (picked != null) cubit.select(picked);
                          },
                    activeColor: _accent,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _label(role),
                      style: _style(scale, 32, FontWeight.w400, _textColor),
                    ),
                  ),
                SizedBox(height: 16 * scale),
                Text(
                  'Only one Leader is allowed per store. To move the Leader '
                  'to another FlowHub, set the current Leader to Follower '
                  'first. A changed role restarts FlowHub.',
                  style: _style(scale, 24, FontWeight.w400, _subTextColor),
                ),
                SizedBox(height: 40 * scale),
                SizedBox(
                  width: 320 * scale,
                  height: 88 * scale,
                  child: ElevatedButton(
                    onPressed:
                        state.canSave ? () => _onSave(context, scale) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16 * scale),
                      ),
                    ),
                    child: state.isSaving
                        ? SizedBox(
                            width: 32 * scale,
                            height: 32 * scale,
                            child: CircularProgressIndicator(
                              strokeWidth: 3 * scale,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Save',
                            style: _style(
                              scale,
                              32,
                              FontWeight.w700,
                              Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 1. A changed role asks first, as saving it restarts FlowHub.
  /// 2. Saves, then restarts or shows why it was not saved.
  Future<void> _onSave(BuildContext context, double scale) async {
    final DeviceSettingCubit cubit = context.read<DeviceSettingCubit>();
    final FlowHubCubit flowHub = context.read<FlowHubCubit>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final DeviceSettingState state = cubit.state;
    if (state.selectedRole != state.currentRole) {
      final bool confirmed = await _confirmRestart(context, state.selectedRole);
      if (!confirmed) return;
    }
    final SaveHubRoleResult result = await cubit.save();
    switch (result) {
      case SaveHubRoleResult.saved:
        messenger.showSnackBar(
          const SnackBar(content: Text('Saved')),
        );
      case SaveHubRoleResult.restartRequired:
        messenger.showSnackBar(
          const SnackBar(content: Text('Saved. Restarting FlowHub...')),
        );
        // Gives the FOLLOWER report to Flow Cloud a moment to go out.
        await Future<void>.delayed(const Duration(seconds: 1));
        unawaited(flowHub.rebootPreservingOrders());
      case SaveHubRoleResult.leaderExists:
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Not saved: another FlowHub is already the Leader. '
              'Set it to Follower first.',
            ),
          ),
        );
      case SaveHubRoleResult.brokerOffline:
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Not saved: the local MQTT broker is not connected, so other '
              'Leaders cannot be checked.',
            ),
          ),
        );
      case SaveHubRoleResult.failed:
        messenger.showSnackBar(
          const SnackBar(content: Text('Not saved: the setting could not be written.')),
        );
    }
  }

  Future<bool> _confirmRestart(BuildContext context, FlowHubRole role) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text('Change to ${_label(role)}?'),
        content: const Text(
          'FlowHub will restart to apply the new role. '
          'Do this when no orders are in progress.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  static String _label(FlowHubRole role) => switch (role) {
        FlowHubRole.leader => 'Leader',
        FlowHubRole.follower => 'Follower',
      };

  static TextStyle _style(
    double scale,
    double size,
    FontWeight weight,
    Color color,
  ) =>
      TextStyle(
        fontFamily: flowhubFontFamily,
        fontWeight: weight,
        fontSize: size * scale,
        height: 1.4,
        letterSpacing: -0.01 * size * scale,
        color: color,
      );
}
