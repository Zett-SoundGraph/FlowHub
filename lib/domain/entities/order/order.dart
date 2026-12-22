import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flowhub/domain/entities/sub_item/sub_item.dart';
import 'package:flowhub/domain/enums/order_status.dart';
import 'package:flowhub/domain/enums/order_type.dart';

part 'order.freezed.dart';
part 'order.g.dart';

@freezed
abstract class Order with _$Order {
  const Order._();

  const factory Order({
    @Default('') String orderNo,
    @Default('') String rawOrderId,
    String? nickname,
    // From the kiosk order — carried through untouched so it can be
    // forwarded to display boards (e.g. Flow Board's status-bar copy) for
    // localization, even though nothing in FlowHub itself renders it yet.
    @Default('') String language,
    @Default([]) List<SubItem> items,
    @Default(0) int drinkCount,
    @Default(0) int foodCount,
    @Default(0) int bottleCount,
    DateTime? receivedAt,
    DateTime? stateEnteredAt,
    // POS (Smaregi) orders: the customer-facing number, sales channel and
    // amounts, kept as given and sent back through order sync. Empty / null
    // for kiosk orders (displayNo then falls back to orderNo).
    @Default('') String displayNo,
    // POS receipt number (the POS receipt's QR): sent to the pickup table
    // in ORDER_READY so a customer's receipt scan finds the order. Empty
    // for kiosk orders.
    @Default('') String receiptNo,
    @Default('') String channel,
    int? totalAmount,
    String? currency,
    String? paymentStatus,
    // Set when the order was cancelled at the POS; a cancelled order counts
    // as finished and syncs with tab CANCELLED.
    DateTime? cancelledAt,
    String? cancelledBy,
    // Device that recorded the pickup (e.g. `flow-pickup-table`, or this
    // Hub for a pickup completed by hand); sent through order sync.
    String? pickedUpBy,
    // Dine-in or takeout, from the kiosk / POS order (see OrderTypeMapper).
    // Takeout when the order doesn't say, and for a value an older or newer
    // Hub doesn't know (leader/update, saved snapshots).
    // ignore: invalid_annotation_target
    @JsonKey(unknownEnumValue: OrderType.takeout)
    @Default(OrderType.takeout) OrderType orderType,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);

  /// Whether the order was cancelled at the POS.
  bool get isCancelled => cancelledAt != null;

  // Every order goes to the pickup table now, dine-in included.
  // /// Whether a finished drink goes to the pickup table (ORDER_READY).
  // /// A dine-in order is handed over by staff instead.
  // bool get usesPickupTable => orderType == OrderType.takeout;

  /// Whether nothing is left to do for the order: cancelled, or every item
  /// picked up (the DONE tab).
  bool get isFinished =>
      isCancelled ||
      (items.isNotEmpty &&
          items.every((SubItem i) => i.status == OrderStatus.pickedUp));

  /// The order number people see (FlowHub list, label, pickup table, board):
  /// the POS [displayNo] (e.g. `8-001`), else [orderNo] (kiosk). It can repeat
  /// (8-999 → 8-001), so it is never the key: [orderNo] stays the unique
  /// key, and a number coming back from a device is resolved by
  /// FlowHubCubit._orderByDisplayNumber.
  String get displayNumber => displayNo.isNotEmpty ? displayNo : orderNo;

  /// The Flow Cloud orderNo of a POS order (sent back as `rawOrderNo` in
  /// order sync); null for kiosk orders, which have no [displayNo].
  String? get rawOrderNo => displayNo.isNotEmpty ? orderNo : null;

  /// POS orders show their customer-facing [displayNo]; kiosk orders, which
  /// have none, show [orderNo].
  String get displayName => (nickname != null && nickname!.isNotEmpty)
      ? nickname!
      : 'NO.${displayNo.isNotEmpty ? displayNo : orderNo}';

  /// Item indexes printed together on one label: each drink alone, food
  /// two at a time in list order (one bag holds two), an odd last food
  /// alone. A label is identified by its group's first index.
  List<List<int>> get labelGroups {
    final List<List<int>> groups = <List<int>>[];
    int? openFood;
    for (int i = 0; i < items.length; i++) {
      if (!items[i].isFood) {
        groups.add(<int>[i]);
      } else if (openFood == null) {
        openFood = groups.length;
        groups.add(<int>[i]);
      } else {
        groups[openFood].add(i);
        openFood = null;
      }
    }
    return groups;
  }

  /// The label group [index] is in (just [index] for a drink).
  List<int> labelGroupOf(int index) => labelGroups.firstWhere(
        (List<int> group) => group.contains(index),
        orElse: () => <int>[index],
      );

  int get totalCups {
    final count = drinkCount + foodCount + bottleCount;
    return count > 0 ? count : items.length;
  }

  /// Order-level gauge value for display boards — the average of every
  /// item's own estimated-time/real-telemetry progress (see SubItem's
  /// phase-tracking fields), so it naturally reaches exactly 1.0 only once
  /// every item is individually confirmed complete.
  double get aggregateProgress => items.isEmpty
      ? 0.0
      : items.map((i) => i.progress).reduce((a, b) => a + b) / items.length;
}
