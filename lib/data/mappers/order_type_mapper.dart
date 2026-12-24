import 'package:flowhub/domain/enums/order_type.dart';

/// Reads the dine-in / takeout value of an incoming kiosk or POS order:
/// `order.orderType` (DINE_IN, TAKEOUT, MIXED or null) and
/// `order.items[].orderType` (DINE_IN, TAKEOUT or null). Null, missing or an
/// unknown value keeps today's behavior; it never rejects the order.
class OrderTypeMapper {
  OrderTypeMapper._();

  /// JSON key of the value in the kiosk / POS order payload.
  static const String field = 'orderType';

  /// Values that mean dine-in, compared trimmed and upper-cased.
  static const Set<String> dineInValues = <String>{'DINE_IN'};

  /// Values that mean takeout.
  static const Set<String> takeoutValues = <String>{'TAKEOUT'};

  /// The order value for an order with both takeout and dine-in cups.
  static const String mixedValue = 'MIXED';

  /// Dine-in only for a value in [dineInValues]. Anything else (missing,
  /// empty, a takeout value or an unknown one) is takeout, so an order that
  /// doesn't carry the field keeps today's behavior.
  static OrderType fromRaw(Object? raw) {
    if (raw is! String) return OrderType.takeout;
    // return dineInValues.contains(raw.trim().toUpperCase())
    //     ? OrderType.dineIn
    //     : OrderType.takeout;
    final String value = raw.trim().toUpperCase();
    if (value == mixedValue) return OrderType.mixed;
    return dineInValues.contains(value) ? OrderType.dineIn : OrderType.takeout;
  }

  /// One cup's value: takeout or dine-in, null when unknown (missing, null,
  /// MIXED or anything else).
  static OrderType? cupFromRaw(Object? raw) {
    if (raw is! String) return null;
    final String value = raw.trim().toUpperCase();
    if (dineInValues.contains(value)) return OrderType.dineIn;
    if (takeoutValues.contains(value)) return OrderType.takeout;
    return null;
  }
}
