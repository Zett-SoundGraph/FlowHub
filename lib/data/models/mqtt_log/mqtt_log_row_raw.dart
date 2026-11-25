/// Where a buffered log is in its trip to Flow Manager.
enum MqttLogState {
  /// Recorded, not in a batch yet.
  pending(0),

  /// In a sent batch that has no ack yet.
  inFlight(1),

  /// In a batch Flow Manager rejected: kept, never sent again.
  quarantined(2);

  const MqttLogState(this.code);

  /// Value of the `state` column.
  final int code;

  static MqttLogState fromCode(int code) => MqttLogState.values.firstWhere(
    (MqttLogState s) => s.code == code,
    orElse: () => MqttLogState.pending,
  );
}

/// One row of the local MQTT log buffer: a recorded store MQTT message.
class MqttLogRowRaw {
  const MqttLogRowRaw({
    required this.seq,
    required this.recordedAt,
    required this.timestamp,
    required this.topic,
    required this.orderNo,
    required this.eventId,
    required this.payloadJson,
    required this.state,
    required this.batchId,
  });

  factory MqttLogRowRaw.fromRow(Map<String, Object?> row) => MqttLogRowRaw(
    seq: row['seq']! as int,
    recordedAt: DateTime.fromMillisecondsSinceEpoch(row['recorded_at']! as int),
    timestamp: row['timestamp']! as String,
    topic: row['topic']! as String,
    orderNo: row['order_no'] as String?,
    eventId: row['event_id'] as String?,
    payloadJson: row['payload']! as String,
    state: MqttLogState.fromCode(row['state']! as int),
    batchId: row['batch_id'] as String?,
  );

  /// Sequence number in the buffer's stream (1, 2, 3…); never reused.
  final int seq;

  /// When the hub received the message (for the retention cutoff).
  final DateTime recordedAt;

  /// [recordedAt] in the cloud format, built once when recorded.
  final String timestamp;

  final String topic;

  /// Order number of a single-order message; null otherwise.
  final String? orderNo;

  /// The payload's own eventId, when it has one.
  final String? eventId;

  /// The recorded payload as JSON text.
  final String payloadJson;

  final MqttLogState state;

  /// Batch this row was sent in (in flight or quarantined).
  final String? batchId;
}

/// A store MQTT message to append to the buffer (it gets its seq there).
class MqttLogEntryRaw {
  const MqttLogEntryRaw({
    required this.recordedAt,
    required this.timestamp,
    required this.topic,
    required this.orderNo,
    required this.eventId,
    required this.payloadJson,
  });

  final DateTime recordedAt;
  final String timestamp;
  final String topic;
  final String? orderNo;
  final String? eventId;
  final String payloadJson;

  Map<String, Object?> toRow() => <String, Object?>{
    'recorded_at': recordedAt.millisecondsSinceEpoch,
    'timestamp': timestamp,
    'topic': topic,
    'order_no': orderNo,
    'event_id': eventId,
    'payload': payloadJson,
    'state': MqttLogState.pending.code,
  };
}
