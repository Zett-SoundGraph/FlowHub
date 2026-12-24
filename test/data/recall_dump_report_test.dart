import 'dart:async';
import 'dart:convert';

import 'package:flowhub/data/mappers/order_sync_mapper.dart';
import 'package:flowhub/data/models/mqtt_log/mqtt_log_row_raw.dart';
import 'package:flowhub/data/repositories/mqtt_log_recorder.dart';
import 'package:flowhub/data/sources/local/mqtt_log_local_data_source.dart';
import 'package:flowhub/data/sources/local/order_number_index.dart';
import 'package:flowhub/data/sources/remote/cloud_mqtt_data_source.dart';
import 'package:flowhub/data/sources/remote/mqtt_log_tap_data_source.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/enums/index.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Feedback from Flow Cloud on RECALL / DUMP reporting (2026-12-23).

class _FakeTap implements IMqttLogTapDataSource {
  @override
  Stream<MqttTapMessage> get messages => const Stream<MqttTapMessage>.empty();

  @override
  Future<void> start() async {}
}

class _FakeCloud implements ICloudMqttDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  Stream<CloudMqttMessage> get messages =>
      const Stream<CloudMqttMessage>.empty();

  @override
  Stream<CloudMqttMessage> get sent => const Stream<CloudMqttMessage>.empty();
}

MqttTapMessage _scan(String eventId) => (
      topic: 'beta/qr/complete',
      text: jsonEncode(<String, Object?>{
        'raw': 'N:0|smaregi-abc-36.01.01,pkey:0',
        'eventId': eventId,
      }),
      retained: false,
      receivedAt: DateTime(2026, 12, 23, 10),
    );

SubItem _doneCup() => SubItem.initial('Latte').copyWith(
      status: OrderStatus.pickedUp,
      skuNo: 'BVSG0002',
      progress: 1.0,
    );

