import 'package:flowhub/domain/entities/flow_installation/device_build.dart';
import 'package:flowhub/domain/entities/flow_installation/store_device.dart';
import 'package:flowhub/presentation/cubit/update_manager/update_device_view.dart';
import 'package:flutter/material.dart';

import 'um_parts.dart';

/// What a card can ask the screen to do.
class UmCardActions {
  const UmCardActions({
    required this.onToggle,
    required this.onUpdate,
    required this.onRollBack,
    required this.onSelect,
    required this.onUseLatest,
  });

  final VoidCallback onToggle;
  final VoidCallback onUpdate;
  final VoidCallback onRollBack;
  final ValueChanged<int> onSelect;
  final VoidCallback onUseLatest;
}

/// One device of the Update Manager: a header line (icon, name, online
/// state, status, button, chevron) and, when open, a detail panel that
/// depends on [DeviceView.kind].
class UmDeviceCard extends StatelessWidget {
  const UmDeviceCard({
    super.key,
    required this.scale,
    required this.view,
    required this.expanded,
    required this.focused,
    required this.builds,
    required this.updateTarget,
    required this.rollbackTarget,
    required this.requesting,
    required this.actions,
  });

  final double scale;
  final DeviceView view;
  final bool expanded;

  /// Opened through a banner's "View": highlighted border.
  final bool focused;

  /// The device's builds; null until loaded.
  final List<DeviceBuild>? builds;

  /// The build picked to update to / roll back to.
  final int? updateTarget;
  final int? rollbackTarget;
  final bool requesting;
  final UmCardActions actions;

  StoreDevice get _device => view.device;

  DeviceBuild? _build(int? versionId) {
    for (final DeviceBuild b in builds ?? const <DeviceBuild>[]) {
      if (b.versionId == versionId) {
        return b;
      }
    }
    return null;
  }

  /// The picked update target is older than the device's latest.
  bool get _olderPicked =>
      updateTarget != null &&
      _device.latestVersionId != null &&
      updateTarget != _device.latestVersionId;

  String get _targetVersion =>
      _build(updateTarget)?.versionNo ?? _device.latestVersion;

