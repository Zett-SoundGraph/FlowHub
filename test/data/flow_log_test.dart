import 'dart:async';
import 'dart:convert';

import 'package:flowhub/data/mappers/mqtt_log_rule.dart';
import 'package:flowhub/data/models/mqtt_log/mqtt_log_row_raw.dart';
import 'package:flowhub/data/repositories/mqtt_log_recorder.dart';
import 'package:flowhub/data/repositories/mqtt_log_sync_sender.dart';
import 'package:flowhub/data/repositories/order_sync_sender.dart';
import 'package:flowhub/data/sources/local/mqtt_log_local_data_source.dart';
import 'package:flowhub/data/sources/local/order_number_index.dart';
import 'package:flowhub/data/sources/remote/cloud_mqtt_data_source.dart';
import 'package:flowhub/data/sources/remote/mqtt_log_tap_data_source.dart';
import 'package:flowhub/domain/entities/cloud/cloud_identity.dart';
import 'package:flowhub/domain/entities/flow_log/flow_log_rejection.dart';
import 'package:flowhub/domain/entities/order/order.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeMqtt implements ICloudMqttDataSource {
  final List<({String topic, Map<String, dynamic> payload})> published =
      <({String topic, Map<String, dynamic> payload})>[];
  final Set<String> subscribed = <String>{};

  @override
  CloudIdentity? identity = const CloudIdentity(storeId: 'S1', hubId: 'H1');

  @override
  bool isConnected = true;

  @override
  Stream<bool> get connectionStream => const Stream<bool>.empty();

  @override
  Stream<CloudIdentity> get identityStream =>
      const Stream<CloudIdentity>.empty();

  @override
  Stream<CloudMqttMessage> get messages =>
      const Stream<CloudMqttMessage>.empty();

  @override
  Stream<CloudMqttMessage> get sent => const Stream<CloudMqttMessage>.empty();

  @override
  Future<void> connect(CloudIdentity identity) async {}

  @override
  void subscribe(String topic) => subscribed.add(topic);

  @override
  // bool publish(String topic, Map<String, dynamic> payload) {
  bool publish(
    String topic,
    Map<String, dynamic> payload, {
    bool retain = false,
  }) {
    if (!isConnected) return false;
    published.add((topic: topic, payload: payload));
    return true;
  }

  List<Map<String, dynamic>> get batches => <Map<String, dynamic>>[
    for (final p in published) p.payload,
  ];
}

/// Only [hasUnsentOrders] is used by the log sender.
class _FakeOrders implements OrderSyncSender {
  bool unsent = false;

