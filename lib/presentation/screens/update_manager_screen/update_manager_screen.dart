import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/presentation/cubit/update_manager/update_device_view.dart';
import 'package:flowhub/presentation/cubit/update_manager/update_manager_cubit.dart';
import 'package:flowhub/presentation/cubit/update_manager/update_manager_state.dart';
import 'package:flowhub/presentation/widgets/flowhub_sub_screen_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/um_device_card.dart';
import 'widgets/um_parts.dart';

/// Flow Installation (Figma "Update Manager"): the store's devices grouped
/// by state, with a summary header, one banner, version pickers, update /
/// retry / rollback buttons and live progress.
class UpdateManagerScreen extends StatefulWidget {
  const UpdateManagerScreen({super.key});

  @override
  State<UpdateManagerScreen> createState() => _UpdateManagerScreenState();
}

class _UpdateManagerScreenState extends State<UpdateManagerScreen> {
  /// Card keys, to scroll to a device on "View".
  final Map<String, GlobalKey> _cardKeys = <String, GlobalKey>{};

  /// Sections top to bottom.
  static const List<(DeviceCardKind, String)> _sections =
      <(DeviceCardKind, String)>[
        (DeviceCardKind.failed, 'Needs attention'),
        (DeviceCardKind.available, 'Updates available'),
        (DeviceCardKind.inProgress, 'In progress'),
        (DeviceCardKind.offline, 'Offline'),
        (DeviceCardKind.upToDate, 'Up to date'),
        (DeviceCardKind.unknown, 'Last known status'),
      ];

  GlobalKey _keyOf(String deviceId) =>
      _cardKeys.putIfAbsent(deviceId, GlobalKey.new);

