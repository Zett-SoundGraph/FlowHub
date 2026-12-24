import 'package:flowhub/data/mappers/order_sync_mapper.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/enums/index.dart';
import 'package:flowhub/presentation/enums/order_tab.dart';
import 'package:flutter_test/flutter_test.dart';

SubItem _doneCup() => SubItem.initial('Americano').copyWith(
      status: OrderStatus.pickedUp,
      skuNo: 'BVSG0001',
      progress: 1.0,
    );

void main() {
  group('DUMP cup sync', () {
    test('a dumped cup sends the DUMP fields and stays DONE', () {
      final SubItem cup = _doneCup().copyWith(
        dumpedAt: DateTime(2026, 12, 22, 10),
        dumpedBy: 'flowhub-01',
        dumpReason: DumpReason.other.code,
        dumpNote: 'Spilled',
        dumpStaff: 'Kim',
      );
      final Map<String, dynamic> json = cup.toSyncItem(1);
      expect(json['status'], 'DONE');
      expect(json['dumped'], true);
      expect(json['dumpedAt'], isNotNull);
      expect(json['dumpedBy'], 'flowhub-01');
      expect(json['dumpReason'], 'OTHER');
      expect(json['dumpNote'], 'Spilled');
      expect(json['dumpStaff'], 'Kim');
    });

    test('a DUMP order sends dumped / dumpedAt; its cups stay DONE', () {
      final Order order = Order(
        orderNo: 'A1',
        dumpDueAt: DateTime(2026, 12, 22, 11),
        dumpedAt: DateTime(2026, 12, 22, 11, 20),
        items: <SubItem>[_doneCup(), _doneCup()],
      );
      final Map<String, dynamic> json =
          order.toSyncOrder(orderedAt: '2026-12-22T10:00:00.000+09:00');
      expect(json['dumped'], true);
      expect(json['dumpedAt'], startsWith('2026-12-22T11:20'));
      expect(json['dumpDueAt'], startsWith('2026-12-22T11:00'));
      for (final Object? item in json['items'] as List<Object?>) {
        expect((item! as Map<String, dynamic>).containsKey('dumped'), isFalse);
      }
      final Map<String, dynamic> plain = Order(
        orderNo: 'A2',
        items: <SubItem>[_doneCup()],
      ).toSyncOrder(orderedAt: '2026-12-22T10:00:00.000+09:00');
      expect(plain.containsKey('dumped'), isFalse);
      expect(plain.containsKey('dumpDueAt'), isFalse);
    });

    test('a cup that was not dumped sends no DUMP fields', () {
      final Map<String, dynamic> json = _doneCup().toSyncItem(1);
      expect(json.containsKey('dumped'), isFalse);
      expect(json.containsKey('dumpedAt'), isFalse);
      expect(json.containsKey('dumpReason'), isFalse);
    });

    test('a DUMP cup is still in the DONE tab, and so is its order', () {
      final Order order = Order(
        orderNo: 'A1',
        items: <SubItem>[
          _doneCup().copyWith(dumpedAt: DateTime(2026, 12, 22)),
          _doneCup(),
        ],
      );
      expect(order.items.first.tab, OrderTab.done);
      expect(order.currentTab, OrderTab.done);
      expect(order.items.first.isDumped, isTrue);
      expect(order.items.first.hasDumpReason, isFalse);
    });
  });

  group('StoreOperationSettings', () {
    test('defaults to 60 minutes and no staff', () {
      const StoreOperationSettings settings = StoreOperationSettings();
      expect(settings.dumpAfter, const Duration(minutes: 60));
      expect(settings.staff, isEmpty);
    });

    test('round-trips through JSON and keeps the DUMP time in range', () {
      final StoreOperationSettings saved = StoreOperationSettings.fromJson(
        const StoreOperationSettings(
          staff: <Staff>[Staff(id: '1', name: 'Kim')],
          dumpAfterMinutes: 30,
        ).toJson(),
      );
      expect(saved.staff, const <Staff>[Staff(id: '1', name: 'Kim')]);
      expect(saved.dumpAfterMinutes, 30);
      expect(
        StoreOperationSettings.fromJson(<String, dynamic>{
          'dumpAfterMinutes': 1,
        }).dumpAfterMinutes,
        StoreOperationSettings.minDumpAfterMinutes,
      );
    });

    test('drops staff entries without an id or a name', () {
      final StoreOperationSettings settings =
          StoreOperationSettings.fromJson(<String, dynamic>{
        'staff': <Object?>[
          <String, dynamic>{'id': '1', 'name': 'Kim'},
          <String, dynamic>{'id': '', 'name': 'NoId'},
          <String, dynamic>{'id': '3', 'name': ''},
          'bad',
        ],
      });
      expect(settings.staff.map((Staff s) => s.name), <String>['Kim']);
    });
  });

  test('DumpReason.fromCode', () {
    expect(DumpReason.fromCode('OTHER'), DumpReason.other);
    expect(DumpReason.fromCode('NOPE'), isNull);
    expect(DumpReason.fromCode(null), isNull);
  });
}
