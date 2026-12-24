import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flowhub/data/mappers/order_type_mapper.dart';
import 'package:flowhub/domain/entities/index.dart';

part 'kiosk_order_raw.freezed.dart';
part 'kiosk_order_raw.g.dart';

/// Raw payload published to the `beta/kiosk/order` MQTT topic when a
/// customer completes an order on the kiosk — see the shared "MQTT Topic"
/// spec sheet for the authoritative schema.
@freezed
abstract class KioskOrderRaw with _$KioskOrderRaw {
  const KioskOrderRaw._();

  const factory KioskOrderRaw({
    @Default('') String eventId,
    @Default('') String orderNo,
    @Default('') String language,
    @Default(0) int totalCups,
    String? orderTime,
    @Default([]) List<KioskOrderItemRaw> items,
    // Dine-in / takeout value, read by OrderTypeMapper (placeholder key).
    // ignore: invalid_annotation_target
    @JsonKey(name: OrderTypeMapper.field) Object? orderType,
  }) = _KioskOrderRaw;

  factory KioskOrderRaw.fromJson(Map<String, dynamic> json) =>
      _$KioskOrderRawFromJson(json);

  Order toEntity() {
    final now = DateTime.now();
    return Order(
      orderNo: orderNo,
      rawOrderId: orderNo,
      language: language,
      orderType: OrderTypeMapper.fromRaw(orderType),
      drinkCount: items.length,
      // items: items.map((item) => item.toSubItem()).toList(),
      // A cup without its own takeout / dine-in value takes the order's.
      items: items
          .map((item) => item.toSubItem().copyWith(
                orderType: OrderTypeMapper.cupFromRaw(item.orderType) ??
                    OrderTypeMapper.cupFromRaw(orderType),
              ))
          .toList(),
      receivedAt: now,
      stateEnteredAt: now,
    );
  }
}

/// One drink within a kiosk order — one `items[]` entry maps 1:1 to one
/// physical cup/[SubItem].
@freezed
abstract class KioskOrderItemRaw with _$KioskOrderItemRaw {
  const KioskOrderItemRaw._();

  const factory KioskOrderItemRaw({
    @Default(0) int seq,
    @Default('') String skuNo,
    @Default('') String menuName,
    @Default('') String temp,
    @Default('') String size,
    @Default([]) List<SelectedOption> options,
    // This cup's dine-in / takeout value (see OrderTypeMapper.cupFromRaw).
    // ignore: invalid_annotation_target
    @JsonKey(name: OrderTypeMapper.field) Object? orderType,
  }) = _KioskOrderItemRaw;

  factory KioskOrderItemRaw.fromJson(Map<String, dynamic> json) =>
      _$KioskOrderItemRawFromJson(json);

  SubItem toSubItem() => SubItem.initial(menuName).copyWith(
        skuNo: skuNo,
        temp: temp,
        size: size,
        selectedOptions: options,
      );
}