  @override
  Widget build(BuildContext context) {
    final bool failed = view.kind == DeviceCardKind.failed;
    return Container(
      margin: EdgeInsets.only(bottom: 16 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(
          color: focused
              ? UmColors.focusBorder
              : failed
              ? UmColors.failedBorder
              : UmColors.border,
          width: (focused ? 3 : 2) * scale,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(16 * scale),
            onTap: actions.onToggle,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 32 * scale,
                vertical: 26 * scale,
              ),
              child: _header(),
            ),
          ),
          if (expanded)
            Padding(
              padding: EdgeInsets.fromLTRB(
                32 * scale,
                0,
                32 * scale,
                32 * scale,
              ),
              child: _panel(),
            ),
        ],
      ),
    );
  }

  Widget _header() {
    final Widget? button = expanded ? null : _headerButton();
    return Row(
      children: <Widget>[
        Container(
          width: 64 * scale,
          height: 64 * scale,
          decoration: BoxDecoration(
            color: UmColors.iconTile,
            borderRadius: BorderRadius.circular(12 * scale),
          ),
          child: Icon(
            _icon(),
            size: 36 * scale,
            color: const Color(0xFF374151),
          ),
        ),
        SizedBox(width: 22 * scale),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _nameLine(),
              SizedBox(height: 4 * scale),
              if (expanded) _identityLine() else _statusLine(),
            ],
          ),
        ),
        if (button != null) ...<Widget>[button, SizedBox(width: 24 * scale)],
        Icon(
          expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
          size: 36 * scale,
          color: UmColors.subText,
        ),
      ],
    );
  }

  Widget _nameLine() {
    final (String, Color) online = switch (view.kind) {
      DeviceCardKind.unknown => ('Unknown', UmColors.subText),
      _ when _device.isOnline => ('Online', UmColors.online),
      _ => ('Offline', UmColors.offline),
    };
    return Row(
      children: <Widget>[
        Flexible(
          child: Text(
            _device.deviceName.isEmpty ? _device.deviceId : _device.deviceName,
            overflow: TextOverflow.ellipsis,
            style: umText(scale, 26, weight: FontWeight.w600),
          ),
        ),
        Text('  ·  ', style: umText(scale, 20, color: UmColors.subText)),
        Text(online.$1, style: umText(scale, 21, color: online.$2)),
      ],
    );
  }

  /// `FLOW_HUB · Installed 0.40…` (or `Version … (latest)` when up to date).
  Widget _identityLine() {
    final String version = view.kind == DeviceCardKind.upToDate
        ? 'Version ${_device.currentVersion} (latest)'
        : 'Installed ${_device.currentVersion}';
    return Text(
      '${_device.appType} · $version',
      style: umText(scale, 21, color: UmColors.subText),
    );
  }

  Widget _statusLine() {
    switch (view.kind) {
      case DeviceCardKind.failed:
        return _iconText(
          Icons.error_outline,
          UmColors.red,
          'Update failed (${view.attempt ?? '-'} of ${view.maxAttempts ?? '-'} '
          'tries)${view.reason == null ? '' : ' · ${view.reason}'}',
          UmColors.red,
          bold: true,
        );
      case DeviceCardKind.available:
      case DeviceCardKind.unknown when _device.updateAvailable:
        if (_olderPicked) {
          return _iconText(
            Icons.info_outline,
            UmColors.accent,
            'Selected $_targetVersion · older than latest',
            UmColors.accent,
            bold: true,
          );
        }
        return Row(
          children: <Widget>[
            Text(
              'Update available  $_targetVersion',
              style: umText(
                scale,
                22,
                weight: FontWeight.w600,
                color: UmColors.accent,
              ),
            ),
            SizedBox(width: 12 * scale),
            UmBadge.latest(scale: scale),
          ],
        );
      case DeviceCardKind.inProgress:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              _phaseTitle(),
              style: umText(
                scale,
                22,
                weight: FontWeight.w600,
                color: UmColors.accent,
              ),
            ),
            SizedBox(height: 8 * scale),
            UmProgressBar(scale: scale, value: _barValue()),
          ],
        );
      case DeviceCardKind.offline:
        return _iconText(
          Icons.wifi_off,
          UmColors.subText,
          _device.updateAvailable
              ? 'Offline  ${_device.latestVersion}  will update when it '
                    'reconnects'
              : 'Offline',
          UmColors.text,
          bold: true,
        );
      case DeviceCardKind.upToDate:
      case DeviceCardKind.unknown:
        return _iconText(
          Icons.check_circle_outline,
          UmColors.green,
          'Up to date  ${_device.currentVersion}',
          UmColors.subText,
        );
    }
  }

  Widget? _headerButton() => switch (view.kind) {
    DeviceCardKind.failed => UmPrimaryButton(
      scale: scale,
      label: 'Retry',
      busy: requesting,
      onPressed: actions.onUpdate,
    ),
    DeviceCardKind.available => UmPrimaryButton(
      scale: scale,
      label: 'Update',
      busy: requesting,
      onPressed: actions.onUpdate,
    ),
    DeviceCardKind.offline when _device.updateAvailable => UmPrimaryButton(
      scale: scale,
      label: 'Update',
      onPressed: null,
    ),
    DeviceCardKind.unknown when _device.updateAvailable => UmPrimaryButton(
      scale: scale,
      label: 'Update',
      onPressed: null,
    ),
    _ => null,
  };

  Widget _panel() => switch (view.kind) {
    DeviceCardKind.failed => _failedPanel(),
    DeviceCardKind.available => _availablePanel(),
    DeviceCardKind.inProgress => _progressPanel(),
    DeviceCardKind.offline => _offlinePanel(),
    DeviceCardKind.upToDate => _upToDatePanel(),
    DeviceCardKind.unknown => _box(
      UmColors.panel,
      <Widget>[
        Text(
          'This tablet is offline. Showing the last known status of this '
          'device.',
          style: umText(scale, 21, color: UmColors.subText),
        ),
      ],
    ),
  };

  Widget _failedPanel() => _box(UmColors.failedPanel, <Widget>[
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(Icons.error_outline, size: 30 * scale, color: UmColors.red),
        SizedBox(width: 16 * scale),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Update to ${view.targetVersion ?? _targetVersion} failed',
                style: umText(
                  scale,
                  26,
                  weight: FontWeight.w600,
                  color: UmColors.darkRed,
                ),
              ),
              Text(
                'Tried ${view.attempt ?? '-'} of ${view.maxAttempts ?? '-'} '
                'times${view.reason == null ? '' : ' · Error code ${view.reason}'}',
                style: umText(scale, 21),
              ),
              Text(
                'Check that the device has free storage and a stable '
                'connection, then retry. You can also pick another version.',
                style: umText(scale, 21, color: UmColors.subText),
              ),
            ],
          ),
        ),
      ],
    ),
    SizedBox(height: 24 * scale),
    _targetPicker('Retry update', UmColors.failedBorder),
    ..._whatsNew(UmColors.failedBorder),
  ]);

  Widget _availablePanel() => _box(UmColors.panel, <Widget>[
    _targetPicker('Update', UmColors.divider),
    ..._whatsNew(UmColors.divider),
  ]);

  /// "Update to" + version box + button, and the older-version note.
  Widget _targetPicker(String buttonLabel, Color dividerColor) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        'Update to',
        style: umText(
          scale,
          21,
          weight: FontWeight.w600,
          color: UmColors.subText,
        ),
      ),
      SizedBox(height: 8 * scale),
      Row(
        children: <Widget>[
          UmVersionDropdown(
            scale: scale,
            builds: builds ?? const <DeviceBuild>[],
            selectedVersionId: updateTarget,
            fallbackLabel: _device.latestVersion,
            onSelected: actions.onSelect,
          ),
          const Spacer(),
          UmPrimaryButton(
            scale: scale,
            label: buttonLabel,
            busy: requesting,
            onPressed: actions.onUpdate,
          ),
        ],
      ),
      if (_olderPicked) ...<Widget>[
        SizedBox(height: 20 * scale),
        Row(
          children: <Widget>[
            Icon(Icons.info_outline, size: 28 * scale, color: UmColors.accent),
            SizedBox(width: 14 * scale),
            Text(
              'You picked an older version. The newest is '
              '${_device.latestVersion}.',
              style: umText(scale, 21),
            ),
            SizedBox(width: 16 * scale),
            UmLinkButton(
              scale: scale,
              label: 'Use latest',
              onPressed: actions.onUseLatest,
            ),
          ],
        ),
      ],
    ],
  );

  /// "What's new in X  [NEW]  Released …" and the release note.
  List<Widget> _whatsNew(Color dividerColor) {
    final DeviceBuild? build = _build(updateTarget);
    final String version = build?.versionNo ?? _device.latestVersion;
    final String note = build?.releaseNote ?? _device.releaseNote;
    final DateTime? released = build?.uploadedAt ?? _device.releaseDate;
    final bool isNew =
        released != null &&
        DateTime.now().difference(released) < const Duration(days: 3);
    return <Widget>[
      SizedBox(height: 24 * scale),
      Divider(height: 1 * scale, thickness: 2 * scale, color: dividerColor),
      SizedBox(height: 24 * scale),
      Row(
        children: <Widget>[
          Text(
            "What's new in $version",
            style: umText(
              scale,
              22,
              weight: FontWeight.w600,
              color: UmColors.navy,
            ),
          ),
          if (isNew) ...<Widget>[
            SizedBox(width: 12 * scale),
            UmBadge.newRelease(scale: scale),
          ],
          SizedBox(width: 12 * scale),
          Text(
            'Released ${umDate(released)}',
            style: umText(scale, 21, color: UmColors.subText),
          ),
        ],
      ),
      SizedBox(height: 6 * scale),
      Text(note.isEmpty ? '-' : note, style: umText(scale, 21)),
    ];
  }

  Widget _progressPanel() {
    final List<Widget> children = <Widget>[
      Row(
        children: <Widget>[
          Expanded(
            child: Text(
              _phaseTitle(),
              style: umText(
                scale,
                26,
                weight: FontWeight.w600,
                color: UmColors.navy,
              ),
            ),
          ),
          if (view.attempt != null)
            Text(
              'Attempt ${view.attempt} of ${view.maxAttempts ?? '-'}',
              style: umText(scale, 21, color: UmColors.subText),
            ),
        ],
      ),
      SizedBox(height: 18 * scale),
      UmStepBar(scale: scale, current: (view.phase ?? UpdatePhase.requested).index),
      SizedBox(height: 18 * scale),
      Text(_phaseNote(), style: umText(scale, 21)),
    ];
    if ((view.attempt ?? 1) > 1 && view.reason != null) {
      children.addAll(<Widget>[
        SizedBox(height: 12 * scale),
        Text(
          'Attempt ${view.attempt! - 1} failed (${view.reason}). Retrying '
          'automatically.',
          style: umText(scale, 21, color: UmColors.darkRed),
        ),
      ]);
    }
    children.addAll(<Widget>[
      SizedBox(height: 18 * scale),
      Divider(height: 1 * scale, thickness: 2 * scale, color: UmColors.lightBlue.withValues(alpha: 0.4)),
      SizedBox(height: 18 * scale),
      Text(
        "What's new: ${_device.releaseNote.isEmpty ? '-' : _device.releaseNote}",
        style: umText(scale, 21),
      ),
    ]);
    return _box(UmColors.progressPanel, children);
  }

  Widget _offlinePanel() {
    final String text = view.phase != null
        ? 'Lost connection while installing '
              '${view.targetVersion ?? _device.latestVersion}'
              '${view.percent == null ? '' : ' (${view.percent}%)'}. The '
              'update resumes automatically when the device reconnects to the '
              'store network.'
        : _device.updateAvailable
        ? 'This device is offline. Update ${_device.latestVersion} will be '
              'available when it reconnects to the store network.'
        : 'This device is offline.';
    return _box(UmColors.panel, <Widget>[
      Row(
        children: <Widget>[
          Icon(Icons.wifi_off, size: 30 * scale, color: UmColors.subText),
          SizedBox(width: 16 * scale),
          Expanded(child: Text(text, style: umText(scale, 21))),
        ],
      ),
    ]);
  }

  Widget _upToDatePanel() {
    final DateTime? installed = _device.installedAt;
    final bool justNow =
        installed != null &&
        DateTime.now().difference(installed) < const Duration(minutes: 5);
    final String updated = installed == null
        ? ''
        : justNow
        ? ' · Updated just now (${umTime(installed)})'
        : ' · Updated ${umDate(installed)} ${umTime(installed)}';
    final List<DeviceBuild> older = <DeviceBuild>[
      for (final DeviceBuild b in builds ?? const <DeviceBuild>[])
        if (b.olderThanCurrent || b.current) b,
    ];
    final bool canRollBack = older.any((DeviceBuild b) => b.olderThanCurrent);
    return _box(UmColors.panel, <Widget>[
      Row(
        children: <Widget>[
          Icon(Icons.check_circle_outline, size: 28 * scale, color: UmColors.green),
          SizedBox(width: 12 * scale),
          Text(
            'Installed ${_device.currentVersion}',
            style: umText(scale, 22, weight: FontWeight.w600),
          ),
          Text(updated, style: umText(scale, 21, color: UmColors.subText)),
        ],
      ),
      SizedBox(height: 18 * scale),
      Text(
        "What's new in this version",
        style: umText(scale, 22, weight: FontWeight.w600, color: UmColors.navy),
      ),
      SizedBox(height: 6 * scale),
      Text(
        _currentNote().isEmpty ? '-' : _currentNote(),
        style: umText(scale, 21),
      ),
      SizedBox(height: 24 * scale),
      Divider(height: 1 * scale, thickness: 2 * scale, color: UmColors.divider),
      SizedBox(height: 24 * scale),
      Text(
        'Go back to a previous version',
        style: umText(scale, 22, weight: FontWeight.w600),
      ),
      Text(
        'Use this only if the new version causes problems. The device '
        'restarts while it installs the older version.',
        style: umText(scale, 21, color: UmColors.subText),
      ),
      SizedBox(height: 18 * scale),
      Text(
        'Previous version',
        style: umText(scale, 21, weight: FontWeight.w600, color: UmColors.subText),
      ),
      SizedBox(height: 8 * scale),
      Row(
        children: <Widget>[
          UmVersionDropdown(
            scale: scale,
            builds: older,
            selectedVersionId: rollbackTarget,
            fallbackLabel: builds == null ? 'Loading…' : 'No older version',
            showLatestBadge: false,
            enabled: canRollBack,
            onSelected: actions.onSelect,
          ),
          const Spacer(),
          UmOutlinedButton(
            scale: scale,
            label: 'Roll back',
            onPressed: canRollBack && rollbackTarget != null && !requesting
                ? actions.onRollBack
                : null,
          ),
        ],
      ),
    ]);
  }

  /// Release note of the installed build (from the builds, else the latest's
  /// when the device is on it).
  String _currentNote() {
    for (final DeviceBuild b in builds ?? const <DeviceBuild>[]) {
      if (b.current) {
        return b.releaseNote;
      }
    }
    return _device.currentVersion == _device.latestVersion
        ? _device.releaseNote
        : '';
  }

  String _phaseTitle() {
    final String version = view.targetVersion ?? _device.latestVersion;
    final String percent = view.percent == null ? '' : ' · ${view.percent}%';
    return switch (view.phase) {
      UpdatePhase.downloading => 'Downloading  $version$percent',
      UpdatePhase.installing => 'Installing  $version$percent',
      UpdatePhase.confirming => 'Installed. Waiting for the device to confirm',
      _ => 'Waiting for the device to start',
    };
  }

  String _phaseNote() => switch (view.phase) {
    UpdatePhase.downloading ||
    UpdatePhase.installing => 'Keep the device powered on. It restarts '
        'automatically when done.',
    UpdatePhase.confirming => 'After restarting, the device reports the new '
        'version. This usually takes under a minute.',
    _ when view.waitReason == 'SERVING_ORDER' => 'The device is serving an '
        'order. The update starts as soon as it is idle.',
    _ => "Request sent. The device starts as soon as it's idle. You can leave "
        'this screen.',
  };

  double _barValue() => switch (view.phase) {
    UpdatePhase.downloading => (view.percent ?? 0) / 100,
    UpdatePhase.installing => (view.percent ?? 60) / 100,
    UpdatePhase.confirming => 1,
    _ => 0.05,
  };

  Widget _iconText(
    IconData icon,
    Color iconColor,
    String text,
    Color textColor, {
    bool bold = false,
  }) => Row(
    children: <Widget>[
      Icon(icon, size: 28 * scale, color: iconColor),
      SizedBox(width: 10 * scale),
      Flexible(
        child: Text(
          text,
          overflow: TextOverflow.ellipsis,
          style: umText(
            scale,
            22,
            weight: bold ? FontWeight.w600 : FontWeight.w400,
            color: textColor,
          ),
        ),
      ),
    ],
  );

  Widget _box(Color color, List<Widget> children) => Container(
    padding: EdgeInsets.all(24 * scale),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16 * scale),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  IconData _icon() {
    final String name = _device.deviceName.toLowerCase();
    return switch (_device.appType) {
      'FLOW_HUB' when name.contains('follower') => Icons.present_to_all_outlined,
      'FLOW_HUB' => Icons.tablet_android_outlined,
      'FLOW_PICKUP_TABLE' => Icons.table_restaurant_outlined,
      'FLOW_KIOSK' => Icons.stay_current_portrait_outlined,
      'FLOW_PICKUP_BOARD' => Icons.connected_tv_outlined,
      'FLOW_TOF_CAMERA' => Icons.videocam_outlined,
      'FLOW_MQTT' => Icons.router_outlined,
      _ => Icons.desktop_windows_outlined,
    };
  }
}
