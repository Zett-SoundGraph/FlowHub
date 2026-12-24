import 'dart:async';

import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/core/di/di.dart';
import 'package:flowhub/domain/entities/store_operation/store_operation_settings.dart';
import 'package:flowhub/presentation/cubit/store_operation/store_operation_cubit.dart';
import 'package:flowhub/presentation/cubit/store_operation/store_operation_state.dart';
import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/domain/usecases/get_leader_status_usecase.dart';
import 'package:flowhub/domain/usecases/save_hub_role_usecase.dart';
import 'package:flowhub/presentation/cubit/device_setting/device_setting_cubit.dart';
import 'package:flowhub/presentation/cubit/device_setting/device_setting_state.dart';
import 'package:flowhub/presentation/cubit/flowhub/flowhub_cubit.dart';
import 'package:flowhub/presentation/widgets/flowhub_sub_screen_scaffold.dart';
import 'package:flowhub/domain/entities/device/known_device.dart';
import 'package:flowhub/domain/entities/qr_routing/qr_routing_settings.dart';
import 'package:flowhub/presentation/cubit/known_devices/known_devices_cubit.dart';
import 'package:flowhub/presentation/screens/device_management_screen/device_management_screen.dart'
    show deviceDisplayName;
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
            // child: Column(
            // Scrolls: the QR Reader section can grow with the readers.
            child: SingleChildScrollView(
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
                SizedBox(height: 64 * scale),
                _DumpTimeSection(scale: scale),
                SizedBox(height: 64 * scale),
                _QrReaderSection(scale: scale),
                SizedBox(height: 64 * scale),
              ],
            ),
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
        // unawaited(flowHub.rebootPreservingOrders());
        // Follower -> Leader keeps the orders on the screen.
        unawaited(flowHub.rebootPreservingOrders(
          becomingLeader: state.selectedRole == FlowHubRole.leader,
        ));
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
        // Hangul (e.g. 한국어 in the language list): LineSeedJP has none.
        fontFamilyFallback: flowhubFontFallback,
        fontWeight: weight,
        fontSize: size * scale,
        height: 1.4,
        letterSpacing: -0.01 * size * scale,
        color: color,
      );
}

/// DUMP time: how long an order may wait in CALL before it is marked DUMP
/// (default 60 minutes). Saved on change. Only the Leader checks it.
class _DumpTimeSection extends StatelessWidget {
  const _DumpTimeSection({required this.scale});

  final double scale;

