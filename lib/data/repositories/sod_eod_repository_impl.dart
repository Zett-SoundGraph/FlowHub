import 'package:flowhub/core/utils/cloud_format.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/mappers/sod_eod_signal_parser.dart';
import 'package:flowhub/data/sources/local/sod_eod_data_source.dart';
import 'package:flowhub/data/sources/remote/cloud_mqtt_data_source.dart';
import 'package:flowhub/data/sources/remote/mqtt_data_source.dart';
import 'package:flowhub/domain/entities/cloud/cloud_identity.dart';
import 'package:flowhub/domain/entities/sod_eod/sod_eod_day.dart';
import 'package:flowhub/domain/entities/sod_eod/sod_eod_signal.dart';
import 'package:flowhub/domain/repositories/sod_eod_repository.dart';
import 'package:injectable/injectable.dart' hide Order;

/// Flow Cloud topics (provisional, until agreed with the server):
/// - in: `flow/hub/{storeId}/{hubId}/sod-eod` — POS signals (see
///   [SodEodSignalParser]).
/// - out: `flow/hub/{storeId}/{hubId}/sod-eod-event` — SOD / EOD done.
///
/// Local broker: `beta/flowhub/store/status` (retained) — the store status
/// for the order channels (kiosk); nothing reads it yet.
@LazySingleton(as: SodEodRepository)
class SodEodRepositoryImpl implements SodEodRepository {
  /// Lives as long as the app (lazy singleton): subscribes `sod-eod` for the
  /// current and every later cloud identity.
  SodEodRepositoryImpl(this._dataSource, this._mqtt, this._localMqtt) {
    _mqtt.identityStream.listen(_subscribe);
    final CloudIdentity? identity = _mqtt.identity;
    if (identity != null) {
      _subscribe(identity);
    }
  }

  static const String _tag = 'SodEod';
  static const int _schemaVersion = 1;

  final ISodEodDataSource _dataSource;
  final ICloudMqttDataSource _mqtt;
  final IMqttDataSource _localMqtt;

  String _signalTopic(CloudIdentity identity) =>
      '${identity.hubTopicPrefix}/sod-eod';

  String _eventTopic(CloudIdentity identity) =>
      '${identity.hubTopicPrefix}/sod-eod-event';

  void _subscribe(CloudIdentity identity) =>
      _mqtt.subscribe(_signalTopic(identity));

  @override
  Future<SodEodRecord> load() async {
    final Map<String, dynamic>? json = await _dataSource.read();
    return json == null ? const SodEodRecord() : SodEodRecord.fromJson(json);
  }

  @override
  Future<void> save(SodEodRecord record) => _dataSource.write(record.toJson());

  @override
  Stream<SodEodSignal> get signals => _mqtt.messages
      .where((CloudMqttMessage m) {
        final CloudIdentity? identity = _mqtt.identity;
        return identity != null && m.topic == _signalTopic(identity);
      })
      .map((CloudMqttMessage m) {
        final SodEodSignal signal = SodEodSignalParser.parse(m.json);
        Log.i(_tag, 'Signal received: $signal');
        return signal;
      });

  @override
  Future<bool> publishEvent(String event, SodEodDay day) async {
    final CloudIdentity? identity = _mqtt.identity;
    if (identity == null) return false;
    final bool sent = _mqtt.publish(_eventTopic(identity), <String, dynamic>{
      'schemaVersion': _schemaVersion,
      'eventId': CloudFormat.uuidV4(),
      'eventType': event,
      'storeId': identity.storeId,
      'hubId': identity.hubId,
      'date': day.date,
      'openedAt': CloudFormat.timestamp(day.openedAt),
      'openedBy': day.openedBy,
      'closedAt': CloudFormat.timestampOrNull(day.closedAt),
      if (day.closedBy != null) 'closedBy': day.closedBy,
      'autoClosed': day.autoClosed,
      if (day.summary != null) 'summary': day.summary!.toJson(),
      if (day.openOrdersAction != null)
        'openOrdersAction': day.openOrdersAction,
      if (event == 'SOD' && day.devices.isNotEmpty)
        'devices': <Map<String, dynamic>>[
          for (final SodDeviceCheck d in day.devices) <String, dynamic>{
            'device': d.device,
            'online': d.online,
            'lastSeenAt': CloudFormat.timestampOrNull(d.lastSeenAt),
          },
        ],
    });
    Log.i(
      _tag,
      '$event ${day.date} event${sent ? ' sent' : ' not sent (not connected)'}',
    );
    return sent;
  }

  @override
  Future<void> publishStoreStatus(String status, String? date) async {
    await _localMqtt.publishStoreStatus(<String, dynamic>{
      'status': status,
      if (date != null) 'date': date,
      'timestamp': DateTime.now().toIso8601String(),
    });
    Log.i(_tag, 'Store status $status${date == null ? '' : ' ($date)'}');
  }
}
