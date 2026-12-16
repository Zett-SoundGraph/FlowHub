import 'package:flowhub/domain/enums/order_type.dart';

/// Reads the dine-in / takeout value of an incoming kiosk or POS order.
///
/// PLACEHOLDER: the field name and its values are not agreed yet. Once they
/// are, change [field] and [dineInValues] here; nothing else needs to change.
class OrderTypeMapper {
  OrderTypeMapper._();

  /// JSON key of the value in the kiosk / POS order payload.
  static const String field = 'orderType';

  /// Values that mean dine-in, compared trimmed and upper-cased.
  static const Set<String> dineInValues = <String>{'DINE_IN'};

  /// Dine-in only for a value in [dineInValues]. Anything else (missing,
  /// empty, a takeout value or an unknown one) is takeout, so an order that
  /// doesn't carry the field keeps today's behavior.
  static OrderType fromRaw(Object? raw) {
    if (raw is! String) return OrderType.takeout;
    return dineInValues.contains(raw.trim().toUpperCase())
        ? OrderType.dineIn
        : OrderType.takeout;
  }
}
