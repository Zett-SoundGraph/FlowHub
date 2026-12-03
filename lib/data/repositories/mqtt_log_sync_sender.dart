import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flowhub/core/utils/cloud_format.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/models/mqtt_log/mqtt_log_row_raw.dart';
import 'package:flowhub/data/repositories/order_sync_sender.dart';
import 'package:flowhub/data/sources/local/mqtt_log_local_data_source.dart';
import 'package:flowhub/data/sources/remote/cloud_mqtt_data_source.dart';
import 'package:flowhub/domain/entities/cloud/cloud_identity.dart';
import 'package:flowhub/domain/entities/flow_log/flow_log_rejection.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// A sent batch waiting for its ack. Never changes once built: a resend
/// has the same batch_id and rows.
class _Batch {
  _Batch(this.batchId, this.rows, {required this.nextAt});

  final String batchId;
  final List<MqttLogRowRaw> rows;

  /// Sends so far (the first send + resends).
  int sends = 0;

  /// When the next (re)send is due.
  DateTime nextAt;

  int get firstSeq => rows.first.seq;
  int get lastSeq => rows.last.seq;
}

/// Sends the local MQTT log buffer to Flow Manager (Flow Log sync).
///
/// - Batches: the oldest pending rows, an unbroken seq range of at most
///   [maxBatchLogs] logs or [maxBatchBytes], built at least every
///   [_tickInterval]; at most [maxInFlight] batches wait for an ack.
/// - MQTT only (`flow/hub/{storeId}/{hubId}/log`, acked on `log-ack`), no
///   REST. No ack: the same batch is resent after [resendMin], then
///   doubling with jitter up to [resendMax], forever.
/// - SAVED deletes the rows, REJECTED quarantines them (announced on
///   [rejections]). Rows older than [keepFor] are deleted in any state.
/// - Orders always go first: nothing is sent while order sync still has
///   unsent orders.
@lazySingleton
class MqttLogSyncSender {
  MqttLogSyncSender(this._mqtt, this._buffer, this._orders)
    : _now = DateTime.now,
      _random = Random();

  /// No timers: a test calls [tick], [handleMessage] and
  /// [handleConnection] itself, with its own clock.
  @visibleForTesting
  MqttLogSyncSender.manual(
    this._mqtt,
    this._buffer,
    this._orders, {
    required DateTime Function() now,
    Random? random,
  }) : _now = now,
       _random = random ?? Random(0);

  static const String _tag = 'FlowLog';
  static const int schemaVersion = 2;
  static const String deviceType = 'flowhub-leader';
  static const int maxBatchLogs = 200;
  static const int maxBatchBytes = 128 * 1024;
  static const int maxInFlight = 4;
  static const Duration resendMin = Duration(seconds: 15);
  static const Duration resendMax = Duration(minutes: 5);
  static const Duration keepFor = Duration(days: 7);

  static const Duration _tickInterval = Duration(seconds: 2);
  static const Duration _pruneInterval = Duration(hours: 1);

  final ICloudMqttDataSource _mqtt;
  final IMqttLogLocalDataSource _buffer;
  final OrderSyncSender _orders;
  final DateTime Function() _now;
  final Random _random;

  /// In-flight batches by batch_id.
  final Map<String, _Batch> _inFlight = <String, _Batch>{};
  final StreamController<FlowLogRejection> _rejections =
      StreamController<FlowLogRejection>.broadcast();
  bool _started = false;
  bool _loaded = false;
  bool _ticking = false;

  /// Log batches Flow Manager rejected for good.
  Stream<FlowLogRejection> get rejections => _rejections.stream;

  /// Starts once (the leader only): subscribes `log-ack` for every
  /// identity, resends the in-flight batches on reconnect, ticks every
  /// [_tickInterval] and prunes every [_pruneInterval].
  void start() {
    if (_started) return;
    _started = true;
    _mqtt.identityStream.listen(_subscribeAck);
    final CloudIdentity? identity = _mqtt.identity;
    if (identity != null) _subscribeAck(identity);
    _mqtt.messages.listen(handleMessage);
    _mqtt.connectionStream.listen(handleConnection);
    Timer.periodic(_tickInterval, (_) => unawaited(tick()));
    Timer.periodic(_pruneInterval, (_) => unawaited(prune()));
    unawaited(prune());
  }

  /// Connected: every in-flight batch is due again right away.
  @visibleForTesting
  void handleConnection(bool connected) {
    if (!connected) return;
    final DateTime now = _now();
    for (final _Batch batch in _inFlight.values) {
      batch.nextAt = now;
    }
    unawaited(tick());
  }

