import 'package:flowhub/data/mappers/sod_eod_signal_parser.dart';
import 'package:flowhub/domain/entities/sod_eod/sod_eod_day.dart';
import 'package:flowhub/domain/entities/sod_eod/sod_eod_rules.dart';
import 'package:flowhub/domain/entities/sod_eod/sod_eod_signal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SodEodRules', () {
    test('an order before 05:00 belongs to the day before', () {
      expect(SodEodRules.dateOf(DateTime(2026, 12, 22, 4, 59)), '2026-12-21');
      expect(SodEodRules.dateOf(DateTime(2026, 12, 22, 5)), '2026-12-22');
      expect(SodEodRules.dateOf(DateTime(2027, 1, 1, 2)), '2026-12-31');
    });

    test('normalizes both Smaregi sumDate formats', () {
      expect(SodEodRules.normalizeDate('2026/12/21'), '2026-12-21');
      expect(SodEodRules.normalizeDate('2026-12-21'), '2026-12-21');
      expect(SodEodRules.normalizeDate('2026-1-5'), '2026-01-05');
      expect(
        SodEodRules.normalizeDate('2026-12-21T03:00:00+09:00'),
        '2026-12-21',
      );
      expect(SodEodRules.normalizeDate('21/12/2026'), isNull);
      expect(SodEodRules.normalizeDate(null), isNull);
      expect(SodEodRules.normalizeDate('2026-13-01'), isNull);
    });

    test('a new day never reuses a closed date', () {
      final SodEodDay closed = SodEodDay(
        date: '2026-12-23',
        openedAt: DateTime(2026, 12, 23, 9),
        closedAt: DateTime(2026, 12, 23, 22),
      );
      // Reopened the same calendar day after the EOD: the next date.
      expect(
        SodEodRules.dateForNewDay(DateTime(2026, 12, 23, 23), closed),
        '2026-12-24',
      );
      expect(
        SodEodRules.dateForNewDay(DateTime(2026, 12, 24, 9), closed),
        '2026-12-24',
      );
      expect(
        SodEodRules.dateForNewDay(DateTime(2026, 12, 24, 9), null),
        '2026-12-24',
      );
    });

    test('an open day is left over once a later day starts at 05:00', () {
      final SodEodDay open = SodEodDay(
        date: '2026-12-22',
        openedAt: DateTime(2026, 12, 22, 9),
      );
      expect(SodEodRules.isLeftOver(open, DateTime(2026, 12, 23, 4)), isFalse);
      expect(SodEodRules.isLeftOver(open, DateTime(2026, 12, 23, 5)), isTrue);
    });

    test('an EOD closes the open day only for its date or later', () {
      final SodEodDay open = SodEodDay(
        date: '2026-12-22',
        openedAt: DateTime(2026, 12, 22, 9),
      );
      expect(SodEodRules.eodCloses(open, '2026-12-22'), isTrue);
      expect(SodEodRules.eodCloses(open, '2026-12-23'), isTrue);
      expect(SodEodRules.eodCloses(open, null), isTrue);
      // A late EOD of the day before (already closed automatically).
      expect(SodEodRules.eodCloses(open, '2026-12-21'), isFalse);
    });
  });

  group('SodEodDay', () {
    final SodEodDay closed = SodEodDay(
      date: '2026-12-22',
      openedAt: DateTime(2026, 12, 22, 9),
      openedBy: SodEodTrigger.signal,
    ).close(
      at: DateTime(2026, 12, 22, 22),
      by: SodEodTrigger.auto,
      summary: const EodSummary(finishedOrders: 10, openOrders: 2),
      openOrderNos: const <String>['A1', 'A2'],
    );

    test('awaits a choice while orders were in progress', () {
      expect(closed.isOpen, isFalse);
      expect(closed.autoClosed, isTrue);
      expect(closed.awaitsDecision, isTrue);
      final SodEodDay decided =
          closed.decide(EodOpenOrdersAction.dump, DateTime(2026, 12, 22, 23));
      expect(decided.awaitsDecision, isFalse);
      expect(decided.openOrdersAction, EodOpenOrdersAction.dump);
    });

    test('no choice when nothing was in progress', () {
      final SodEodDay day = SodEodDay(
        date: '2026-12-22',
        openedAt: DateTime(2026, 12, 22, 9),
      ).close(
        at: DateTime(2026, 12, 22, 22),
        by: SodEodTrigger.signal,
        summary: const EodSummary(),
        openOrderNos: const <String>[],
      );
      expect(day.awaitsDecision, isFalse);
    });

    test('device check and unsynced count survive the round trip', () {
      final SodEodDay day = SodEodDay(
        date: '2026-12-22',
        openedAt: DateTime(2026, 12, 22, 9),
      ).withDevices(<SodDeviceCheck>[
        SodDeviceCheck(
          device: 'flow-pickup-table',
          online: true,
          lastSeenAt: DateTime(2026, 12, 22, 9),
        ),
        const SodDeviceCheck(device: 'label-printer', online: false),
      ]).close(
        at: DateTime(2026, 12, 22, 22),
        by: SodEodTrigger.signal,
        summary: const EodSummary(finishedOrders: 3).withUnsyncedOrders(1),
        openOrderNos: const <String>[],
      );
      final SodEodDay read = SodEodDay.fromJson(day.toJson());
      expect(read.devices.length, 2);
      expect(read.devices.first.online, isTrue);
      expect(read.devices.last.lastSeenAt, isNull);
      expect(read.summary!.unsyncedOrders, 1);
      expect(read.summary!.finishedOrders, 3);
    });

    test('record JSON round trip', () {
      final SodEodRecord read = SodEodRecord.fromJson(
        SodEodRecord(current: closed, awaitingDecision: closed).toJson(),
      );
      expect(read.current!.date, '2026-12-22');
      expect(read.current!.openedBy, SodEodTrigger.signal);
      expect(read.awaitingDecision!.openOrderNos, <String>['A1', 'A2']);
      expect(read.awaitingDecision!.summary!.toJson(), closed.summary!.toJson());
      expect(SodEodRecord.fromJson(const <String, dynamic>{}).current, isNull);
    });
  });

  group('SodEodSignalParser', () {
    test('reads an SOD', () {
      final SodEodSignal s = SodEodSignalParser.parse(
        <String, dynamic>{'messageType': 'sod', 'date': '2026/12/22'},
      );
      expect(s.opensDay, isTrue);
      expect(s.closesDay, isFalse);
      expect(s.date, '2026-12-22');
    });

    test('reads the raw Smaregi closing webhook as EOD', () {
      final SodEodSignal s = SodEodSignalParser.parse(
        <String, dynamic>{
          'action': 'executed',
          'ids': <Map<String, dynamic>>[
            <String, dynamic>{'sumDate': '2026-12-21', 'storeId': '1'},
            <String, dynamic>{'sumDate': '2026/12/22', 'storeId': '1'},
          ],
        },
      );
      expect(s.closesDay, isTrue);
      expect(s.date, '2026-12-22');
    });

    test('a canceled closing does nothing', () {
      final SodEodSignal s = SodEodSignalParser.parse(
        <String, dynamic>{'messageType': 'EOD', 'action': 'canceled'},
      );
      expect(s.closesDay, isFalse);
      expect(s.opensDay, isFalse);
    });
  });
}
