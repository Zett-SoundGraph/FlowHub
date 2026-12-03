import 'dart:convert';

import 'package:flowhub/domain/entities/index.dart';

/// Shapes the retained `leader/update` and `board/update` payloads and the
/// `leader/done` parts so they fit the local broker's message limit.
///
/// The Message Hub broker drops the connection on any packet over its
/// limit (256 KB by default from MessageHub 0.14, 8,092 bytes before; set
/// in its admin page between 8 KB and 10 MB), and a dropped connection also
/// stops the board and kiosk updates sent over it:
/// 1. Each order is sent with every field, exactly as before the DONE split
///    (see [orderJson]) — Flow Manager reads the brew times from it.
/// 2. Every unfinished order is sent; finished (DONE) orders fill the space
///    left, newest first.
/// 3. A payload that still does not fit is not sent at all.
class SyncPayloadMapper {
  const SyncPayloadMapper._();

  /// The broker limit (MessageHub 0.14 default, 256 KB) minus the topic,
  /// packet ID and some headroom. Lower it if the broker's limit is set
  /// lower in its admin page.
  // static const int maxPayloadBytes = 7800; // MessageHub before 0.14 (8,092 bytes)
  static const int maxPayloadBytes = 250 * 1024;

  /// [order] as JSON with every field, the same as the original
  /// `leader/update` sent (`jsonEncode(message.toJson())`).
  static Map<String, dynamic> orderJson(Order order) =>
      jsonDecode(jsonEncode(order.toJson())) as Map<String, dynamic>;

  /// The `leader/update` payload for [message], or null when even the
  /// unfinished orders alone do not fit.
  /// 1. Every unfinished order, then finished ones newest first (by
  ///    stateEnteredAt) while the payload stays under [maxPayloadBytes].
  /// 2. [onTrimmed] reports how many finished orders were left out.
  static String? leaderUpdatePayload(
    LeaderUpdateMessage message, {
    void Function(int left, int total)? onTrimmed,
  }) {
    final Map<String, dynamic> base = message.toJson()..remove('orders');
    final List<Map<String, dynamic>> required = <Map<String, dynamic>>[
      for (final Order o in message.orders)
        if (!o.isFinished) orderJson(o),
    ];
    final List<Order> finished = message.orders
        .where((Order o) => o.isFinished)
        .toList()
      ..sort((Order a, Order b) => _enteredAt(b).compareTo(_enteredAt(a)));

    int size = _bytes(<String, dynamic>{...base, 'orders': required});
    if (size > maxPayloadBytes) return null;
    final List<Map<String, dynamic>> orders = <Map<String, dynamic>>[
      ...required,
    ];
    int kept = 0;
    for (final Order o in finished) {
      final Map<String, dynamic> json = orderJson(o);
      // +1 for the separating comma.
      final int add = utf8.encode(jsonEncode(json)).length + 1;
      if (size + add > maxPayloadBytes) break;
      orders.add(json);
      size += add;
      kept++;
    }
    if (kept < finished.length) {
      onTrimmed?.call(finished.length - kept, finished.length);
    }
    return jsonEncode(<String, dynamic>{...base, 'orders': orders});
  }

  /// `leader/done` payloads for [orders]: as many orders per part
  /// as fit under [maxPayloadBytes], numbered part/parts under [batchId].
  /// Always at least one part, so an empty resync still clears a
  /// follower's list. An order too large for a part on its own is left out
  /// and reported to [onTooLarge].
  static List<String> doneOrdersPayloads({
    required String mode,
    required String batchId,
    required List<Order> orders,
    void Function(String orderNo)? onTooLarge,
  }) {
    // Header with the widest part numbers it can get, plus headroom.
    final int header = _bytes(<String, dynamic>{
          'mode': mode,
          'batchId': batchId,
          'part': 99999,
          'parts': 99999,
          'orders': <Object>[],
        }) +
        16;
    final List<List<Map<String, dynamic>>> chunks =
        <List<Map<String, dynamic>>>[<Map<String, dynamic>>[]];
    int size = header;
    for (final Order o in orders) {
      final Map<String, dynamic> json = orderJson(o);
      final int add = utf8.encode(jsonEncode(json)).length + 1;
      if (header + add > maxPayloadBytes) {
        onTooLarge?.call(o.orderNo);
        continue;
      }
      if (size + add > maxPayloadBytes) {
        chunks.add(<Map<String, dynamic>>[]);
        size = header;
      }
      chunks.last.add(json);
      size += add;
    }
    return <String>[
      for (int i = 0; i < chunks.length; i++)
        jsonEncode(<String, dynamic>{
          'mode': mode,
          'batchId': batchId,
          'part': i + 1,
          'parts': chunks.length,
          'orders': chunks[i],
        }),
    ];
  }

  /// The `board/update` payload for [message], or null when it does not fit.
  static String? boardUpdatePayload(BoardUpdateMessage message) {
    final String payload = jsonEncode(message.toJson());
    return utf8.encode(payload).length > maxPayloadBytes ? null : payload;
  }

  static DateTime _enteredAt(Order o) =>
      o.stateEnteredAt ?? o.receivedAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  static int _bytes(Map<String, dynamic> json) =>
      utf8.encode(jsonEncode(json)).length;
}
