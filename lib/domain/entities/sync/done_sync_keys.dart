import 'package:flowhub/domain/entities/order/order.dart';

/// Keys the leader and followers compare their DONE lists by (see
/// DoneOrdersMessage). Interim follower-sync scheme.
class DoneSyncKeys {
  const DoneSyncKeys._();

  /// One order: its number plus when it was received, since order numbers
  /// restart every day.
  static String keyOf(Order order) =>
      '${order.orderNo}@${order.receivedAt?.millisecondsSinceEpoch ?? 0}';

  /// FNV-1a (32-bit) over the sorted [keys], as 8 hex digits; '' for none,
  /// so a leader that sends no digest matches an empty list.
  static String digestOf(Iterable<String> keys) {
    final List<String> sorted = keys.toList()..sort();
    if (sorted.isEmpty) return '';
    int hash = 0x811c9dc5;
    for (final int unit in sorted.join('\n').codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
