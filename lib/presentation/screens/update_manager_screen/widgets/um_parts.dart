import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/domain/entities/flow_installation/device_build.dart';
import 'package:flutter/material.dart';

/// Colors of the Update Manager (Figma).
class UmColors {
  UmColors._();

  static const Color text = Color(0xFF1A1C1E);
  static const Color subText = Color(0xFF64748B);
  static const Color navy = Color(0xFF0B2D45);
  static const Color accent = Color(0xFF1F5F80);
  static const Color lightBlue = Color(0xFF5BA4CF);
  static const Color online = Color(0xFF2E7D32);
  static const Color offline = Color(0xFFB3261E);
  static const Color red = Color(0xFFD93025);
  static const Color darkRed = Color(0xFF9B1C1C);
  static const Color green = Color(0xFF2E7D32);
  static const Color border = Color(0xFFE2E8F0);
  static const Color failedBorder = Color(0xFFF4A6A6);
  static const Color focusBorder = Color(0xFF1F5F80);
  static const Color iconTile = Color(0xFFF1F5F9);
  static const Color panel = Color(0xFFF5F7FA);
  static const Color failedPanel = Color(0xFFFBF1F1);
  static const Color progressPanel = Color(0xFFE6EFF5);
  static const Color infoBanner = Color(0xFFE6EFF5);
  static const Color errorBanner = Color(0xFFFDE6E6);
  static const Color successBanner = Color(0xFFE7F5EA);
  static const Color pill = Color(0xFFE5E9EF);
  static const Color latestBg = Color(0xFFE3F4E5);
  static const Color latestText = Color(0xFF1E5E2B);
  static const Color disabledBg = Color(0xFFE2E8F0);
  static const Color disabledText = Color(0xFF94A3B8);
  static const Color divider = Color(0xFFDCE3EA);
}

/// Text style in the FlowHub font, sized in Figma pixels.
TextStyle umText(
  double scale,
  double size, {
  Color color = UmColors.text,
  FontWeight weight = FontWeight.w400,
  double height = 1.35,
}) => TextStyle(
  fontFamily: flowhubFontFamily,
  fontSize: size * scale,
  fontWeight: weight,
  height: height,
  color: color,
);

/// Filled navy button ("Update", "Retry", "Update all (n)"); disabled when
/// [onPressed] is null.
class UmPrimaryButton extends StatelessWidget {
  const UmPrimaryButton({
    super.key,
    required this.scale,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final double scale;
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !busy;
    return Material(
      color: enabled ? UmColors.navy : UmColors.disabledBg,
      borderRadius: BorderRadius.circular(16 * scale),
      child: InkWell(
        borderRadius: BorderRadius.circular(16 * scale),
        onTap: enabled ? onPressed : null,
        child: Container(
          height: 64 * scale,
          padding: EdgeInsets.symmetric(horizontal: 32 * scale),
          alignment: Alignment.center,
          child: busy
              ? SizedBox(
                  width: 28 * scale,
                  height: 28 * scale,
                  child: CircularProgressIndicator(
                    strokeWidth: 3 * scale,
                    color: UmColors.disabledText,
                  ),
                )
              : Text(
                  label,
                  style: umText(
                    scale,
                    26,
                    weight: FontWeight.w600,
                    color: enabled ? Colors.white : UmColors.disabledText,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Outlined navy button ("Roll back").
class UmOutlinedButton extends StatelessWidget {
  const UmOutlinedButton({
    super.key,
    required this.scale,
    required this.label,
    required this.onPressed,
  });

  final double scale;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16 * scale),
      child: InkWell(
        borderRadius: BorderRadius.circular(16 * scale),
        onTap: onPressed,
        child: Container(
          height: 64 * scale,
          padding: EdgeInsets.symmetric(horizontal: 32 * scale),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16 * scale),
            border: Border.all(
              color: enabled ? UmColors.navy : UmColors.disabledText,
              width: 2 * scale,
            ),
          ),
          child: Text(
            label,
            style: umText(
              scale,
              26,
              weight: FontWeight.w600,
              color: enabled ? UmColors.navy : UmColors.disabledText,
            ),
          ),
        ),
      ),
    );
  }
}

/// Text button in the accent color ("View", "Try again", "Use latest").
class UmLinkButton extends StatelessWidget {
  const UmLinkButton({
    super.key,
    required this.scale,
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = 26,
  });

  final double scale;
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final double size;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8 * scale),
    onTap: onPressed,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 8 * scale),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: (size + 4) * scale, color: UmColors.accent),
            SizedBox(width: 6 * scale),
          ],
          Text(
            label,
            style: umText(
              scale,
              size,
              weight: FontWeight.w600,
              color: UmColors.accent,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Small rounded label ("Latest", "NEW", "Installed").
class UmBadge extends StatelessWidget {
  const UmBadge.latest({super.key, required this.scale})
    : label = 'Latest',
      background = UmColors.latestBg,
      foreground = UmColors.latestText;

  const UmBadge.newRelease({super.key, required this.scale})
    : label = 'NEW',
      background = UmColors.navy,
      foreground = Colors.white;

  const UmBadge.installed({super.key, required this.scale})
    : label = 'Installed',
      background = UmColors.disabledBg,
      foreground = UmColors.subText;

  final double scale;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 2 * scale),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20 * scale),
    ),
    child: Text(
      label,
      style: umText(scale, 21, weight: FontWeight.w600, color: foreground),
    ),
  );
}

/// The four-step bar of a running update.
class UmStepBar extends StatelessWidget {
  const UmStepBar({super.key, required this.scale, required this.current});

