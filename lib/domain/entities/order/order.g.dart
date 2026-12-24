// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Order _$OrderFromJson(Map<String, dynamic> json) => _Order(
  orderNo: json['orderNo'] as String? ?? '',
  rawOrderId: json['rawOrderId'] as String? ?? '',
  nickname: json['nickname'] as String?,
  language: json['language'] as String? ?? '',
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => SubItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  drinkCount: (json['drinkCount'] as num?)?.toInt() ?? 0,
  foodCount: (json['foodCount'] as num?)?.toInt() ?? 0,
  bottleCount: (json['bottleCount'] as num?)?.toInt() ?? 0,
  receivedAt: json['receivedAt'] == null
      ? null
      : DateTime.parse(json['receivedAt'] as String),
  stateEnteredAt: json['stateEnteredAt'] == null
      ? null
      : DateTime.parse(json['stateEnteredAt'] as String),
  displayNo: json['displayNo'] as String? ?? '',
  receiptNo: json['receiptNo'] as String? ?? '',
  channel: json['channel'] as String? ?? '',
  totalAmount: (json['totalAmount'] as num?)?.toInt(),
  currency: json['currency'] as String?,
  paymentStatus: json['paymentStatus'] as String?,
  cancelledAt: json['cancelledAt'] == null
      ? null
      : DateTime.parse(json['cancelledAt'] as String),
  cancelledBy: json['cancelledBy'] as String?,
  pickedUpBy: json['pickedUpBy'] as String?,
  dumpDueAt: json['dumpDueAt'] == null
      ? null
      : DateTime.parse(json['dumpDueAt'] as String),
  dumpedAt: json['dumpedAt'] == null
      ? null
      : DateTime.parse(json['dumpedAt'] as String),
  dumpPath: json['dumpPath'] as String?,
  dumpedCupCount: (json['dumpedCupCount'] as num?)?.toInt(),
  orderType:
      $enumDecodeNullable(
        _$OrderTypeEnumMap,
        json['orderType'],
        unknownValue: OrderType.takeout,
      ) ??
      OrderType.takeout,
);

Map<String, dynamic> _$OrderToJson(_Order instance) => <String, dynamic>{
  'orderNo': instance.orderNo,
  'rawOrderId': instance.rawOrderId,
  'nickname': instance.nickname,
  'language': instance.language,
  'items': instance.items,
  'drinkCount': instance.drinkCount,
  'foodCount': instance.foodCount,
  'bottleCount': instance.bottleCount,
  'receivedAt': instance.receivedAt?.toIso8601String(),
  'stateEnteredAt': instance.stateEnteredAt?.toIso8601String(),
  'displayNo': instance.displayNo,
  'receiptNo': instance.receiptNo,
  'channel': instance.channel,
  'totalAmount': instance.totalAmount,
  'currency': instance.currency,
  'paymentStatus': instance.paymentStatus,
  'cancelledAt': instance.cancelledAt?.toIso8601String(),
  'cancelledBy': instance.cancelledBy,
  'pickedUpBy': instance.pickedUpBy,
  'dumpDueAt': instance.dumpDueAt?.toIso8601String(),
  'dumpedAt': instance.dumpedAt?.toIso8601String(),
  'dumpPath': instance.dumpPath,
  'dumpedCupCount': instance.dumpedCupCount,
  'orderType': _$OrderTypeEnumMap[instance.orderType]!,
};

const _$OrderTypeEnumMap = {
  OrderType.takeout: 'takeout',
  OrderType.dineIn: 'dineIn',
  OrderType.mixed: 'mixed',
};