void main() {
  sqfliteFfiInit();

  group('RECALL scans in the Flow Log', () {
    late MqttLogLocalDataSource buffer;
    late MqttLogRecorder recorder;

    setUp(() async {
      final Database db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 1,
          singleInstance: false,
          onCreate: (Database db, int _) =>
              MqttLogLocalDataSource.createSchema(db),
        ),
      );
      buffer = MqttLogLocalDataSource.withDatabase(() async => db);
      recorder = MqttLogRecorder(
        _FakeTap(),
        buffer,
        OrderNumberIndex(),
        _FakeCloud(),
      );
    });

    test('RECALL scans are filed as qr/recall with their progress; a real '
        'complete scan stays qr/complete', () async {
      recorder.resolveCompleteScan('r-1', recallScan: 1, recallScansNeeded: 3);
      recorder.resolveCompleteScan('r-3', recallScan: 3, recallScansNeeded: 3);
      recorder.resolveCompleteScan('c-1');
      await recorder.record(_scan('r-1'));
      await recorder.record(_scan('r-3'));
      await recorder.record(_scan('c-1'));
      final List<MqttLogRowRaw> rows = await buffer.pending(limit: 10);
      expect(rows.map((MqttLogRowRaw r) => r.topic), <String>[
        'beta/qr/recall',
        'beta/qr/recall',
        'beta/qr/complete',
      ]);
      final Map<String, dynamic> first =
          jsonDecode(rows[0].payloadJson) as Map<String, dynamic>;
      expect(first['recallScan'], 1);
      expect(first['recallScansNeeded'], 3);
      expect(first['recalled'], isFalse);
      final Map<String, dynamic> third =
          jsonDecode(rows[1].payloadJson) as Map<String, dynamic>;
      expect(third['recalled'], isTrue);
    });

    test('the verdict may come after the message', () async {
      final Future<void> recorded = recorder.record(_scan('r-2'));
      recorder.resolveCompleteScan('r-2', recallScan: 2, recallScansNeeded: 3);
      await recorded;
      final List<MqttLogRowRaw> rows = await buffer.pending(limit: 10);
      expect(rows.single.topic, 'beta/qr/recall');
    });
  });

  group('RECALL rounds in the order sync', () {
    test('a cancelled round is listed with cancelledAt but not counted; '
        'a round carries its own label peel', () {
      final SubItem cup = _doneCup().copyWith(
        recalls: <RecallRecord>[
          RecallRecord(
            recalledAt: DateTime(2026, 12, 23, 11),
            brewStartedAt: DateTime(2026, 12, 23, 11, 2),
            brewStartedBy: 'flowhub-leader',
            brewCompletedAt: DateTime(2026, 12, 23, 11, 5),
          ),
        ],
        cancelledRecalls: <RecallRecord>[
          RecallRecord(
            recalledAt: DateTime(2026, 12, 23, 10),
            cancelledAt: DateTime(2026, 12, 23, 10, 1),
          ),
        ],
      );
      final Map<String, dynamic> json = cup.toSyncItem(1);
      expect(json['recallCount'], 1);
      final List<Map<String, dynamic>> rounds =
          (json['recalls'] as List<dynamic>).cast<Map<String, dynamic>>();
      expect(rounds.length, 2);
      expect(rounds[0]['round'], 1);
      expect(rounds[0]['cancelledAt'], isNotNull);
      expect(rounds[1]['round'], 2);
      expect(rounds[1].containsKey('cancelledAt'), isFalse);
      expect(rounds[1]['brewStartedAt'], isNotNull);
      expect(rounds[1]['brewStartedBy'], 'flowhub-leader');
    });

    test('a cancelled round is not open', () {
      final RecallRecord round = RecallRecord(
        recalledAt: DateTime(2026, 12, 23, 10),
        cancelledAt: DateTime(2026, 12, 23, 10, 1),
      );
      expect(round.isOpen, isFalse);
    });
  });

  group('DUMP in the order sync', () {
    test('dumpPath and dumpedCupCount go with dumped / dumpedAt; dumpDueAt '
        'alone is not dumped', () {
      final Order due = Order(
        orderNo: 'K1001',
        items: <SubItem>[_doneCup()],
        dumpDueAt: DateTime(2026, 12, 23, 10),
      );
      final Map<String, dynamic> dueJson =
          due.toSyncOrder(orderedAt: '2026-12-23T09:00:00.000+09:00');
      expect(dueJson['dumpDueAt'], isNotNull);
      expect(dueJson.containsKey('dumped'), isFalse);
      expect(dueJson.containsKey('dumpPath'), isFalse);

      final Map<String, dynamic> json = due
          .copyWith(
            dumpedAt: DateTime(2026, 12, 23, 10, 5),
            dumpPath: Order.dumpPathAuto,
            dumpedCupCount: 1,
          )
          .toSyncOrder(orderedAt: '2026-12-23T09:00:00.000+09:00');
      expect(json['dumped'], isTrue);
      expect(json['dumpPath'], 'AUTO');
      expect(json['dumpedCupCount'], 1);
    });

    test('an EOD DUMP cup sends its stage', () {
      final Map<String, dynamic> json = _doneCup()
          .copyWith(
            dumpedAt: DateTime(2026, 12, 23, 23),
            dumpReason: 'EOD',
            dumpStage: 'NEW',
          )
          .toSyncItem(1);
      expect(json['dumpStage'], 'NEW');
    });

    test('a DUMP cup recalled later keeps its DUMP fields but is not DUMP '
        'as it stands', () {
      final SubItem dumped = _doneCup().copyWith(
        dumpedAt: DateTime(2026, 12, 23, 10),
        dumpReason: 'LATE_PICKUP',
      );
      expect(dumped.isDumpActive, isTrue);
      final SubItem remade = dumped.copyWith(
        status: OrderStatus.pending,
        recalls: <RecallRecord>[
          RecallRecord(recalledAt: DateTime(2026, 12, 23, 10, 30)),
        ],
      );
      expect(remade.isDumpActive, isFalse);
      final Map<String, dynamic> json = remade.toSyncItem(1);
      expect(json['dumped'], isTrue);
      expect(json['dumpReason'], 'LATE_PICKUP');
      expect(json['recallCount'], 1);

      final Order order = Order(
        orderNo: 'K1001',
        items: <SubItem>[remade],
        dumpedAt: DateTime(2026, 12, 23, 10),
        dumpDueAt: DateTime(2026, 12, 23, 9, 50),
        dumpPath: Order.dumpPathAuto,
      );
      expect(order.isDumped, isTrue);
      expect(order.isDumpActive, isFalse);
      expect(order.isDumpDueActive, isFalse);
    });
  });
}