  /// Sends what is due.
  /// 1. Waits for a cloud identity, the connection and the orders.
  /// 2. Loads the in-flight batches of the last run once (due right away).
  /// 3. Resends the in-flight batches that are due.
  /// 4. Builds and sends new batches while fewer than [maxInFlight] wait.
  Future<void> tick() async {
    if (_ticking) return;
    _ticking = true;
    try {
      final CloudIdentity? identity = _mqtt.identity;
      if (identity == null || !_mqtt.isConnected) return;
      if (_orders.hasUnsentOrders) return;
      final String epoch = await _buffer.streamEpoch();
      if (!_loaded) {
        await _loadInFlight();
        _loaded = true;
      }
      final DateTime now = _now();
      final List<_Batch> due =
          _inFlight.values.where((b) => !now.isBefore(b.nextAt)).toList()
            ..sort((a, b) => a.firstSeq.compareTo(b.firstSeq));
      for (final _Batch batch in due) {
        _send(identity, epoch, batch, now);
      }
      while (_inFlight.length < maxInFlight) {
        final _Batch? batch = await _nextBatch(now);
        if (batch == null) break;
        _inFlight[batch.batchId] = batch;
        _send(identity, epoch, batch, now);
      }
    } catch (e) {
      Log.e(_tag, 'Tick failed: $e');
    } finally {
      _ticking = false;
    }
  }

  /// The in-flight rows of the last run, regrouped into their batches.
  Future<void> _loadInFlight() async {
    final Map<String, List<MqttLogRowRaw>> groups =
        <String, List<MqttLogRowRaw>>{};
    for (final MqttLogRowRaw row in await _buffer.inFlight()) {
      (groups[row.batchId ?? ''] ??= <MqttLogRowRaw>[]).add(row);
    }
    final DateTime now = _now();
    groups.forEach((String batchId, List<MqttLogRowRaw> rows) {
      if (batchId.isEmpty) return;
      _inFlight[batchId] = _Batch(batchId, rows, nextAt: now);
    });
    if (groups.isNotEmpty) {
      Log.i(_tag, 'Resending ${groups.length} in-flight batch(es)');
    }
  }

  /// The oldest pending rows as a new batch (put in flight), or null.
  /// Stops at a seq gap, [maxBatchLogs] or [maxBatchBytes]; the first log
  /// always fits.
  Future<_Batch?> _nextBatch(DateTime now) async {
    final List<MqttLogRowRaw> pending = await _buffer.pending(
      limit: maxBatchLogs,
    );
    if (pending.isEmpty) return null;
    final List<MqttLogRowRaw> rows = <MqttLogRowRaw>[];
    int bytes = 0;
    for (final MqttLogRowRaw row in pending) {
      if (rows.isNotEmpty && row.seq != rows.last.seq + 1) break;
      final int size = utf8.encode(row.payloadJson).length + 256;
      if (rows.isNotEmpty && bytes + size > maxBatchBytes) break;
      rows.add(row);
      bytes += size;
    }
    final _Batch batch = _Batch(CloudFormat.uuidV4(), rows, nextAt: now);
    await _buffer.markInFlight(batch.firstSeq, batch.lastSeq, batch.batchId);
    return batch;
  }

  /// One MQTT send of [batch]; the next is due after [_resendDelay].
  void _send(CloudIdentity identity, String epoch, _Batch batch, DateTime now) {
    if (!_mqtt.publish(_logTopic(identity), _message(identity, epoch, batch))) {
      return;
    }
    batch.sends++;
    batch.nextAt = now.add(_resendDelay(batch.sends));
    Log.d(
      _tag,
      'Sent logs ${batch.firstSeq}..${batch.lastSeq} '
      '(${batch.rows.length}, send ${batch.sends})',
    );
  }

  /// [resendMin] doubling per send up to [resendMax], ±20 %.
  Duration _resendDelay(int sends) {
    final int base = min(
      resendMin.inMilliseconds * pow(2, min(sends - 1, 10)).toInt(),
      resendMax.inMilliseconds,
    );
    final double jitter = 0.8 + _random.nextDouble() * 0.4;
    return Duration(milliseconds: (base * jitter).round());
  }