  static const int _step = 10;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StoreOperationCubit>(
      create: (_) => getIt<StoreOperationCubit>()..load(),
      child: BlocBuilder<StoreOperationCubit, StoreOperationState>(
        builder: (BuildContext context, StoreOperationState state) {
          final StoreOperationCubit cubit = context.read<StoreOperationCubit>();
          final int minutes = state.dumpAfterMinutes;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'DUMP Time',
                style: DeviceSettingScreen._style(
                  scale,
                  36,
                  FontWeight.w700,
                  DeviceSettingScreen._textColor,
                ),
              ),
              SizedBox(height: 8 * scale),
              Text(
                'An order still in CALL this long after it entered CALL is '
                'marked DUMP. Used by the Leader.',
                style: DeviceSettingScreen._style(
                  scale,
                  24,
                  FontWeight.w400,
                  DeviceSettingScreen._subTextColor,
                ),
              ),
              SizedBox(height: 24 * scale),
              Row(
                children: <Widget>[
                  IconButton(
                    iconSize: 56 * scale,
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: state.isLoaded &&
                            minutes > StoreOperationSettings.minDumpAfterMinutes
                        ? () => cubit.setDumpAfterMinutes(minutes - _step)
                        : null,
                  ),
                  SizedBox(
                    width: 200 * scale,
                    child: Text(
                      state.isLoaded ? '$minutes min' : '-',
                      textAlign: TextAlign.center,
                      style: DeviceSettingScreen._style(
                        scale,
                        36,
                        FontWeight.w700,
                        DeviceSettingScreen._textColor,
                      ),
                    ),
                  ),
                  IconButton(
                    iconSize: 56 * scale,
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: state.isLoaded &&
                            minutes < StoreOperationSettings.maxDumpAfterMinutes
                        ? () => cubit.setDumpAfterMinutes(minutes + _step)
                        : null,
                  ),
                ],
              ),
              if (state.errorMessage != null)
                Text(
                  'Not saved: ${state.errorMessage}',
                  style: DeviceSettingScreen._style(
                    scale,
                    24,
                    FontWeight.w400,
                    DeviceSettingScreen._warnColor,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// QR Reader: where each QR reader's scans go. Lists the readers in the
/// device list (Device Management); a store without a brew reader shows no
/// brew row. Saved on the Leader; a Follower's change goes to the Leader.
/// - Brew reader: None or a machine in the device list. None sends nothing
///   to a machine, and with no reader on a machine the BREW progress is
///   hidden.
/// - Call: no distinction (every cup to the pickup table) or takeout /
///   dine-in (dine-in cups are handed over by staff).
/// - Pickup reader: always the pickup table.
class _QrReaderSection extends StatelessWidget {
  const _QrReaderSection({required this.scale});

  final double scale;

  static const String _brewPrefix = 'flow-qr-reader-brew';
  static const String _callPrefix = 'flow-qr-reader-call';
  static const String _pickupPrefix = 'flow-qr-reader-pickup';

  static String _machineName(String id) => switch (id) {
        QrRoutingSettings.none => 'None',
        KnownDeviceIds.caye => 'Caye Machine',
        KnownDeviceIds.nudof => 'Nudof Machine',
        _ => id,
      };

  TextStyle _text(double size, FontWeight weight, Color color) =>
      DeviceSettingScreen._style(scale, size, weight, color);

  Widget _readerRow(String readerId, Widget value) => Padding(
        padding: EdgeInsets.symmetric(vertical: 8 * scale),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 520 * scale,
              child: Text(
                deviceDisplayName(readerId),
                style: _text(30, FontWeight.w400, DeviceSettingScreen._textColor),
              ),
            ),
            SizedBox(width: 360 * scale, child: value),
          ],
        ),
      );

  Widget _dropdown(String value, List<String> options, ValueChanged<String>? onChanged) =>
      DropdownButton<String>(
        value: options.contains(value) ? value : options.first,
        isExpanded: true,
        items: <DropdownMenuItem<String>>[
          for (final String id in options)
            DropdownMenuItem<String>(
              value: id,
              child: Text(
                _machineName(id),
                style: _text(28, FontWeight.w400, DeviceSettingScreen._textColor),
              ),
            ),
        ],
        onChanged: onChanged == null
            ? null
            : (String? picked) {
                if (picked != null) onChanged(picked);
              },
      );

  @override
  Widget build(BuildContext context) {
    final List<String> devices = context.select<KnownDevicesCubit, List<String>>(
      (KnownDevicesCubit c) => <String>[
        for (final KnownDevice d in c.state.devices) d.id,
      ],
    );
    final FlowHubCubit flowHub = context.read<FlowHubCubit>();
    final QrRoutingSettings routing = context.select<FlowHubCubit, QrRoutingSettings>(
      (FlowHubCubit c) => c.state.qrRouting,
    );
    // Rebuilt when the device list changes, so the machines follow it.
    final List<String> machines = <String>[
      QrRoutingSettings.none,
      ...flowHub.brewMachineOptions,
    ];
    final List<String> brew = devices.where((String id) => id.startsWith(_brewPrefix)).toList();
    final List<String> call = devices.where((String id) => id.startsWith(_callPrefix)).toList();
    final List<String> pickup = devices.where((String id) => id.startsWith(_pickupPrefix)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'QR Reader',
          style: _text(36, FontWeight.w700, DeviceSettingScreen._textColor),
        ),
        SizedBox(height: 8 * scale),
        Text(
          'Where each QR reader\'s scans go. Only the readers in Device '
          'Management are listed. Used by the Leader.',
          style: _text(24, FontWeight.w400, DeviceSettingScreen._subTextColor),
        ),
        SizedBox(height: 16 * scale),
        if (brew.isEmpty && call.isEmpty && pickup.isEmpty)
          Text(
            'No QR reader connected yet.',
            style: _text(26, FontWeight.w400, DeviceSettingScreen._subTextColor),
          ),
        for (final String id in brew)
          _readerRow(
            id,
            _dropdown(
              flowHub.brewTargetOf(id),
              machines,
              (String target) => flowHub.setBrewTarget(id, target),
            ),
          ),
        for (final String id in call)
          _readerRow(
            id,
            Text(
              routing.callByOrderType ? 'Takeout / dine-in (below)' : 'Pickup Table',
              style: _text(28, FontWeight.w400, DeviceSettingScreen._textColor),
            ),
          ),
        for (final String id in pickup)
          _readerRow(
            id,
            DropdownButton<String>(
              value: 'pickup-table',
              isExpanded: true,
              items: <DropdownMenuItem<String>>[
                DropdownMenuItem<String>(
                  value: 'pickup-table',
                  child: Text(
                    'Pickup Table',
                    style: _text(28, FontWeight.w400, DeviceSettingScreen._textColor),
                  ),
                ),
              ],
              // Fixed: the pickup reader is the pickup table's own.
              onChanged: null,
            ),
          ),
        SizedBox(height: 32 * scale),
        Text(
          'Call',
          style: _text(32, FontWeight.w700, DeviceSettingScreen._textColor),
        ),
        RadioListTile<bool>(
          value: false,
          groupValue: routing.callByOrderType,
          onChanged: (bool? v) => flowHub.setCallByOrderType(false),
          activeColor: DeviceSettingScreen._accent,
          contentPadding: EdgeInsets.zero,
          title: Text(
            'No distinction — every cup goes to the pickup table.',
            style: _text(28, FontWeight.w400, DeviceSettingScreen._textColor),
          ),
        ),
        RadioListTile<bool>(
          value: true,
          groupValue: routing.callByOrderType,
          onChanged: (bool? v) => flowHub.setCallByOrderType(true),
          activeColor: DeviceSettingScreen._accent,
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Takeout / dine-in — takeout (T) cups go to the pickup table; '
            'dine-in (D) cups are handed over by staff.',
            style: _text(28, FontWeight.w400, DeviceSettingScreen._textColor),
          ),
        ),
        SizedBox(height: 32 * scale),
        Text(
          'Pickup Table Default Language',
          style: _text(32, FontWeight.w700, DeviceSettingScreen._textColor),
        ),
        Text(
          'Used when an order has no language (POS orders). '
          'An order with its own language uses that.',
          style: _text(24, FontWeight.w400, DeviceSettingScreen._textColor),
        ),
        DropdownButton<String>(
          value: routing.pickupDefaultLanguage,
          isExpanded: true,
          // White menu: the dark app theme's menu hides the dark text.
          dropdownColor: Colors.white,
          items: <DropdownMenuItem<String>>[
            for (final String code in QrRoutingSettings.pickupLanguages)
              DropdownMenuItem<String>(
                value: code,
                child: Text(
                  switch (code) {
                    'ja' => '日本語 (ja)',
                    'ko' => '한국어 (ko)',
                    'zh' => '中文 (zh)',
                    _ => 'English (en)',
                  },
                  style: _text(28, FontWeight.w400, DeviceSettingScreen._textColor),
                ),
              ),
          ],
          onChanged: (String? v) {
            if (v != null) flowHub.setPickupDefaultLanguage(v);
          },
        ),
      ],
    );
  }
}