  @override
  bool get hasUnsentOrders => unsent;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTap implements IMqttLogTapDataSource {
  final StreamController<MqttTapMessage> controller =
      StreamController<MqttTapMessage>.broadcast();

  @override
  Stream<MqttTapMessage> get messages => controller.stream;

  @override
  Future<void> start() async {}
}

Future<Database> _memoryDb() => databaseFactoryFfi.openDatabase(
  inMemoryDatabasePath,
  options: OpenDatabaseOptions(
    version: 1,
    singleInstance: false,
    onCreate: (Database db, int _) => MqttLogLocalDataSource.createSchema(db),
  ),
);

MqttTapMessage _msg(
  String topic,
  Object? payload, {
  bool retained = false,
  DateTime? at,
}) => (
  topic: topic,
  text: payload is String ? payload : jsonEncode(payload),
  retained: retained,
  receivedAt: at ?? DateTime(2026, 11, 23, 10, 0, 0, 123),
);

MqttLogEntryRaw _entry(String topic, {DateTime? at}) {
  final DateTime time = at ?? DateTime(2026, 11, 23, 10);
  return MqttLogEntryRaw(
    recordedAt: time,
    timestamp: '2026-11-23T10:00:00.000+09:00',
    topic: topic,
    orderNo: null,
    eventId: null,
    payloadJson: '{"a":1}',
  );
}

void main() {
  sqfliteFfiInit();

  group('MqttLogRules', () {
    test('rules by topic; an unknown topic is ALL', () {
      expect(
        MqttLogRules.ruleFor('beta/system/heartbeat/flowhub-leader'),
        MqttLogRule.skip,
      );
      expect(
        MqttLogRules.ruleFor('beta/flowhub/leader/update'),
        MqttLogRule.strip,
      );
      expect(
        MqttLogRules.ruleFor('beta/flowhub/board/update'),
        MqttLogRule.onChange,
      );
      expect(
        MqttLogRules.ruleFor('beta/nudof/status/sys'),
        MqttLogRule.onChange,
      );
      expect(
        MqttLogRules.ruleFor('beta/flowhub/wled/caye01/status'),
        MqttLogRule.onChange,
      );
      expect(
        MqttLogRules.ruleFor('beta/system/event/log'),
        MqttLogRule.skip,
      );
      expect(MqttLogRules.ruleFor('beta/kiosk/order'), MqttLogRule.all);
      expect(MqttLogRules.ruleFor('beta/new/topic'), MqttLogRule.all);
    });

    test('strip drops every logs list', () {
      final Object? stripped = MqttLogRules.strip(<String, Object?>{
        'orders': <Object?>[
          <String, Object?>{
            'orderNo': 'K1',
            'items': <Object?>[
              <String, Object?>{
                'logs': <String>['a', 'b'],
                'seq': 1,
              },
            ],
          },
        ],
      });
      expect(jsonEncode(stripped), '{"orders":[{"orderNo":"K1","items":[{"seq":1}]}]}');
    });

    test('order number and eventId of a payload', () {
      expect(MqttLogRules.orderNoOf('t', <String, Object?>{'orderNo': 'K7'}), 'K7');
      expect(
        MqttLogRules.orderNoOf('t', <String, Object?>{
          'sync': 'move_tab',
          'params': <String, Object?>{'orderNo': 'K8'},
        }),
        'K8',
      );
      expect(
        MqttLogRules.orderNoOf('t', <String, Object?>{'orders': <Object?>[]}),
        isNull,
      );
      expect(MqttLogRules.orderNoOf('t', <String, Object?>{'orderNo': ''}), isNull);
      expect(
        MqttLogRules.eventIdOf(<String, Object?>{'eventId': 'e-1'}),
        'e-1',
      );
    });

    test('a scan gives the order number in its raw text', () {
      expect(
        MqttLogRules.orderNoOf('beta/qr/order', <String, Object?>{
          'raw': 'N:0|K0001.01.01,pkey:32',
        }),
        'K0001',
      );
      expect(
        MqttLogRules.orderNoOf('beta/qr/customer', <String, Object?>{
          'raw': 'K0001',
        }),
        'K0001',
      );
      expect(
        MqttLogRules.orderNoOf('beta/other', <String, Object?>{'raw': 'K1'}),
        isNull,
      );
    });

    test('Shelly power reports are not kept', () {
      expect(MqttLogRules.ruleFor('beta/nudof/status/switch:0'), MqttLogRule.skip);
      expect(MqttLogRules.ruleFor('beta/nudof/status/sys'), MqttLogRule.onChange);
      expect(
        MqttLogRules.isSkippedPayload('beta/nudof/events/rpc', <String, Object?>{
          'method': 'NotifyStatus',
        }),
        isTrue,
      );
      expect(
        MqttLogRules.isSkippedPayload('beta/nudof/events/rpc', <String, Object?>{
          'method': 'NotifyEvent',
        }),
        isFalse,
      );
      expect(
        MqttLogRules.ruleFor('beta/flowhub/nudof/dispense'),
        MqttLogRule.all,
      );
    });

    test('a payload is a JSON value, never null', () {
      expect(MqttLogRules.decodePayload('true'), true);
      expect(MqttLogRules.decodePayload('not json'), 'not json');
      expect(MqttLogRules.decodePayload(''), '');
      expect(MqttLogRules.decodePayload('null'), 'null');
    });
  });

  group('MqttLogLocalDataSource', () {
    late Database db;
    late MqttLogLocalDataSource buffer;

    setUp(() async {
      db = await _memoryDb();
      buffer = MqttLogLocalDataSource.withDatabase(() async => db);
    });

    tearDown(() => db.close());

    test('seq counts up and is never reused after a delete', () async {
      expect(await buffer.append(_entry('t')), 1);
      expect(await buffer.append(_entry('t')), 2);
      await db.delete('mqtt_logs');
      expect(await buffer.append(_entry('t')), 3);
    });

    test('the stream epoch is created once and kept', () async {
      final String epoch = await buffer.streamEpoch();
      expect(epoch, hasLength(36));
      final MqttLogLocalDataSource again = MqttLogLocalDataSource.withDatabase(
        () async => db,
      );
      expect(await again.streamEpoch(), epoch);
    });

    test('pending → in flight → quarantined / deleted', () async {
      for (int i = 0; i < 4; i++) {
        await buffer.append(_entry('t'));
      }
      await buffer.markInFlight(1, 2, 'b1');
      expect((await buffer.pending(limit: 10)).map((r) => r.seq), <int>[3, 4]);
      final List<MqttLogRowRaw> flying = await buffer.inFlight();
      expect(flying.map((r) => r.batchId), <String?>['b1', 'b1']);
      // Only the in-flight rows of the named batch.
      expect(await buffer.quarantine(1, 4, 'other'), 0);
      expect(await buffer.deleteRange(1, 4, 'other'), 0);
      expect(await buffer.quarantine(1, 4, 'b1'), 2);
      expect(await buffer.inFlight(), isEmpty);
      expect(await buffer.deleteRange(1, 4, 'b1'), 0);
      expect((await buffer.pending(limit: 10)).map((r) => r.seq), <int>[3, 4]);
      await buffer.markInFlight(3, 4, 'b2');
      expect(await buffer.deleteRange(3, 4, 'b2'), 2);
    });

    test('rows recorded before the cutoff are deleted', () async {
      await buffer.append(_entry('t', at: DateTime(2026, 11, 10)));
      await buffer.append(_entry('t', at: DateTime(2026, 11, 11)));
      await buffer.append(_entry('t', at: DateTime(2026, 11, 20)));
      final MqttLogPruneResult result = await buffer.deleteRecordedBefore(
        DateTime(2026, 11, 16),
      );
      expect(result.count, 2);
      expect(result.firstSeq, 1);
      expect(result.lastSeq, 2);
      expect((await buffer.pending(limit: 10)).single.seq, 3);
    });
  });

  group('MqttLogRecorder', () {
    late Database db;
    late MqttLogLocalDataSource buffer;
    late MqttLogRecorder recorder;
    late OrderNumberIndex orderNumbers;

    setUp(() async {
      db = await _memoryDb();
      buffer = MqttLogLocalDataSource.withDatabase(() async => db);
      // recorder = MqttLogRecorder(_FakeTap(), buffer);
      orderNumbers = OrderNumberIndex();
      // recorder = MqttLogRecorder(_FakeTap(), buffer, orderNumbers);
      recorder =
          MqttLogRecorder(_FakeTap(), buffer, orderNumbers, _FakeMqtt());
    });

    test('a POS order from the cloud and its ack are filed under its '
        'display number', () async {
      await recorder.recordCloud((
        topic: 'flow/hub/S1/H1/pos-order',
        json: <String, dynamic>{
          'messageType': 'NEW',
          'messageId': 'm-1',
          'order': <String, dynamic>{
            'orderNo': 'smaregi-abc-37',
            'displayNo': 'K-023',
            'receiptNo': '7978175220002',
          },
        },
      ));
      await recorder.recordCloud((
        topic: 'flow/hub/S1/H1/pos-order-ack',
        json: <String, dynamic>{
          'messageId': 'm-1',
          'orderNo': 'smaregi-abc-37',
          'status': 'ACCEPTED',
        },
      ));
      await recorder.record(_msg('beta/qr/customer', <String, Object?>{
        'raw': '7978175220002',
      }));
      final List<MqttLogRowRaw> rows = await buffer.pending(limit: 10);
      expect(rows.map((MqttLogRowRaw r) => r.topic), <String>[
        'flow/hub/S1/H1/pos-order',
        'flow/hub/S1/H1/pos-order-ack',
        'beta/qr/customer',
      ]);
      expect(rows.map((MqttLogRowRaw r) => r.orderNo),
          <String>['K-023', 'K-023', 'K-023']);
    });

    test('other cloud traffic is not recorded', () async {
      await recorder.recordCloud((
        topic: 'flow/hub/S1/H1/log',
        json: <String, dynamic>{'rows': <Object>[]},
      ));
      await recorder.recordCloud((
        topic: 'flow/hub/S1/H1/orders',
        json: <String, dynamic>{'orderNo': 'smaregi-abc-37'},
      ));
      expect(await buffer.pending(limit: 10), isEmpty);
    });

    test('every number of a POS order is filed under its display number',
        () async {
      orderNumbers.update(<Order>[
        const Order(
          orderNo: 'smaregi-abc-36',
          displayNo: 'K-013',
          receiptNo: '7978175220001',
        ),
      ]);
      await recorder.record(_msg('beta/qr/complete', <String, Object?>{
        'raw': 'N:0|smaregi-abc-36.01.01,pkey:0',
      }));
      await recorder.record(_msg('beta/flowhub/pickuptable', <String, Object?>{
        'type': 'ORDER_READY',
        'orderNo': 'K-013',
      }));
      await recorder.record(_msg('beta/qr/customer', <String, Object?>{
        'raw': '7978175220001',
      }));
      await recorder.record(_msg('beta/flowhub/nudof/dispense', <String, Object?>{
        'orderNo': 'smaregi-abc-36',
      }));
      final List<MqttLogRowRaw> rows = await buffer.pending(limit: 10);
      expect(rows.map((MqttLogRowRaw r) => r.orderNo),
          <String>['K-013', 'K-013', 'K-013', 'K-013']);
    });

    test('an unknown order keeps the number the message carries', () async {
      await recorder.record(_msg('beta/pickuptable/pickup', <String, Object?>{
        'orderNo': 'K-999',
      }));
      expect((await buffer.pending(limit: 10)).single.orderNo, 'K-999');
    });

    tearDown(() => db.close());

    test('retained and heartbeat messages are not kept', () async {
      await recorder.record(
        _msg('beta/kiosk/order', <String, Object?>{'orderNo': 'K1'},
            retained: true),
      );
      await recorder.record(
        _msg('beta/system/heartbeat/kiosk', <String, Object?>{'status': 'on'}),
      );
      expect(await buffer.pending(limit: 10), isEmpty);
    });

    test('ALL keeps every message with its order and event IDs', () async {
      final Map<String, Object?> order = <String, Object?>{
        'orderNo': 'K1',
        'eventId': 'e-1',
      };
      await recorder.record(_msg('beta/kiosk/order', order));
      await recorder.record(_msg('beta/kiosk/order', order));
      final List<MqttLogRowRaw> rows = await buffer.pending(limit: 10);
      expect(rows, hasLength(2));
      expect(rows.first.orderNo, 'K1');
      expect(rows.first.eventId, 'e-1');
      expect(rows.first.timestamp, '2026-11-23T10:00:00.123+09:00');
      expect(jsonDecode(rows.first.payloadJson), order);
    });

    test('ON_CHANGE keeps a message only when it changed', () async {
      Map<String, Object?> board(int version, int cups) => <String, Object?>{
        'version': version,
        'eventId': 'e-$version',
        'orders': <Object?>[
          <String, Object?>{'orderNo': 'K1', 'totalCups': cups},
        ],
      };
      await recorder.record(_msg('beta/flowhub/board/update', board(1, 1)));
      await recorder.record(_msg('beta/flowhub/board/update', board(2, 1)));
      await recorder.record(_msg('beta/flowhub/board/update', board(3, 2)));
      final List<MqttLogRowRaw> rows = await buffer.pending(limit: 10);
      expect(rows, hasLength(2));
      expect(rows.every((r) => r.orderNo == null), isTrue);
    });

    test('STRIP drops the logs and skips a repeat', () async {
      Map<String, Object?> snapshot(List<String> logs) => <String, Object?>{
        'orders': <Object?>[
          <String, Object?>{
            'orderNo': 'K1',
            'items': <Object?>[
              <String, Object?>{'logs': logs, 'progress': 0.5},
            ],
          },
        ],
      };
      await recorder.record(
        _msg('beta/flowhub/leader/update', snapshot(<String>['a'])),
      );
      await recorder.record(
        _msg('beta/flowhub/leader/update', snapshot(<String>['a', 'b'])),
      );
      final List<MqttLogRowRaw> rows = await buffer.pending(limit: 10);
      expect(rows, hasLength(1));
      expect(rows.single.payloadJson, isNot(contains('logs')));
    });

    test('a snapshot whose progress alone moved is not kept', () async {
      Map<String, Object?> board(double progress, String tab) =>
          <String, Object?>{
            'orders': <Object?>[
              <String, Object?>{
                'orderNo': 'K1',
                'tab': tab,
                'progress': progress,
                'items': <Object?>[
                  <String, Object?>{'progress': progress, 'stage': 'brewing'},
                ],
              },
            ],
          };
      await recorder.record(_msg('beta/flowhub/board/update', board(0.1, 'brew')));
      await recorder.record(_msg('beta/flowhub/board/update', board(0.4, 'brew')));
      await recorder.record(_msg('beta/flowhub/board/update', board(0.9, 'brew')));
      await recorder.record(_msg('beta/flowhub/board/update', board(1.0, 'call')));
      final List<MqttLogRowRaw> rows = await buffer.pending(limit: 10);
      expect(rows, hasLength(2));
      expect(jsonDecode(rows.last.payloadJson)['orders'][0]['progress'], 1.0);
    });

    // test('ToF: the first hand frame and every object update are kept',
    //     () async {
    //   final DateTime t0 = DateTime(2026, 11, 23, 12, 22);
    //   Future<void> tof(String type, int ms) => recorder.record(
    //     _msg(
    //       'beta/tof/objects',
    //       <String, Object?>{'event_type': type, 'objects': <Object?>[]},
    //       at: t0.add(Duration(milliseconds: ms)),
    //     ),
    //   );
    //   await tof('object_tracking', 0);
    //   await tof('object_tracking', 100);
    //   await tof('object_tracking', 250);
    //   await tof('object_update', 1600);
    //   await tof('object_update', 1900);
    //   await tof('object_tracking', 10000);
    //   await tof('object_tracking', 10120);
    //   await tof('object_update', 12800);
    //   final List<MqttLogRowRaw> rows = await buffer.pending(limit: 20);
    //   expect(
    //     rows.map((r) => jsonDecode(r.payloadJson)['event_type']),
    //     <String>[
    //       'object_tracking',
    //       'object_update',
    //       'object_update',
    //       'object_tracking',
    //       'object_update',
    //     ],
    //   );
    // });
    test('ToF: the first hand frame, and object updates when the objects '
        'change or every 10 s', () async {
      final DateTime t0 = DateTime(2026, 11, 23, 12, 22);
      Future<void> tof(String type, int ms, [List<int> ids = const <int>[]]) =>
          recorder.record(
            _msg(
              'beta/tof/objects',
              <String, Object?>{
                'event_type': type,
                'objects': <Object?>[
                  for (final int id in ids)
                    <String, Object?>{'object_id': id, 'position': <int>[ms, 0]},
                ],
              },
              at: t0.add(Duration(milliseconds: ms)),
            ),
          );
      await tof('object_tracking', 0);
      await tof('object_tracking', 100);
      await tof('object_tracking', 250);
      await tof('object_update', 1600, <int>[1]); // cup 1 placed: kept
      await tof('object_update', 1900, <int>[1]); // moved: dropped
      await tof('object_update', 2200, <int>[2, 1]); // cup 2 placed: kept
      await tof('object_update', 5000, <int>[1, 2]); // moved: dropped
      await tof('object_tracking', 10000);
      await tof('object_tracking', 10120);
      await tof('object_update', 12300, <int>[1, 2]); // 10 s later: kept
      await tof('object_update', 12800, <int>[2]); // cup 1 taken: kept
      final List<MqttLogRowRaw> rows = await buffer.pending(limit: 20);
      expect(
        rows.map((r) {
          final Map<String, dynamic> p =
              jsonDecode(r.payloadJson) as Map<String, dynamic>;
          return '${p['event_type']} ${(p['objects'] as List).length}';
        }),
        <String>[
          'object_tracking 0',
          'object_update 1',
          'object_update 2',
          'object_tracking 0',
          'object_update 2',
          'object_update 1',
        ],
      );
    });

    test('a non-JSON payload is kept as text', () async {
      await recorder.record(_msg('beta/nudof/rpc', 'reboot'));
      expect((await buffer.pending(limit: 10)).single.payloadJson, '"reboot"');
    });
  });

  group('MqttLogSyncSender', () {
    late Database db;
    late MqttLogLocalDataSource buffer;
    late _FakeMqtt mqtt;
    late _FakeOrders orders;
    late DateTime clock;
    late MqttLogSyncSender sender;

    MqttLogSyncSender newSender() => MqttLogSyncSender.manual(
      mqtt,
      buffer,
      orders,
      now: () => clock,
    );

    Future<void> appendLogs(int count) async {
      for (int i = 0; i < count; i++) {
        await buffer.append(_entry('beta/kiosk/order', at: clock));
      }
    }

    // The ack carries no batch_id: Flow Manager is not known to echo it.
    Future<void> ack(Map<String, dynamic> batch, String status) async {
      sender.handleMessage((
        topic: 'flow/hub/S1/H1/log-ack',
        json: <String, dynamic>{
          'stream_epoch': batch['stream_epoch'],
          'first_seq': batch['first_seq'],
          'last_seq': batch['last_seq'],
          'status': status,
        },
      ));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
    }

    setUp(() async {
      db = await _memoryDb();
      buffer = MqttLogLocalDataSource.withDatabase(() async => db);
      mqtt = _FakeMqtt();
      orders = _FakeOrders();
      clock = DateTime(2026, 11, 23, 10);
      sender = newSender();
    });

    tearDown(() => db.close());

    test('a batch is the message the sheet defines', () async {
      await buffer.append(
        MqttLogEntryRaw(
          recordedAt: clock,
          timestamp: '2026-11-23T10:00:00.000+09:00',
          topic: 'beta/kiosk/order',
          orderNo: 'K1',
          eventId: 'e-1',
          payloadJson: '{"orderNo":"K1"}',
        ),
      );
      await sender.tick();
      expect(mqtt.published.single.topic, 'flow/hub/S1/H1/log');
      final Map<String, dynamic> batch = mqtt.batches.single;
      expect(batch['schema_version'], 2);
      expect(batch['batch_id'], hasLength(36));
      expect(batch['store_id'], 'S1');
      expect(batch['hub_id'], 'H1');
      expect(batch['stream_epoch'], await buffer.streamEpoch());
      expect(batch['first_seq'], 1);
      expect(batch['last_seq'], 1);
      expect(batch['mqtt_logs'], <Map<String, dynamic>>[
        <String, dynamic>{
          'device_id': 'H1',
          'device_type': 'flowhub-leader',
          'timestamp': '2026-11-23T10:00:00.000+09:00',
          'topic': 'beta/kiosk/order',
          'direction': 'sub',
          'order_no': 'K1',
          'event_id': 'e-1',
          'payload': <String, dynamic>{'orderNo': 'K1'},
        },
      ]);
    });

    test('batches hold 200 logs, at most 4 wait for an ack', () async {
      await appendLogs(1001);
      await sender.tick();
      expect(mqtt.batches.map((b) => b['first_seq']), <int>[1, 201, 401, 601]);
      expect(mqtt.batches.map((b) => b['last_seq']), <int>[200, 400, 600, 800]);
      await ack(mqtt.batches.first, 'SAVED');
      await sender.tick();
      expect(mqtt.batches.last['first_seq'], 801);
      expect(mqtt.batches.last['last_seq'], 1000);
    });

    test('a batch stops at a seq gap', () async {
      await appendLogs(5);
      await db.delete('mqtt_logs', where: 'seq = 3');
      await sender.tick();
      expect(mqtt.batches.map((b) => b['last_seq']), <int>[2, 5]);
      expect(mqtt.batches.last['first_seq'], 4);
    });

    test('SAVED deletes the rows', () async {
      await appendLogs(3);
      await sender.tick();
      await ack(mqtt.batches.single, 'SAVED');
      expect(await buffer.inFlight(), isEmpty);
      expect(await buffer.pending(limit: 10), isEmpty);
    });

    test('REJECTED quarantines the rows and is announced', () async {
      final List<FlowLogRejection> rejected = <FlowLogRejection>[];
      sender.rejections.listen(rejected.add);
      await appendLogs(3);
      await sender.tick();
      await ack(mqtt.batches.single, 'REJECTED');
      expect(rejected.single.count, 3);
      expect(await buffer.inFlight(), isEmpty);
      expect(await buffer.pending(limit: 10), isEmpty);
      clock = clock.add(const Duration(minutes: 10));
      await sender.tick();
      expect(mqtt.published, hasLength(1));
    });

    test('no ack: the same batch is resent after 15 s, then later', () async {
      await appendLogs(2);
      await sender.tick();
      clock = clock.add(const Duration(seconds: 10));
      await sender.tick();
      expect(mqtt.published, hasLength(1));
      clock = clock.add(const Duration(seconds: 10));
      await sender.tick();
      expect(mqtt.published, hasLength(2));
      expect(mqtt.batches[1]['batch_id'], mqtt.batches[0]['batch_id']);
      expect(jsonEncode(mqtt.batches[1]), jsonEncode(mqtt.batches[0]));
      clock = clock.add(const Duration(seconds: 20));
      await sender.tick();
      expect(mqtt.published, hasLength(2));
      clock = clock.add(const Duration(seconds: 20));
      await sender.tick();
      expect(mqtt.published, hasLength(3));
    });

    test('an ack of another stream is ignored', () async {
      await appendLogs(1);
      await sender.tick();
      await ack(
        <String, dynamic>{...mqtt.batches.single, 'stream_epoch': 'other'},
        'SAVED',
      );
      expect(await buffer.inFlight(), hasLength(1));
    });

    test('an ack wider than the batch touches nothing', () async {
      await appendLogs(5);
      await sender.tick();
      final Map<String, dynamic> sent = mqtt.batches.single;
      await appendLogs(3);
      await ack(<String, dynamic>{...sent, 'last_seq': 8}, 'SAVED');
      await ack(<String, dynamic>{...sent, 'last_seq': 8}, 'REJECTED');
      expect(await buffer.inFlight(), hasLength(5));
      expect(await buffer.pending(limit: 10), hasLength(3));
    });

    test('an ack for no in-flight batch touches nothing', () async {
      await appendLogs(5);
      await ack(<String, dynamic>{
        'stream_epoch': await buffer.streamEpoch(),
        'first_seq': 1,
        'last_seq': 5,
      }, 'SAVED');
      expect(await buffer.pending(limit: 10), hasLength(5));
    });

    test('a repeated SAVED ack does not delete the next batch', () async {
      await appendLogs(2);
      await sender.tick();
      final Map<String, dynamic> first = mqtt.batches.single;
      await ack(first, 'SAVED');
      await appendLogs(2);
      await sender.tick();
      await ack(<String, dynamic>{...first, 'last_seq': 4}, 'SAVED');
      await ack(first, 'SAVED');
      expect((await buffer.inFlight()).map((r) => r.seq), <int>[3, 4]);
    });

    test('SAVED keeps pending rows inside the acked range', () async {
      await appendLogs(3);
      await sender.tick();
      final Map<String, dynamic> sent = mqtt.batches.single;
      await db.update('mqtt_logs', <String, Object?>{
        'state': MqttLogState.pending.code,
        'batch_id': null,
      }, where: 'seq = 2');
      await ack(sent, 'SAVED');
      expect((await buffer.pending(limit: 10)).map((r) => r.seq), <int>[2]);
    });

    test('nothing is sent while orders are unsent or offline', () async {
      await appendLogs(1);
      orders.unsent = true;
      await sender.tick();
      mqtt.isConnected = false;
      orders.unsent = false;
      await sender.tick();
      expect(mqtt.published, isEmpty);
      mqtt.isConnected = true;
      await sender.tick();
      expect(mqtt.published, hasLength(1));
    });

    test('after a restart the in-flight batch is resent first, unchanged',
        () async {
      await appendLogs(2);
      await sender.tick();
      final Map<String, dynamic> first = mqtt.batches.single;
      await appendLogs(1);
      sender = newSender();
      await sender.tick();
      expect(mqtt.batches[1]['batch_id'], first['batch_id']);
      expect(mqtt.batches[1]['last_seq'], 2);
      expect(mqtt.batches[2]['first_seq'], 3);
    });

    test('a reconnect resends the in-flight batches right away', () async {
      await appendLogs(1);
      await sender.tick();
      sender.handleConnection(true);
      await Future<void>.delayed(Duration.zero);
      await sender.tick();
      expect(mqtt.published.length, greaterThanOrEqualTo(2));
    });

    test('logs older than 7 days are deleted in any state', () async {
      await buffer.append(
        _entry('t', at: clock.subtract(const Duration(days: 8))),
      );
      await appendLogs(1);
      await sender.prune();
      expect((await buffer.pending(limit: 10)).single.seq, 2);
    });
  });
}
