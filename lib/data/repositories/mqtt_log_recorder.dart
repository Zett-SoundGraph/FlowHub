import 'dart:async';
import 'dart:convert';

import 'package:flowhub/core/utils/cloud_format.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/mappers/mqtt_log_rule.dart';
import 'package:flowhub/data/models/mqtt_log/mqtt_log_row_raw.dart';
import 'package:flowhub/data/sources/local/mqtt_log_local_data_source.dart';
import 'package:flowhub/data/sources/local/order_number_index.dart';
import 'package:flowhub/data/sources/remote/cloud_mqtt_data_source.dart';
import 'package:flowhub/data/sources/remote/mqtt_log_tap_data_source.dart';
import 'package:flowhub/domain/entities/order/order.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart' hide Order;

/// Records the store's MQTT traffic into the local log buffer (Flow Log),
/// plus the POS (Smaregi) orders from Flow Cloud and the Hub's acks to them.
@lazySingleton
class MqttLogRecorder {
  // MqttLogRecorder(this._tap, this._buffer);
  // MqttLogRecorder(this._tap, this._buffer, this._orderNumbers);
  MqttLogRecorder(this._tap, this._buffer, this._orderNumbers, this._cloud);

  static const String _tag = 'MqttLogRecorder';

  final IMqttLogTapDataSource _tap;
  final IMqttLogLocalDataSource _buffer;

  /// Turns any order number in a message into the display number.
  final OrderNumberIndex _orderNumbers;

  /// The Flow Cloud connection: POS orders in, acks out.
  final ICloudMqttDataSource _cloud;

  /// Cloud topics recorded (the rest, e.g. the order sync and this log's
  /// own batches, are not store MQTT traffic).
  static const List<String> _cloudTopicSuffixes = <String>[
    '/pos-order',
    '/pos-order-ack',
  ];

  /// Fingerprint of the last kept message per topic, for the on-change
  /// rules (empty after a restart, so the first message is always kept).
  final Map<String, String> _lastKept = <String, String>{};

  /// When the last ToF hand frame arrived (kept or not).
  DateTime? _lastHandFrameAt;

  /// Object IDs and time of the last kept ToF object update.
  String? _lastObjectIds;
  DateTime? _lastObjectKeptAt;

  /// Serializes the writes, so seq follows the arrival order.
  Future<void> _queue = Future<void>.value();
  StreamSubscription<MqttTapMessage>? _subscription;
  StreamSubscription<CloudMqttMessage>? _cloudReceived;
  StreamSubscription<CloudMqttMessage>? _cloudSent;

  /// Starts listening (once).
  void start() {
    _subscription ??= _tap.messages.listen(
      (MqttTapMessage message) => unawaited(record(message)),
    );
    _cloudReceived ??= _cloud.messages.listen(
      (CloudMqttMessage message) => unawaited(recordCloud(message)),
    );
    _cloudSent ??= _cloud.sent.listen(
      (CloudMqttMessage message) => unawaited(recordCloud(message)),
    );
  }

  /// Records a POS order received from Flow Cloud, or the Hub's ack to it.
  /// 1. Other cloud topics are not kept.
  /// 2. A new order's numbers (orderNo, displayNo, receiptNo) are learned
  ///    first: it is not saved yet, but its row must already be filed under
  ///    its display number.
  /// 3. Recorded like a store message (see [record]), at the time it
  ///    arrived or was sent.
  @visibleForTesting
  Future<void> recordCloud(CloudMqttMessage message, {DateTime? at}) {
    if (!_cloudTopicSuffixes.any(message.topic.endsWith)) {
      return Future<void>.value();
    }
    final Object? order = message.json['order'];
    if (order is Map) {
      final Object? orderNo = order['orderNo'];
      final Object? displayNo = order['displayNo'];
      final Object? receiptNo = order['receiptNo'];
      if (orderNo is String && displayNo is String && displayNo.isNotEmpty) {
        _orderNumbers.update(<Order>[
          Order(
            orderNo: orderNo,
            displayNo: displayNo,
            receiptNo: receiptNo is String ? receiptNo : '',
          ),
        ]);
      }
    }
    return record((
      topic: message.topic,
      text: jsonEncode(message.json),
      retained: false,
      receivedAt: at ?? DateTime.now(),
    ));
  }

