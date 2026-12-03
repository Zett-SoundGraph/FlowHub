import 'dart:async';
import 'dart:convert';

import 'package:flowhub/core/utils/cloud_format.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/mappers/mqtt_log_rule.dart';
import 'package:flowhub/data/models/mqtt_log/mqtt_log_row_raw.dart';
import 'package:flowhub/data/sources/local/mqtt_log_local_data_source.dart';
import 'package:flowhub/data/sources/remote/mqtt_log_tap_data_source.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Records the store's MQTT traffic into the local log buffer (Flow Log).
@lazySingleton
class MqttLogRecorder {
  MqttLogRecorder(this._tap, this._buffer);

  static const String _tag = 'MqttLogRecorder';

  final IMqttLogTapDataSource _tap;
  final IMqttLogLocalDataSource _buffer;

  /// Fingerprint of the last kept message per topic, for the on-change
  /// rules (empty after a restart, so the first message is always kept).
  final Map<String, String> _lastKept = <String, String>{};

  /// When the last ToF hand frame arrived (kept or not).
  DateTime? _lastHandFrameAt;

  /// Serializes the writes, so seq follows the arrival order.
  Future<void> _queue = Future<void>.value();
  StreamSubscription<MqttTapMessage>? _subscription;

  /// Starts listening (once).
  void start() {
    _subscription ??= _tap.messages.listen(
      (MqttTapMessage message) => unawaited(record(message)),
    );
  }

  /// Records one message.
  /// 1. Retained messages (replayed by the broker on reconnect) and
  ///    [MqttLogRule.skip] topics are not kept.
  /// 2. [MqttLogRule.strip] drops the `logs` arrays.
  /// 3. [MqttLogRule.onChange] / [MqttLogRule.strip] keep it only when it
  ///    differs from the topic's last kept message.
  /// 4. [MqttLogRule.handEntry] keeps a hand frame only when none came in
  ///    the last [MqttLogRules.handGap] (a hand came in).
  /// 5. Appends it to the buffer, where it gets its seq.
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
        orderNo: MqttLogRules.orderNoOf(message.topic, payload),
        eventId: MqttLogRules.eventIdOf(payload),
        payloadJson: jsonEncode(payload),
      ),
    );
  }
}