  @override
  Widget build(BuildContext context) {
    final double scale = FlowHubScale.of(context);
    return FlowHubSubScreenScaffold(
      scale: scale,
      title: 'Update Manager',
      headerIconAsset: 'assets/images/monitor.png',
      headerIconWidth: 40,
      headerIconHeight: 40,
      headerIconLeft: 52,
      headerTitleGap: 45,
      body: BlocConsumer<UpdateManagerCubit, UpdateManagerState>(
        listenWhen: (UpdateManagerState a, UpdateManagerState b) =>
            a.focusSeq != b.focusSeq,
        listener: (BuildContext context, UpdateManagerState state) {
          final String? id = state.focusDeviceId;
          if (id == null) {
            return;
          }
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final BuildContext? card = _cardKeys[id]?.currentContext;
            if (card != null) {
              Scrollable.ensureVisible(
                card,
                duration: const Duration(milliseconds: 300),
                alignment: 0.1,
              );
            }
          });
        },
        builder: (BuildContext context, UpdateManagerState state) {
          final UpdateManagerCubit cubit = context.read<UpdateManagerCubit>();
          if (state.status == UpdateManagerStatus.loading &&
              state.devices.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<DeviceView> views = cubit.views;
          final UpdateSummary summary = DeviceViews.summary(views);
          return ListView(
            padding: EdgeInsets.fromLTRB(
              48 * scale,
              0,
              48 * scale,
              48 * scale,
            ),
            children: <Widget>[
              _Summary(
                scale: scale,
                state: state,
                summary: summary,
                onRefresh: cubit.refresh,
                onUpdateAll: cubit.updateAll,
              ),
              if (state.banner != null) ...<Widget>[
                SizedBox(height: 40 * scale),
                _Banner(
                  scale: scale,
                  banner: state.banner!,
                  onDismiss: cubit.dismissBanner,
                  onRetry: cubit.refresh,
                  onView: cubit.viewDevice,
                ),
              ],
              if (views.isEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 80 * scale),
                  child: Center(
                    child: Text(
                      state.status == UpdateManagerStatus.error
                          ? 'Could not load the store devices.'
                          : 'No devices in this store.',
                      style: umText(scale, 24, color: UmColors.subText),
                    ),
                  ),
                ),
              for (final (DeviceCardKind kind, String title) in _sections)
                ..._section(scale, state, cubit, views, kind, title),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _section(
    double scale,
    UpdateManagerState state,
    UpdateManagerCubit cubit,
    List<DeviceView> views,
    DeviceCardKind kind,
    String title,
  ) {
    final List<DeviceView> list = <DeviceView>[
      for (final DeviceView v in views)
        if (v.kind == kind) v,
    ];
    if (list.isEmpty) {
      return const <Widget>[];
    }
    return <Widget>[
      SizedBox(height: 48 * scale),
      Row(
        children: <Widget>[
          Text(title, style: umText(scale, 26, weight: FontWeight.w600)),
          SizedBox(width: 12 * scale),
          Container(
            width: 34 * scale,
            height: 34 * scale,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: UmColors.pill,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${list.length}',
              style: umText(scale, 21, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
      SizedBox(height: 20 * scale),
      for (final DeviceView v in list)
        UmDeviceCard(
          key: _keyOf(v.deviceId),
          scale: scale,
          view: v,
          expanded: state.expanded.contains(v.deviceId),
          focused: state.focusDeviceId == v.deviceId &&
              state.expanded.contains(v.deviceId),
          builds: state.builds[v.deviceId],
          updateTarget: cubit.updateTargetOf(v.device),
          rollbackTarget: cubit.rollbackTargetOf(v.deviceId),
          requesting: state.requesting.contains(v.deviceId),
          actions: UmCardActions(
            onToggle: () => cubit.toggleExpanded(v.deviceId),
            onUpdate: () => cubit.update(v.deviceId),
            onRollBack: () => cubit.rollBack(v.deviceId),
            onSelect: (int versionId) =>
                cubit.selectVersion(v.deviceId, versionId),
            onUseLatest: () => cubit.useLatest(v.deviceId),
          ),
        ),
    ];
  }
}

/// Title, colored counts, "Last checked", Refresh and Update all (n).
class _Summary extends StatelessWidget {
  const _Summary({
    required this.scale,
    required this.state,
    required this.summary,
    required this.onRefresh,
    required this.onUpdateAll,
  });

  final double scale;
  final UpdateManagerState state;
  final UpdateSummary summary;
  final VoidCallback onRefresh;
  final VoidCallback onUpdateAll;

  @override
  Widget build(BuildContext context) {
    final bool online = state.tabletOnline;
    final bool allGood = online && summary.allUpToDate;
    final List<(Color, String, Color, FontWeight)> legend = online
        ? <(Color, String, Color, FontWeight)>[
            if (summary.failed > 0)
              (UmColors.red, '${summary.failed} failed', UmColors.red, FontWeight.w400),
            if (summary.ready > 0)
              (UmColors.lightBlue, '${summary.ready} ready to update', UmColors.text, FontWeight.w600),
            if (summary.updating > 0)
              summary.finishing == summary.updating
                  ? (UmColors.navy, '${summary.finishing} finishing', UmColors.text, FontWeight.w400)
                  : (UmColors.navy, '${summary.updating} updating', UmColors.text, FontWeight.w400),
            if (summary.offline > 0)
              (UmColors.red, '${summary.offline} offline', UmColors.subText, FontWeight.w400),
            if (summary.updatedRecently > 0 && !allGood)
              (UmColors.green, '${summary.updatedRecently} updated just now', UmColors.green, FontWeight.w400),
          ]
        : const <(Color, String, Color, FontWeight)>[];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  if (allGood) ...<Widget>[
                    Icon(
                      Icons.check_circle_outline,
                      size: 32 * scale,
                      color: UmColors.green,
                    ),
                    SizedBox(width: 16 * scale),
                  ],
                  Text(
                    _title(online, allGood),
                    style: umText(scale, 32, weight: FontWeight.w600),
                  ),
                ],
              ),
              if (legend.isNotEmpty) ...<Widget>[
                SizedBox(height: 8 * scale),
                Wrap(
                  spacing: 24 * scale,
                  children: <Widget>[
                    for (final (Color dot, String text, Color color, FontWeight weight)
                        in legend)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 10 * scale,
                            height: 10 * scale,
                            decoration: BoxDecoration(
                              color: dot,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 10 * scale),
                          Text(
                            text,
                            style: umText(scale, 22, color: color, weight: weight),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
              SizedBox(height: 8 * scale),
              Text(
                'Last checked ${umTime(state.loadedAt)}',
                style: umText(scale, 21, color: UmColors.subText),
              ),
            ],
          ),
        ),
        UmLinkButton(
          scale: scale,
          label: 'Refresh',
          icon: Icons.refresh,
          size: 22,
          onPressed: onRefresh,
        ),
        if (online && summary.needUpdate > 0) ...<Widget>[
          SizedBox(width: 24 * scale),
          UmPrimaryButton(
            scale: scale,
            label: 'Update all (${summary.needUpdate})',
            onPressed: onUpdateAll,
          ),
        ],
      ],
    );
  }

  /// The biggest of need-an-update / updating / offline names the screen
  /// (ties in that order).
  String _title(bool online, bool allGood) {
    if (!online) {
      return "Can't check for updates";
    }
    if (allGood) {
      return 'All devices are up to date';
    }
    final int need = summary.needUpdate;
    final int updating = summary.updating;
    final int offline = summary.offline;
    if (need >= updating && need >= offline && need > 0) {
      return need == 1
          ? '1 device needs an update'
          : '$need devices need an update';
    }
    if (updating >= offline && updating > 0) {
      if (summary.finishing == updating) {
        return updating == 1
            ? '1 device is finishing its update'
            : '$updating devices are finishing their update';
      }
      return updating == 1 ? '1 device is updating' : '$updating devices are updating';
    }
    return offline == 1 ? '1 device is offline' : '$offline devices are offline';
  }
}

/// The one banner: info / success / error / offline, with View or Try again
/// and a close button.
class _Banner extends StatelessWidget {
  const _Banner({
    required this.scale,
    required this.banner,
    required this.onDismiss,
    required this.onRetry,
    required this.onView,
  });

  final double scale;
  final UpdateBanner banner;
  final VoidCallback onDismiss;
  final VoidCallback onRetry;
  final ValueChanged<String> onView;

  @override
  Widget build(BuildContext context) {
    final (Color background, IconData icon, Color iconColor) = switch (banner.kind) {
      UpdateBannerKind.success => (
        UmColors.successBanner,
        Icons.check_circle_outline,
        UmColors.green,
      ),
      UpdateBannerKind.error || UpdateBannerKind.offline => (
        UmColors.errorBanner,
        Icons.error_outline,
        UmColors.darkRed,
      ),
      UpdateBannerKind.info => (
        UmColors.infoBanner,
        Icons.info_outline,
        UmColors.accent,
      ),
    };
    final String? deviceId = banner.deviceId;
    final bool retry =
        banner.kind == UpdateBannerKind.error ||
        banner.kind == UpdateBannerKind.offline;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24 * scale, vertical: 20 * scale),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 30 * scale, color: iconColor),
          SizedBox(width: 16 * scale),
          Expanded(child: Text(banner.message, style: umText(scale, 21))),
          if (deviceId != null)
            UmLinkButton(
              scale: scale,
              label: 'View',
              onPressed: () => onView(deviceId),
            )
          else if (retry)
            UmLinkButton(scale: scale, label: 'Try again', onPressed: onRetry),
          SizedBox(width: 16 * scale),
          InkWell(
            borderRadius: BorderRadius.circular(20 * scale),
            onTap: onDismiss,
            child: Padding(
              padding: EdgeInsets.all(6 * scale),
              child: Icon(Icons.close, size: 30 * scale, color: UmColors.subText),
            ),
          ),
        ],
      ),
    );
  }
}
