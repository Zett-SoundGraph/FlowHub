import 'package:flowhub/domain/entities/staff/staff.dart';

/// Store operation settings kept on this Hub: the staff list and how long a
/// CALL order may wait before it is marked for DUMP.
class StoreOperationSettings {
  const StoreOperationSettings({
    this.staff = const <Staff>[],
    this.dumpAfterMinutes = defaultDumpAfterMinutes,
    this.staffUpdatedAt,
  });

  /// DUMP spec default: 60 minutes after the order entered CALL.
  static const int defaultDumpAfterMinutes = 60;

  /// Lowest and highest DUMP time the setting accepts.
  static const int minDumpAfterMinutes = 10;
  static const int maxDumpAfterMinutes = 240;

  final List<Staff> staff;
  final int dumpAfterMinutes;

  /// When [staff] last changed on any FlowHub: the staff list is shared
  /// between FlowHubs, and the latest change wins.
  final DateTime? staffUpdatedAt;

  Duration get dumpAfter => Duration(minutes: dumpAfterMinutes);

  StoreOperationSettings copyWith({
    List<Staff>? staff,
    int? dumpAfterMinutes,
    DateTime? staffUpdatedAt,
  }) =>
      StoreOperationSettings(
        staff: staff ?? this.staff,
        dumpAfterMinutes: dumpAfterMinutes ?? this.dumpAfterMinutes,
        staffUpdatedAt: staffUpdatedAt ?? this.staffUpdatedAt,
      );

  factory StoreOperationSettings.fromJson(Map<String, dynamic> json) {
    final Object? staff = json['staff'];
    final int minutes = (json['dumpAfterMinutes'] as num?)?.toInt() ??
        defaultDumpAfterMinutes;
    return StoreOperationSettings(
      staff: staff is List
          ? <Staff>[
              for (final Object? s in staff)
                if (s is Map) Staff.fromJson(Map<String, dynamic>.from(s)),
            ].where((Staff s) => s.id.isNotEmpty && s.name.isNotEmpty).toList()
          : const <Staff>[],
      dumpAfterMinutes:
          minutes.clamp(minDumpAfterMinutes, maxDumpAfterMinutes).toInt(),
      staffUpdatedAt:
          DateTime.tryParse(json['staffUpdatedAt']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'staff': <Map<String, dynamic>>[for (final Staff s in staff) s.toJson()],
        'dumpAfterMinutes': dumpAfterMinutes,
        if (staffUpdatedAt != null)
          'staffUpdatedAt': staffUpdatedAt!.toIso8601String(),
      };
}