  /// 0 Requested, 1 Downloading, 2 Installing, 3 Confirming.
  final int current;
  final double scale;

  static const List<String> _labels = <String>[
    'Requested',
    'Downloading',
    'Installing',
    'Confirming',
  ];

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      for (int i = 0; i < _labels.length; i++) ...<Widget>[
        if (i > 0) SizedBox(width: 12 * scale),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                height: 6 * scale,
                decoration: BoxDecoration(
                  color: i < current
                      ? UmColors.navy
                      : i == current
                      ? UmColors.lightBlue
                      : UmColors.border,
                  borderRadius: BorderRadius.circular(3 * scale),
                ),
              ),
              SizedBox(height: 10 * scale),
              Text(
                _labels[i],
                style: umText(
                  scale,
                  21,
                  weight: i == current ? FontWeight.w600 : FontWeight.w400,
                  color: i == current
                      ? UmColors.navy
                      : i < current
                      ? UmColors.text
                      : UmColors.subText,
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// A horizontal progress bar (collapsed in-progress card).
class UmProgressBar extends StatelessWidget {
  const UmProgressBar({super.key, required this.scale, required this.value});

  final double scale;

  /// 0..1
  final double value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 560 * scale,
    height: 8 * scale,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4 * scale),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        backgroundColor: UmColors.border,
        color: UmColors.navy,
      ),
    ),
  );
}

/// The version picker: a box showing the picked build that opens a menu of
/// [builds] (newest first). The installed build is shown greyed out and
/// cannot be picked.
class UmVersionDropdown extends StatelessWidget {
  const UmVersionDropdown({
    super.key,
    required this.scale,
    required this.builds,
    required this.selectedVersionId,
    required this.fallbackLabel,
    required this.onSelected,
    this.showLatestBadge = true,
    this.enabled = true,
  });

  final double scale;
  final List<DeviceBuild> builds;
  final int? selectedVersionId;

  /// Shown while the builds are not loaded yet.
  final String fallbackLabel;
  final ValueChanged<int> onSelected;
  final bool showLatestBadge;
  final bool enabled;

  DeviceBuild? get _selected {
    for (final DeviceBuild b in builds) {
      if (b.versionId == selectedVersionId) {
        return b;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final DeviceBuild? selected = _selected;
    final String label = selected?.versionNo ?? fallbackLabel;
    final bool latest = selected?.latest ?? showLatestBadge;
    return PopupMenuButton<int>(
      enabled: enabled && builds.isNotEmpty,
      onSelected: onSelected,
      offset: Offset(0, 76 * scale),
      color: Colors.white,
      elevation: 8,
      constraints: BoxConstraints(minWidth: 620 * scale, maxWidth: 620 * scale),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      itemBuilder: (BuildContext context) => _items(),
      child: Container(
        width: 600 * scale,
        height: 68 * scale,
        padding: EdgeInsets.symmetric(horizontal: 24 * scale),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12 * scale),
          border: Border.all(color: const Color(0xFFCBD5E1), width: 2 * scale),
        ),
        child: Row(
          children: <Widget>[
            Text(label, style: umText(scale, 26, weight: FontWeight.w600)),
            if (latest && showLatestBadge) ...<Widget>[
              SizedBox(width: 12 * scale),
              UmBadge.latest(scale: scale),
            ],
            const Spacer(),
            Icon(
              Icons.keyboard_arrow_down,
              size: 36 * scale,
              color: UmColors.text,
            ),
          ],
        ),
      ),
    );
  }

  List<PopupMenuEntry<int>> _items() {
    final List<PopupMenuEntry<int>> items = <PopupMenuEntry<int>>[
      PopupMenuItem<int>(
        enabled: false,
        height: 40 * scale,
        child: Text(
          'Select a version · newest first',
          style: umText(scale, 20, color: UmColors.subText),
        ),
      ),
    ];
    for (final DeviceBuild b in builds) {
      if (b.current) {
        items.add(const PopupMenuDivider());
      }
      items.add(
        PopupMenuItem<int>(
          value: b.versionId,
          enabled: !b.current,
          padding: EdgeInsets.symmetric(horizontal: 12 * scale),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 12 * scale,
              vertical: 12 * scale,
            ),
            decoration: BoxDecoration(
              color: b.versionId == selectedVersionId
                  ? UmColors.infoBanner
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12 * scale),
            ),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 44 * scale,
                  child: b.versionId == selectedVersionId
                      ? Icon(Icons.check, size: 28 * scale, color: UmColors.navy)
                      : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            b.versionNo,
                            style: umText(
                              scale,
                              26,
                              weight: FontWeight.w600,
                              color: b.current
                                  ? UmColors.disabledText
                                  : UmColors.text,
                            ),
                          ),
                          if (b.latest) ...<Widget>[
                            SizedBox(width: 10 * scale),
                            UmBadge.latest(scale: scale),
                          ],
                          if (b.current) ...<Widget>[
                            SizedBox(width: 10 * scale),
                            UmBadge.installed(scale: scale),
                          ],
                        ],
                      ),
                      Text(
                        b.current
                            ? 'Currently installed'
                            : 'Released ${umDate(b.uploadedAt)}',
                        style: umText(scale, 21, color: UmColors.subText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return items;
  }
}

const List<String> _months = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// `Nov 18, 2026`; `-` when unknown.
String umDate(DateTime? time) =>
    time == null ? '-' : '${_months[time.month - 1]} ${time.day}, ${time.year}';

/// `20:35`; `-` when unknown.
String umTime(DateTime? time) => time == null
    ? '-'
    : '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}';
