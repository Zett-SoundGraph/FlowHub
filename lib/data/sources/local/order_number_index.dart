import 'dart:collection';

import 'package:flowhub/domain/entities/order/order.dart';
import 'package:injectable/injectable.dart' hide Order;

/// Every number an order goes by (its unique orderNo, POS receipt number and
/// customer-facing display number), mapped to the display number, so the
/// Flow Log files each MQTT message under the number people search for
/// (e.g. `K-023`), whichever number the message itself carries.
///
/// Fed with the live orders on every order save; an order that leaves the
/// board stays known for [maxOrders] more orders, so a late message (a
/// pickup, a receipt scan) still resolves.
@lazySingleton
class OrderNumberIndex {
  /// Orders kept, oldest dropped first.
  static const int maxOrders = 1000;

  /// orderNo → the numbers it is known by, in insertion order.
  final LinkedHashMap<String, List<String>> _numbersByOrder =
      LinkedHashMap<String, List<String>>();

  /// Any known number → display number.
  final Map<String, String> _displayNoOf = <String, String>{};

  /// Adds or refreshes [orders]. An order seen again moves to the newest
  /// end, so the oldest one is dropped when over [maxOrders].
  void update(Iterable<Order> orders) {
    for (final Order order in orders) {
      if (order.orderNo.isEmpty) continue;
      _remove(order.orderNo);
      final String displayNo = order.displayNumber;
      final List<String> numbers = <String>[
        order.orderNo,
        if (order.displayNo.isNotEmpty) order.displayNo,
        if (order.receiptNo.isNotEmpty) order.receiptNo,
      ];
      for (final String number in numbers) {
        _displayNoOf[number] = displayNo;
      }
      _numbersByOrder[order.orderNo] = numbers;
    }
    while (_numbersByOrder.length > maxOrders) {
      _remove(_numbersByOrder.keys.first);
    }
  }

  /// The display number of the order known by [number], or null.
  String? displayNoOf(String number) => _displayNoOf[number];

  void _remove(String orderNo) {
    final List<String>? numbers = _numbersByOrder.remove(orderNo);
    if (numbers == null) return;
    for (final String number in numbers) {
      _displayNoOf.remove(number);
    }
  }
}
