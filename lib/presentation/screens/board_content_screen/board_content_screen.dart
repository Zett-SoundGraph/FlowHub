import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/presentation/cubit/board_content/board_content_cubit.dart';
import 'package:flowhub/presentation/cubit/board_content/board_content_state.dart';
import 'package:flowhub/presentation/widgets/flowhub_sub_screen_scaffold.dart';

/// Switches what the boards show: a board's image (board/{deviceId}/content,
/// or SET_CONTENT for the pickup table) and Promotion Board campaigns
/// (promo/trigger). Only ids from each board's own catalog are offered.
/// Styled like the Pickup Table Theme screen.
class BoardContentScreen extends StatelessWidget {
  const BoardContentScreen({super.key});

  /// Duration choices in seconds; 0 keeps the content until switched again.
  static const List<int> _durations = [0, 30, 60, 300];

  static String _durationLabel(int seconds) => switch (seconds) {
        0 => 'Until changed',
        < 60 => '$seconds sec',
        _ => '${seconds ~/ 60} min',
      };

  @override
  Widget build(BuildContext context) {
    final scale = FlowHubScale.of(context);

    return FlowHubSubScreenScaffold(
      scale: scale,
      title: 'Board Content',
      headerIconAsset: 'assets/images/monitor.png',
      headerIconWidth: 36,
      headerIconHeight: 36,
      headerIconLeft: 52,
      headerTitleGap: 48,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 48 * scale, vertical: 16 * scale),
        child: BlocBuilder<BoardContentCubit, BoardContentState>(
          builder: (context, state) {
            final cubit = context.read<BoardContentCubit>();
            final contentBoards =
                state.boards.where((b) => b.contents.isNotEmpty).toList();
            final campaigns = cubit.campaigns;
            final campaignId = state.selectedCampaignId;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoCard(
                  scale: scale,
                  text: state.boards.isEmpty
                      ? 'No board catalog received yet. Each board sends its '
                          'list when it connects to the broker.'
                      : '${state.boards.length} board(s): '
                          '${state.boards.map((b) => b.displayName).join(', ')}',
                ),
                SizedBox(height: 32 * scale),
                _SectionTitle(scale: scale, text: 'Board Image'),
                SizedBox(height: 12 * scale),
                _ChipRow<int>(
                  scale: scale,
                  label: 'Show for',
                  options: _durations,
                  isSelected: (v) => v == state.contentDurationSec,
                  labelOf: _durationLabel,
                  onSelect: cubit.selectContentDuration,
                ),
                if (contentBoards.isEmpty) ...[
                  SizedBox(height: 16 * scale),
                  _Hint(scale: scale, text: 'No board has images to switch.'),
                ],
                for (final board in contentBoards) ...[
                  SizedBox(height: 24 * scale),
                  _BoardCard(
                    scale: scale,
                    board: board,
                    selected: state.selectedContent[board.deviceId],
                    enabled: !state.isSending,
                    onSelect: (id) => cubit.selectContent(board.deviceId, id),
                    onApply: () => cubit.applyContent(board),
                  ),
                ],
                SizedBox(height: 48 * scale),
                _SectionTitle(scale: scale, text: 'Promotion Campaign'),
                SizedBox(height: 12 * scale),
                if (campaigns.isEmpty)
                  _Hint(scale: scale, text: 'No board has campaigns.')
                else ...[
                  _ChipRow<BoardCampaign>(
                    scale: scale,
                    label: 'Campaign',
                    options: campaigns,
                    isSelected: (c) => c.campaignId == campaignId,
                    labelOf: (c) => c.displayName,
                    onSelect: (c) => cubit.selectCampaign(c.campaignId),
                  ),
                  if (campaignId != null) ...[
                    SizedBox(height: 24 * scale),
                    _ChipRow<BoardCatalog>(
                      scale: scale,
                      label: state.promoTargets.isEmpty
                          ? 'Boards (none picked: every Promotion Board)'
                          : 'Boards',
                      options: cubit.boardsWithCampaign(campaignId),
                      isSelected: (b) => state.promoTargets.contains(b.deviceId),
                      labelOf: (b) => b.displayName,
                      onSelect: (b) => cubit.togglePromoTarget(b.deviceId),
                    ),
                  ],
                  SizedBox(height: 24 * scale),
                  _ChipRow<int>(
                    scale: scale,
                    label: 'Priority',
                    options: const [1, 2, 3],
                    isSelected: (v) => v == state.promoPriority,
                    labelOf: (v) => '$v',
                    onSelect: cubit.selectPromoPriority,
                  ),
                  SizedBox(height: 24 * scale),
                  _ChipRow<int>(
                    scale: scale,
                    label: 'Show for',
                    options: _durations,
                    isSelected: (v) => v == state.promoDurationSec,
                    labelOf: _durationLabel,
                    onSelect: cubit.selectPromoDuration,
                  ),
                  SizedBox(height: 32 * scale),
                  _ActionButton(
                    scale: scale,
                    label: 'Trigger Campaign',
                    enabled: campaignId != null && !state.isSending,
                    onTap: cubit.triggerPromo,
                  ),
                ],
                if (state.lastSent != null) ...[
                  SizedBox(height: 32 * scale),
                  _Hint(scale: scale, text: state.lastSent!),
                ],
                SizedBox(height: 48 * scale),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BoardCard extends StatelessWidget {
  final double scale;
  final BoardCatalog board;
  final String? selected;
  final bool enabled;
  final ValueChanged<String> onSelect;
  final VoidCallback onApply;

  const _BoardCard({
    required this.scale,
    required this.board,
    required this.selected,
    required this.enabled,
    required this.onSelect,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: const Color(0x1A1A1C1E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ChipRow<BoardContent>(
            scale: scale,
            label: board.displayName,
            options: board.contents,
            isSelected: (c) => c.contentId == selected,
            labelOf: (c) => c.displayName,
            onSelect: (c) => onSelect(c.contentId),
          ),
          SizedBox(height: 20 * scale),
          _ActionButton(
            scale: scale,
            label: 'Apply',
            enabled: enabled && selected != null,
            onTap: onApply,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final double scale;
  final String text;

  const _SectionTitle({required this.scale, required this.text});

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          fontFamily: flowhubFontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 30 * scale,
          color: const Color(0xFF1A1C1E),
        ),
      );
}

class _Hint extends StatelessWidget {
  final double scale;
  final String text;

  const _Hint({required this.scale, required this.text});

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          fontFamily: flowhubFontFamily,
          fontSize: 22 * scale,
          color: const Color(0x941A1C1E),
        ),
      );
}

class _InfoCard extends StatelessWidget {
  final double scale;
  final String text;

  const _InfoCard({required this.scale, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(24 * scale),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16 * scale),
          border: Border.all(color: const Color(0x1A1A1C1E)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: flowhubFontFamily,
            fontSize: 24 * scale,
            color: const Color(0xFF1A1C1E),
          ),
        ),
      );
}

class _ChipRow<T> extends StatelessWidget {
  final double scale;
  final String label;
  final List<T> options;
  final bool Function(T) isSelected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelect;

  const _ChipRow({
    required this.scale,
    required this.label,
    required this.options,
    required this.isSelected,
    required this.labelOf,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: flowhubFontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 26 * scale,
            color: const Color(0xFF1A1C1E),
          ),
        ),
        SizedBox(height: 12 * scale),
        Wrap(
          spacing: 16 * scale,
          runSpacing: 16 * scale,
          children: [
            for (final option in options)
              _Chip(
                scale: scale,
                label: labelOf(option),
                selected: isSelected(option),
                onTap: () => onSelect(option),
              ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final double scale;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.scale,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFFE1ECF3) : const Color(0xFFEFF1F3);
    final border = selected ? const Color(0xFF5FA0C0) : const Color(0x941A1C1E);

    return InkWell(
      borderRadius: BorderRadius.circular(12 * scale),
      onTap: onTap,
      child: Container(
        height: 68 * scale,
        padding: EdgeInsets.symmetric(horizontal: 28 * scale),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12 * scale),
          border: Border.all(color: border, width: 1 * scale),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: flowhubFontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 24 * scale,
            color: const Color(0xFF1A1C1E),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final double scale;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _ActionButton({
    required this.scale,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16 * scale),
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: Container(
          width: double.infinity,
          height: 98 * scale,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFE1ECF3),
            borderRadius: BorderRadius.circular(16 * scale),
            border: Border.all(color: const Color(0xFF5FA0C0), width: 1 * scale),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: flowhubFontFamily,
              fontWeight: FontWeight.w700,
              fontSize: 28 * scale,
              color: const Color(0xFF1A1C1E),
            ),
          ),
        ),
      ),
    );
  }
}
