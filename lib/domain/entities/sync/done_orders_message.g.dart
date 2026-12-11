// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'done_orders_message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DoneOrdersMessage _$DoneOrdersMessageFromJson(Map<String, dynamic> json) =>
    _DoneOrdersMessage(
      mode: json['mode'] as String? ?? DoneOrdersMessage.append,
      batchId: json['batchId'] as String? ?? '',
      part: (json['part'] as num?)?.toInt() ?? 1,
      parts: (json['parts'] as num?)?.toInt() ?? 1,
      orders:
          (json['orders'] as List<dynamic>?)
              ?.map((e) => Order.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$DoneOrdersMessageToJson(_DoneOrdersMessage instance) =>
    <String, dynamic>{
      'mode': instance.mode,
      'batchId': instance.batchId,
      'part': instance.part,
      'parts': instance.parts,
      'orders': instance.orders,
    };
