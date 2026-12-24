import 'dart:convert';

import 'package:flowhub/data/mappers/order_sync_mapper.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/enums/index.dart';
import 'package:flowhub/presentation/enums/order_tab.dart';
import 'package:flutter_test/flutter_test.dart';

SubItem _cup({OrderStatus status = OrderStatus.pickedUp}) =>
    SubItem.initial('Americano').copyWith(
      status: status,
      skuNo: 'BVSG0001',
      progress: 1.0,
      brewStartedAt: DateTime(2026, 12, 22, 9),
      brewCompletedAt: DateTime(2026, 12, 22, 9, 3),
    );

RecallRecord _round(DateTime at, {DateTime? completedAt}) => RecallRecord(
      recalledAt: at,
      recalledBy: 'flow-qr-reader-call01',
      method: RecallRecord.methodQr,
      fromStage: 'DONE',
      brewCompletedAt: completedAt,
    );

void main() {
  group('RECALL cup', () {
    test('a cup never recalled has no RECALL state', () {
      final SubItem cup = _cup();
      expect(cup.isRecalled, isFalse);
      expect(cup.isBeingRemade, isFalse);
      expect(cup.lastRecall, isNull);
    });

    test('an open round means the cup is being remade', () {
      final SubItem cup = _cup(status: OrderStatus.pending).copyWith(
        isExtracting: true,
        recalls: <RecallRecord>[_round(DateTime(2026, 12, 22, 10))],
      );
      expect(cup.isRecalled, isTrue);
      expect(cup.isBeingRemade, isTrue);
      expect(cup.tab, OrderTab.brew);
    });

    test('a closed round keeps the RECALL but is no longer remade', () {
      final SubItem cup = _cup().copyWith(
        recalls: <RecallRecord>[
          _round(
            DateTime(2026, 12, 22, 10),
            completedAt: DateTime(2026, 12, 22, 10, 4),
          ),
        ],
      );
      expect(cup.isRecalled, isTrue);
      expect(cup.isBeingRemade, isFalse);
    });

    test('the rounds survive JSON (leader/update, saved orders)', () {
      final SubItem cup = _cup().copyWith(
        recalls: <RecallRecord>[
          _round(
            DateTime(2026, 12, 22, 10),
            completedAt: DateTime(2026, 12, 22, 10, 4),
          ).copyWith(reason: RecallReason.other.code, note: 'Ice', staff: 'Kim'),
          _round(DateTime(2026, 12, 22, 11)),
        ],
      );
      final SubItem back = SubItem.fromJson(
        jsonDecode(jsonEncode(cup.toJson())) as Map<String, dynamic>,
      );
      expect(back, cup);
    });
  });

  group('RECALL order', () {
    test('the earliest open RECALL orders BREW; none when all are closed', () {
      final Order order = Order(
        orderNo: 'K0001',
        items: <SubItem>[
          _cup().copyWith(
            status: OrderStatus.pending,
            isExtracting: true,
            recalls: <RecallRecord>[_round(DateTime(2026, 12, 22, 10, 5))],
          ),
          _cup().copyWith(
            status: OrderStatus.pending,
            isExtracting: true,
            recalls: <RecallRecord>[_round(DateTime(2026, 12, 22, 10, 1))],
          ),
          _cup(),
        ],
      );
      expect(order.hasCupBeingRemade, isTrue);
      expect(order.firstOpenRecallAt, DateTime(2026, 12, 22, 10, 1));
      expect(order.currentTab, OrderTab.brew);

      final Order closed = order.copyWith(items: <SubItem>[_cup()]);
      expect(closed.hasCupBeingRemade, isFalse);
      expect(closed.firstOpenRecallAt, isNull);
    });
  });

  group('RECALL sync', () {
    test('a recalled cup sends every round; first making times stay', () {
      final SubItem cup = _cup().copyWith(
        recalls: <RecallRecord>[
          _round(
            DateTime(2026, 12, 22, 10),
            completedAt: DateTime(2026, 12, 22, 10, 4),
          ).copyWith(reason: RecallReason.foreignObject.code, staff: 'Kim'),
          _round(DateTime(2026, 12, 22, 11)),
        ],
      );
      final Map<String, dynamic> json = cup.toSyncItem(1);
      expect(json['brewStartedAt'], isNotNull);
      expect(json['recallCount'], 2);
      expect(json['recalledAt'], isNotNull);
      final List<Map<String, dynamic>> rounds =
          (json['recalls'] as List<dynamic>).cast<Map<String, dynamic>>();
      expect(rounds.length, 2);
      expect(rounds[0]['round'], 1);
      expect(rounds[0]['method'], 'QR');
      expect(rounds[0]['fromStage'], 'DONE');
      expect(rounds[0]['reason'], 'FOREIGN_OBJECT');
      expect(rounds[0]['staff'], 'Kim');
      expect(rounds[0]['brewCompletedAt'], isNotNull);
      expect(rounds[1]['round'], 2);
      expect(rounds[1]['brewCompletedAt'], isNull);
      expect(rounds[1].containsKey('reason'), isFalse);
    });

    test('a cup never recalled sends no RECALL fields', () {
      final Map<String, dynamic> json = _cup().toSyncItem(1);
      expect(json.containsKey('recallCount'), isFalse);
      expect(json.containsKey('recalls'), isFalse);
    });

    test('scan progress alone is not sent', () {
      final Map<String, dynamic> json = _cup()
          .copyWith(recallScanCount: 2, recallScanAt: DateTime(2026, 12, 22))
          .toSyncItem(1);
      expect(json.containsKey('recallScanCount'), isFalse);
      expect(json.containsKey('recalls'), isFalse);
    });
  });

  group('RecallReason', () {
    test('fromCode finds each reason and rejects unknown codes', () {
      for (final RecallReason reason in RecallReason.values) {
        expect(RecallReason.fromCode(reason.code), reason);
      }
      expect(RecallReason.fromCode('NOPE'), isNull);
      expect(RecallReason.fromCode(null), isNull);
    });
  });
}
