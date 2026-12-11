import 'dart:convert';

import 'package:flowhub/data/mappers/sync_payload_mapper.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/enums/index.dart';
import 'package:flutter_test/flutter_test.dart';

Order _order(
  String no, {
  OrderStatus status = OrderStatus.pending,
  DateTime? enteredAt,
  int items = 1,
}) {
  final DateTime t = DateTime(2026, 11, 30, 12);
  return Order(
    orderNo: no,
    rawOrderId: no,
    language: 'ko',
    drinkCount: items,
    receivedAt: t,
    stateEnteredAt: enteredAt ?? t,
    totalAmount: 500,
    pickedUpBy: status == OrderStatus.pickedUp ? 'pickup-table' : null,
    items: <SubItem>[
      for (int i = 0; i < items; i++)
        SubItem.initial('Americano').copyWith(
          status: status,
          skuNo: 'BVSG0001',
          temp: 'ICED',
          size: 'md',
          progress: status == OrderStatus.pending ? 0.0 : 1.0,
          ledColorHex: '#FF7F00',
          selectedOptions: const <SelectedOption>[
            SelectedOption(optionNo: 'OP.11', quantity: 2),
          ],
          logs: <String>['a', 'b', 'c', 'd', 'e', 'f', 'g'],
          brewStartedAt: t,
          brewStartedBy: 'flowhub-leader',
        ),
    ],
  );
}

LeaderUpdateMessage _message(List<Order> orders) =>
    LeaderUpdateMessage(eventId: 'e', version: 1, orders: orders);

List<Order> _ordersOf(String payload) =>
    LeaderUpdateMessage.fromJson(jsonDecode(payload) as Map<String, dynamic>)
        .orders;

void main() {
  group('orderJson', () {
    test('sends every field, the same as the original leader/update', () {
      final Order o = _order('K0001', status: OrderStatus.ready);
      expect(
        jsonEncode(SyncPayloadMapper.orderJson(o)),
        jsonEncode(o.toJson()),
      );
    });

    test('keeps the brew times and the leader fields', () {
      final Map<String, dynamic> json =
          SyncPayloadMapper.orderJson(_order('K0001'));
      expect(json['rawOrderId'], 'K0001');
      expect(json['totalAmount'], 500);
      final Map<String, dynamic> item =
          (json['items'] as List<dynamic>).single as Map<String, dynamic>;
      expect(item['brewStartedAt'], isNotNull);
      expect(item['brewStartedBy'], 'flowhub-leader');
      expect(item['logs'], hasLength(7));
    });

    test('a follower reads it back unchanged', () {
      final Order o = _order('K0001', status: OrderStatus.ready);
      final Order back = Order.fromJson(
        jsonDecode(jsonEncode(SyncPayloadMapper.orderJson(o)))
            as Map<String, dynamic>,
      );
      expect(back, o);
    });
  });

  group('leaderUpdatePayload', () {
    test('sends everything when it fits', () {
      final String? payload = SyncPayloadMapper.leaderUpdatePayload(
        _message(<Order>[
          _order('K0001'),
          _order('K0002', status: OrderStatus.pickedUp),
        ]),
      );
      expect(_ordersOf(payload!).map((Order o) => o.orderNo),
          <String>['K0001', 'K0002']);
    });

    test('keeps every unfinished order and the newest DONE ones', () {
      final DateTime t = DateTime(2026, 11, 30, 12);
      final List<Order> done = <Order>[
        for (int i = 0; i < 400; i++)
          _order('D${i.toString().padLeft(3, '0')}',
              status: OrderStatus.pickedUp,
              enteredAt: t.add(Duration(minutes: i))),
      ];
      int left = 0;
      final String? payload = SyncPayloadMapper.leaderUpdatePayload(
        _message(<Order>[_order('K0001'), _order('K0002'), ...done]),
        onTrimmed: (int l, int total) => left = l,
      );
      expect(utf8.encode(payload!).length,
          lessThanOrEqualTo(SyncPayloadMapper.maxPayloadBytes));
      final List<String> sent =
          _ordersOf(payload).map((Order o) => o.orderNo).toList();
      expect(sent.take(2), <String>['K0001', 'K0002']);
      final List<String> sentDone = sent.skip(2).toList();
      expect(sentDone, isNotEmpty);
      // Newest first: D399, D398, ...
      expect(sentDone.first, 'D399');
      expect(left, greaterThan(0));
      expect(left, 400 - sentDone.length);
    });

    test('is null when the unfinished orders alone do not fit', () {
      final String? payload = SyncPayloadMapper.leaderUpdatePayload(
        _message(<Order>[
          for (int i = 0; i < 200; i++) _order('K$i', items: 3),
        ]),
      );
      expect(payload, isNull);
    });
  });

  group('doneOrdersPayloads', () {
    List<DoneOrdersMessage> parse(List<String> payloads) => <DoneOrdersMessage>[
      for (final String p in payloads)
        DoneOrdersMessage.fromJson(jsonDecode(p) as Map<String, dynamic>),
    ];

    test('an empty list is still one part (clears a follower)', () {
      final List<DoneOrdersMessage> parts = parse(
        SyncPayloadMapper.doneOrdersPayloads(
          mode: DoneOrdersMessage.resync,
          batchId: 'b1',
          orders: const <Order>[],
        ),
      );
      expect(parts, hasLength(1));
      expect(parts.single.parts, 1);
      expect(parts.single.orders, isEmpty);
    });

    test('splits many orders into parts that each fit, none lost', () {
      final List<Order> done = <Order>[
        for (int i = 0; i < 300; i++)
          _order('D$i', status: OrderStatus.pickedUp),
      ];
      final List<String> payloads = SyncPayloadMapper.doneOrdersPayloads(
        mode: DoneOrdersMessage.resync,
        batchId: 'b2',
        orders: done,
      );
      expect(payloads.length, greaterThan(1));
      for (final String p in payloads) {
        expect(utf8.encode(p).length,
            lessThanOrEqualTo(SyncPayloadMapper.maxPayloadBytes));
      }
      final List<DoneOrdersMessage> parts = parse(payloads);
      expect(parts.map((DoneOrdersMessage m) => m.part),
          List<int>.generate(parts.length, (int i) => i + 1));
      expect(parts.every((DoneOrdersMessage m) => m.parts == parts.length),
          isTrue);
      expect(
        parts.expand((DoneOrdersMessage m) => m.orders).map((Order o) => o.orderNo),
        done.map((Order o) => o.orderNo),
      );
    });
  });

  group('DoneSyncKeys', () {
    test('digest ignores order and is empty for none', () {
      expect(DoneSyncKeys.digestOf(<String>[]), '');
      expect(DoneSyncKeys.digestOf(<String>['a', 'b']),
          DoneSyncKeys.digestOf(<String>['b', 'a']));
      expect(DoneSyncKeys.digestOf(<String>['a', 'b']),
          isNot(DoneSyncKeys.digestOf(<String>['a', 'c'])));
    });

    test('same order number on another day is another key', () {
      final Order a = Order(orderNo: 'K0001', receivedAt: DateTime(2026, 11, 29));
      final Order b = Order(orderNo: 'K0001', receivedAt: DateTime(2026, 11, 30));
      expect(DoneSyncKeys.keyOf(a), isNot(DoneSyncKeys.keyOf(b)));
    });
  });
}
