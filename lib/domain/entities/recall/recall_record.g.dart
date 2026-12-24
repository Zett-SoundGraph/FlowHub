// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recall_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecallRecord _$RecallRecordFromJson(Map<String, dynamic> json) =>
    _RecallRecord(
      recalledAt: DateTime.parse(json['recalledAt'] as String),
      recalledBy: json['recalledBy'] as String?,
      method: json['method'] as String? ?? RecallRecord.methodManual,
      fromStage: json['fromStage'] as String? ?? 'CALL',
      reason: json['reason'] as String?,
      note: json['note'] as String?,
      staff: json['staff'] as String?,
      brewCompletedAt: json['brewCompletedAt'] == null
          ? null
          : DateTime.parse(json['brewCompletedAt'] as String),
      brewCompletedBy: json['brewCompletedBy'] as String?,
      brewStartedAt: json['brewStartedAt'] == null
          ? null
          : DateTime.parse(json['brewStartedAt'] as String),
      brewStartedBy: json['brewStartedBy'] as String?,
      cancelledAt: json['cancelledAt'] == null
          ? null
          : DateTime.parse(json['cancelledAt'] as String),
    );

Map<String, dynamic> _$RecallRecordToJson(_RecallRecord instance) =>
    <String, dynamic>{
      'recalledAt': instance.recalledAt.toIso8601String(),
      'recalledBy': instance.recalledBy,
      'method': instance.method,
      'fromStage': instance.fromStage,
      'reason': instance.reason,
      'note': instance.note,
      'staff': instance.staff,
      'brewCompletedAt': instance.brewCompletedAt?.toIso8601String(),
      'brewCompletedBy': instance.brewCompletedBy,
      'brewStartedAt': instance.brewStartedAt?.toIso8601String(),
      'brewStartedBy': instance.brewStartedBy,
      'cancelledAt': instance.cancelledAt?.toIso8601String(),
    };