  /// Handles a `log-ack`, matched to one in-flight batch by stream_epoch +
  /// the exact first_seq..last_seq it was sent with.
  /// 1. Another stream (an old buffer), or no in-flight batch with exactly
  ///    that range (wider, stale or duplicate ack): ignored.
  /// 2. SAVED: deletes that batch's rows.
  /// 3. REJECTED: quarantines that batch's rows, logs and announces it.
  /// Only that batch's in-flight rows are touched; pending rows never are.
  @visibleForTesting
  void handleMessage(CloudMqttMessage message) {
    final CloudIdentity? identity = _mqtt.identity;
    if (identity == null || message.topic != _ackTopic(identity)) return;
    unawaited(
      _applyAck(message.json).catchError(
        (Object e) => Log.e(_tag, 'Ack failed: $e'),
      ),
    );
  }

  Future<void> _applyAck(Map<String, dynamic> json) async {
    final String epoch = json['stream_epoch']?.toString() ?? '';
    final int first = (json['first_seq'] as num?)?.toInt() ?? 0;
    final int last = (json['last_seq'] as num?)?.toInt() ?? 0;
    final String status = json['status']?.toString() ?? '';
    if (first < 1 || last < first) {
      Log.w(_tag, 'log-ack without a seq range: $json');
      return;
    }
    if (epoch != await _buffer.streamEpoch()) {
      Log.w(_tag, 'log-ack for another stream ($epoch) — ignored');
      return;
    }
    final _Batch? batch = _batchFor(first, last);
    if (batch == null) {
      Log.w(_tag, 'log-ack for no in-flight batch ($first..$last) — ignored');
      return;
    }
    switch (status) {
      case 'SAVED':
        final int deleted = await _buffer.deleteRange(
          batch.firstSeq,
          batch.lastSeq,
          batch.batchId,
        );
        _inFlight.remove(batch.batchId);
        Log.d(_tag, 'Saved logs $first..$last ($deleted row(s) deleted)');
      case 'REJECTED':
        final String error = json['error']?.toString() ?? '';
        await _buffer.quarantine(batch.firstSeq, batch.lastSeq, batch.batchId);
        _inFlight.remove(batch.batchId);
        Log.e(
          _tag,
          'Logs $first..$last REJECTED by Flow Manager'
          '${error.isEmpty ? '' : ' ($error)'} — quarantined, not resent',
        );
        _rejections.add(
          FlowLogRejection(firstSeq: first, lastSeq: last, error: error),
        );
      default:
        Log.w(_tag, 'Unknown log-ack status "$status" for $first..$last');
    }
  }

  /// The in-flight batch sent with exactly [first]..[last], or null.
  /// (Flow Manager is not known to echo batch_id, so the range is the key.)
  _Batch? _batchFor(int first, int last) {
    for (final _Batch batch in _inFlight.values) {
      if (batch.firstSeq == first && batch.lastSeq == last) return batch;
    }
    return null;
  }

  /// Deletes rows older than [keepFor] (any state); the cloud sees their
  /// range as a gap. Reloads the in-flight batches when any went.
  @visibleForTesting
  Future<void> prune() async {
    try {
      final MqttLogPruneResult result = await _buffer.deleteRecordedBefore(
        _now().subtract(keepFor),
      );
      if (result.count == 0) return;
      Log.w(
        _tag,
        'Deleted ${result.count} log(s) older than ${keepFor.inDays} days '
        '(seq ${result.firstSeq}..${result.lastSeq}) without a SAVED ack',
      );
      _inFlight.clear();
      _loaded = false;
    } catch (e) {
      Log.e(_tag, 'Prune failed: $e');
    }
  }

  Map<String, dynamic> _message(
    CloudIdentity identity,
    String epoch,
    _Batch batch,
  ) => <String, dynamic>{
    'schema_version': schemaVersion,
    'batch_id': batch.batchId,
    'store_id': identity.storeId,
    'hub_id': identity.hubId,
    'stream_epoch': epoch,
    'first_seq': batch.firstSeq,
    'last_seq': batch.lastSeq,
    'mqtt_logs': <Map<String, dynamic>>[
      for (final MqttLogRowRaw row in batch.rows)
        <String, dynamic>{
          'device_id': identity.hubId,
          'device_type': deviceType,
          'timestamp': row.timestamp,
          'topic': row.topic,
          'direction': 'sub',
          'order_no': row.orderNo,
          'event_id': row.eventId,
          'payload': jsonDecode(row.payloadJson),
        },
    ],
  };

  String _logTopic(CloudIdentity identity) => '${identity.hubTopicPrefix}/log';

  String _ackTopic(CloudIdentity identity) =>
      '${identity.hubTopicPrefix}/log-ack';

  void _subscribeAck(CloudIdentity identity) =>
      _mqtt.subscribe(_ackTopic(identity));
}