  /// Records one message.
  /// 1. Retained messages (replayed by the broker on reconnect) and
  ///    [MqttLogRule.skip] topics are not kept.
  /// 2. [MqttLogRule.strip] drops the `logs` arrays.
  /// 3. [MqttLogRule.onChange] / [MqttLogRule.strip] keep it only when it
  ///    differs from the topic's last kept message.
  /// 4. [MqttLogRule.handEntry] keeps a hand frame only when none came in
  ///    the last [MqttLogRules.handGap] (a hand came in), and an object
  ///    update only when its object IDs changed or
  ///    [MqttLogRules.objectMoveGap] passed since the last kept one.
  /// 5. Appends it to the buffer, where it gets its seq, filed under the
  ///    order's display number (e.g. `K-023`) whichever number the message
  ///    carries (unique orderNo, receipt number), so a search by the number
  ///    people see finds every message of the order.
  @visibleForTesting
  Future<void> record(MqttTapMessage message) {
    final Future<void> next = _queue.then((_) => _record(message));
    _queue = next.catchError(
      (Object e) => Log.e(_tag, 'Record failed (${message.topic}): $e'),
    );
    return _queue;
  }

  Future<void> _record(MqttTapMessage message) async {
    if (message.retained) return;
    final MqttLogRule rule = MqttLogRules.ruleFor(message.topic);
    if (rule == MqttLogRule.skip) return;
    Object? payload = MqttLogRules.decodePayload(message.text);
    if (MqttLogRules.isSkippedPayload(message.topic, payload)) return;
    if (rule == MqttLogRule.strip) payload = MqttLogRules.strip(payload);
    if (rule == MqttLogRule.handEntry && MqttLogRules.isHandFrame(payload)) {
      final DateTime? last = _lastHandFrameAt;
      _lastHandFrameAt = message.receivedAt;
      if (last != null &&
          message.receivedAt.difference(last) < MqttLogRules.handGap) {
        return;
      }
    }
    if (rule == MqttLogRule.handEntry && MqttLogRules.isObjectUpdate(payload)) {
      final String ids = MqttLogRules.objectIdsOf(payload);
      final DateTime? lastKept = _lastObjectKeptAt;
      if (ids == _lastObjectIds &&
          lastKept != null &&
          message.receivedAt.difference(lastKept) < MqttLogRules.objectMoveGap) {
        return;
      }
      _lastObjectIds = ids;
      _lastObjectKeptAt = message.receivedAt;
    }
    if (rule == MqttLogRule.onChange || rule == MqttLogRule.strip) {
      final String fingerprint = MqttLogRules.fingerprint(
        message.topic,
        payload,
      );
      if (_lastKept[message.topic] == fingerprint) return;
      _lastKept[message.topic] = fingerprint;
    }
    await _buffer.append(
      MqttLogEntryRaw(
        recordedAt: message.receivedAt,
        timestamp: CloudFormat.timestamp(message.receivedAt),
        topic: message.topic,
        // orderNo: MqttLogRules.orderNoOf(message.topic, payload),
        orderNo: _displayNoOf(MqttLogRules.orderNoOf(message.topic, payload)),
        eventId: MqttLogRules.eventIdOf(payload),
        payloadJson: jsonEncode(payload),
      ),
    );
  }

  /// The display number of the order [orderNo] names, or [orderNo] itself
  /// when the order is not known.
  String? _displayNoOf(String? orderNo) =>
      orderNo == null ? null : _orderNumbers.displayNoOf(orderNo) ?? orderNo;
}
