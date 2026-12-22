import 'dart:convert';

/// How a store MQTT topic is recorded in the Flow Log.
enum MqttLogRule {
  /// Every message is kept.
  all,

  /// Kept only when it differs from the last kept message of the topic
  /// (eventId / version aside).
  onChange,

  /// The bulky `logs` arrays are dropped, then kept like [onChange]. Used
  /// for the leader/follower snapshot, which repeats on every progress
  /// tick.
  strip,

  /// Never kept (and never numbered).
  skip,

  // /// ToF camera (`beta/tof/objects`): of the hand frames
  // /// (`object_tracking`, sent every frame while a hand is in view) only the
  // /// first one, when a hand comes in, is kept; every other event (e.g.
  // /// `object_update`, sent when the objects on the table change) is kept.
  /// ToF camera (`beta/tof/objects`):
  /// - hand frames (`object_tracking`, sent every frame while a hand is in
  ///   view): only the first one, when a hand comes in;
  /// - object updates (`object_update`, sent whenever an object moves a
  ///   few pixels): when the set of object IDs changes (a cup placed or
  ///   taken), else at most one per [MqttLogRules.objectMoveGap];
  /// - any other event: always.
  handEntry,
}

/// The Flow Log recording rules and the per-message fields they need.
class MqttLogRules {
  MqttLogRules._();

  /// Longest order_no / event_id Flow Manager takes.
  static const int maxIdLength = 64;

  /// Topic patterns (MQTT `+` wildcard) with their rule; any other topic is
  /// [MqttLogRule.all], so a new topic is never lost.
  static const Map<String, MqttLogRule> rules = <String, MqttLogRule>{
    'beta/system/heartbeat/+': MqttLogRule.skip,
    // Message Hub's copy of every message (wrapped with the sender's client
    // ID); the originals are already recorded on their own topics.
    'beta/system/event/log': MqttLogRule.skip,
    'beta/flowhub/leader/update': MqttLogRule.strip,
    'beta/flowhub/board/update': MqttLogRule.onChange,
    'beta/flowhub/kiosk/update': MqttLogRule.onChange,
    'beta/flowhub/caye/status': MqttLogRule.onChange,
    'beta/pickuptable/calibration_status': MqttLogRule.onChange,
    // Shelly power readings: the leader announces the dispense end on
    // beta/flowhub/nudof/dispense instead (see isSkippedPayload for the
    // matching beta/nudof/events/rpc reports).
    'beta/nudof/status/switch:0': MqttLogRule.skip,
    'beta/nudof/status/+': MqttLogRule.onChange,
    'beta/nudof/online': MqttLogRule.onChange,
    'beta/flowhub/wled/+/status': MqttLogRule.onChange,
    'beta/tof/objects': MqttLogRule.handEntry,
  };

  /// Snapshot topics whose progress fields alone are not a change: brewing
  /// moves them on every tick. A real change (tab, stage, status, error,
  /// brew start / end, pickup) is kept, with the progress of that moment.
  static const Set<String> progressInsensitive = <String>{
    'beta/flowhub/leader/update',
    'beta/flowhub/board/update',
  };

  /// The fields [progressInsensitive] topics leave out of the comparison.
  static const Set<String> progressKeys = <String>{
    'progress',
    'phaseStartedAt',
    'phaseStartProgress',
    'phaseTargetProgress',
    'phaseDurationSeconds',
  };

  /// A hand frame this long after the previous one starts a new entry.
  static const Duration handGap = Duration(seconds: 1);

  /// Same object IDs as the last kept ToF object update: kept only this
  /// long after it. Position jitter made `object_update` about 99 % of the
  /// Flow Log rows (Flow Manager, 2026-12-15).
  static const Duration objectMoveGap = Duration(seconds: 10);

  /// Whether [payload] is a ToF object update.
  static bool isObjectUpdate(Object? payload) =>
      payload is Map && payload['event_type'] == 'object_update';

  /// The sorted object IDs of a ToF object update, as one comparable text.
  static String objectIdsOf(Object? payload) {
    final Object? objects = payload is Map ? payload['objects'] : null;
    if (objects is! List) return '[]';
    final List<String> ids = <String>[
      for (final Object? o in objects)
        if (o is Map) '${o['object_id']}',
    ]..sort();
    return jsonEncode(ids);
  }

