// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nudof_dispense_message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NudofDispenseMessage _$NudofDispenseMessageFromJson(
  Map<String, dynamic> json,
) => _NudofDispenseMessage(
  eventId: json['eventId'] as String? ?? '',
  version: (json['version'] as num?)?.toInt() ?? 0,
  orderNo: json['orderNo'] as String? ?? '',
  seq: (json['seq'] as num?)?.toInt() ?? 0,
  status: json['status'] as String? ?? 'COMPLETED',
  apower: (json['apower'] as num?)?.toDouble() ?? 0.0,
  baseline: (json['baseline'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$NudofDispenseMessageToJson(
  _NudofDispenseMessage instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'version': instance.version,
  'orderNo': instance.orderNo,
  'seq': instance.seq,
  'status': instance.status,
  'apower': instance.apower,
  'baseline': instance.baseline,
};