  /// Whether [payload] is a ToF hand frame.
  static bool isHandFrame(Object? payload) =>
      payload is Map && payload['event_type'] == 'object_tracking';

  /// Messages of an otherwise kept topic that are never kept: the Shelly
  /// plug's periodic power report (`NotifyStatus`) on
  /// `beta/nudof/events/rpc`. Its other notifications are kept.
  static bool isSkippedPayload(String topic, Object? payload) =>
      topic == 'beta/nudof/events/rpc' &&
      payload is Map &&
      payload['method'] == 'NotifyStatus';

  static MqttLogRule ruleFor(String topic) {
    for (final MapEntry<String, MqttLogRule> e in rules.entries) {
      if (_matches(e.key, topic)) return e.value;
    }
    return MqttLogRule.all;
  }

  /// Whether [topic] matches [pattern] (`+` = exactly one level).
  static bool _matches(String pattern, String topic) {
    final List<String> p = pattern.split('/');
    final List<String> t = topic.split('/');
    if (p.length != t.length) return false;
    for (int i = 0; i < p.length; i++) {
      if (p[i] != '+' && p[i] != t[i]) return false;
    }
    return true;
  }

  /// The message text as a JSON value: decoded JSON, or else the text as a
  /// JSON string (the payload is never null).
  static Object decodePayload(String text) {
    if (text.trim().isEmpty) return text;
    try {
      return jsonDecode(text) ?? text;
    } catch (_) {
      // intentional: a non-JSON payload is kept as plain text.
      return text;
    }
  }

  /// [value] without any `logs` list, at every level.
  static Object? strip(Object? value) {
    if (value is Map) {
      return <String, Object?>{
        for (final MapEntry<Object?, Object?> e in value.entries)
          if (!(e.key == 'logs' && e.value is List))
            e.key.toString(): strip(e.value),
      };
    }
    if (value is List) return value.map(strip).toList();
    return value;
  }

  /// What [MqttLogRule.onChange] compares for [topic]: [payload] without
  /// `eventId` / `version` (and, on [progressInsensitive] topics, the
  /// [progressKeys]) at any level, doubles to 2 decimals (same as the local
  /// audit log).
  static String fingerprint(String topic, Object? payload) => jsonEncode(
    _normalize(payload, <String>{
      'eventId',
      'version',
      if (progressInsensitive.contains(topic)) ...progressKeys,
    }),
  );

  static Object? _normalize(Object? value, Set<String> ignored) {
    if (value is Map) {
      return <String, Object?>{
        for (final MapEntry<Object?, Object?> e in value.entries)
          if (!ignored.contains(e.key))
            e.key.toString(): _normalize(e.value, ignored),
      };
    }
    if (value is List) {
      return value.map((Object? v) => _normalize(v, ignored)).toList();
    }
    if (value is double) return (value * 100).round() / 100;
    return value;
  }

  /// Order number of a single-order message: top-level `orderNo`, or
  /// `params.orderNo` (follower commands), or `order.orderNo` (a POS order
  /// from Flow Cloud), or for a scan (`beta/qr/...`) the order in its `raw`
  /// text. Snapshots (orders lists) have none.
  static String? orderNoOf(String topic, Object? payload) {
    if (payload is! Map) return null;
    final Object? params = payload['params'];
    final Object? order = payload['order'];
    return _id(payload['orderNo']) ??
        (params is Map ? _id(params['orderNo']) : null) ??
        (order is Map ? _id(order['orderNo']) : null) ??
        (topic.startsWith('beta/qr/') ? _id(scannedOrderNo(payload['raw'])) : null);
  }

  /// The order number in a scanned text: a cup label
  /// (`dispenserData|orderNo.seq.totSeq,pkey:X`) gives its orderNo, a
  /// receipt QR is the bare order number.
  static String? scannedOrderNo(Object? raw) {
    if (raw is! String) return null;
    final String text = raw.trim();
    if (!text.contains('|')) return text.isEmpty ? null : text;
    final String right = text.split('|')[1];
    final String orderNo = right.split(',').first.split('.').first.trim();
    return orderNo.isEmpty ? null : orderNo;
  }

  /// The payload's own `eventId`, when it has one.
  static String? eventIdOf(Object? payload) =>
      payload is Map ? _id(payload['eventId']) : null;

  static String? _id(Object? value) {
    if (value is! String || value.isEmpty || value.length > maxIdLength) {
      return null;
    }
    return value;
  }
}
