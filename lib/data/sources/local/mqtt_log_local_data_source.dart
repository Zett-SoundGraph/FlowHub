import 'dart:io';

import 'package:flowhub/core/utils/cloud_format.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/models/mqtt_log/mqtt_log_row_raw.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Rows removed by [IMqttLogLocalDataSource.deleteRecordedBefore].
typedef MqttLogPruneResult = ({int count, int? firstSeq, int? lastSeq});

/// The leader's local MQTT log buffer (SQLite, its own database file).
///
/// - Every recorded log gets the next `seq` of one counter (SQLite
///   AUTOINCREMENT): a value is never handed out twice, even after rows are
///   deleted.
/// - `stream_epoch` is a UUID created together with the database, so a
///   wiped or recreated buffer starts a new stream at seq 1.
abstract interface class IMqttLogLocalDataSource {
  /// This buffer's stream_epoch.
  Future<String> streamEpoch();

  /// Appends [entry] as pending; returns its seq.
  Future<int> append(MqttLogEntryRaw entry);

  /// Pending rows, lowest seq first, at most [limit].
  Future<List<MqttLogRowRaw>> pending({required int limit});

  /// In-flight rows, lowest seq first.
  Future<List<MqttLogRowRaw>> inFlight();

  /// Puts the pending rows [firstSeq]..[lastSeq] in flight as [batchId].
  Future<void> markInFlight(int firstSeq, int lastSeq, String batchId);

  /// Deletes the in-flight rows [firstSeq]..[lastSeq] of [batchId] (stored
  /// by Flow Manager); rows in any other state or batch are kept.
  /// Returns how many.
  Future<int> deleteRange(int firstSeq, int lastSeq, String batchId);

  /// Quarantines the in-flight rows [firstSeq]..[lastSeq] of [batchId];
  /// rows in any other state or batch are kept. Returns how many.
  Future<int> quarantine(int firstSeq, int lastSeq, String batchId);

  /// Deletes every row recorded before [cutoff], whatever its state.
  Future<MqttLogPruneResult> deleteRecordedBefore(DateTime cutoff);
}

@Singleton(as: IMqttLogLocalDataSource)
class MqttLogLocalDataSource implements IMqttLogLocalDataSource {
  MqttLogLocalDataSource() : _openDatabase = _openDefault;

  /// [open] gives the database (e.g. in memory).
  @visibleForTesting
  MqttLogLocalDataSource.withDatabase(Future<Database> Function() open)
    : _openDatabase = open;

  static const String _tag = 'MqttLogBuffer';
  static const String _fileName = 'flowhub_mqtt_log.db';
  static const int _schemaVersion = 1;
  static const String _keyStreamEpoch = 'stream_epoch';

  final Future<Database> Function() _openDatabase;
  Future<Database>? _database;
  String? _epoch;

  Future<Database> get _db => _database ??= _openDatabase();

  static Future<Database> _openDefault() async {
    final Directory dir = await getApplicationSupportDirectory();
    return openDatabase(
      '${dir.path}${Platform.pathSeparator}$_fileName',
      version: _schemaVersion,
      onCreate: (Database db, int version) => createSchema(db),
    );
  }

  /// Creates the tables (schema version 1).
  @visibleForTesting
  static Future<void> createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mqtt_logs (
        seq INTEGER PRIMARY KEY AUTOINCREMENT,
        recorded_at INTEGER NOT NULL,
        timestamp TEXT NOT NULL,
        topic TEXT NOT NULL,
        order_no TEXT,
        event_id TEXT,
        payload TEXT NOT NULL,
        state INTEGER NOT NULL DEFAULT 0,
        batch_id TEXT
      )''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_mqtt_logs_state '
      'ON mqtt_logs (state, seq)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_mqtt_logs_recorded '
      'ON mqtt_logs (recorded_at)',
    );
    await db.execute('''
      CREATE TABLE IF NOT EXISTS log_state (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )''');
  }

  /// The stored stream_epoch; a new one when there is none (a new buffer).
  @override
  Future<String> streamEpoch() async {
    final String? cached = _epoch;
    if (cached != null) return cached;
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      'log_state',
      where: 'key = ?',
      whereArgs: <Object?>[_keyStreamEpoch],
    );
    String? epoch = rows.isEmpty ? null : rows.first['value'] as String?;
    if (epoch == null || epoch.isEmpty) {
      epoch = CloudFormat.uuidV4();
      await db.insert('log_state', <String, Object?>{
        'key': _keyStreamEpoch,
        'value': epoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      Log.i(_tag, 'New log stream $epoch');
    }
    return _epoch = epoch;
  }

  @override
  Future<int> append(MqttLogEntryRaw entry) async {
    final Database db = await _db;
    return db.insert('mqtt_logs', entry.toRow());
  }

  @override
  Future<List<MqttLogRowRaw>> pending({required int limit}) =>
      _byState(MqttLogState.pending, limit: limit);

  @override
  Future<List<MqttLogRowRaw>> inFlight() => _byState(MqttLogState.inFlight);

  Future<List<MqttLogRowRaw>> _byState(MqttLogState state, {int? limit}) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      'mqtt_logs',
      where: 'state = ?',
      whereArgs: <Object?>[state.code],
      orderBy: 'seq',
      limit: limit,
    );
    return rows.map(MqttLogRowRaw.fromRow).toList();
  }

  @override
  Future<void> markInFlight(int firstSeq, int lastSeq, String batchId) async {
    final Database db = await _db;
    await db.update(
      'mqtt_logs',
      <String, Object?>{
        'state': MqttLogState.inFlight.code,
        'batch_id': batchId,
      },
      where: 'state = ? AND seq BETWEEN ? AND ?',
      whereArgs: <Object?>[MqttLogState.pending.code, firstSeq, lastSeq],
    );
  }

  @override
  Future<int> deleteRange(int firstSeq, int lastSeq, String batchId) async {
    final Database db = await _db;
    return db.delete(
      'mqtt_logs',
      where: _inFlightBatch,
      whereArgs: _inFlightBatchArgs(firstSeq, lastSeq, batchId),
    );
  }

  @override
  Future<int> quarantine(int firstSeq, int lastSeq, String batchId) async {
    final Database db = await _db;
    return db.update(
      'mqtt_logs',
      <String, Object?>{'state': MqttLogState.quarantined.code},
      where: _inFlightBatch,
      whereArgs: _inFlightBatchArgs(firstSeq, lastSeq, batchId),
    );
  }

  /// Only the in-flight rows of one batch, so an ack never touches rows
  /// that were not sent (pending) or belong to another batch.
  static const String _inFlightBatch =
      'state = ? AND batch_id = ? AND seq BETWEEN ? AND ?';

  static List<Object?> _inFlightBatchArgs(
    int firstSeq,
    int lastSeq,
    String batchId,
  ) => <Object?>[MqttLogState.inFlight.code, batchId, firstSeq, lastSeq];

  @override
  Future<MqttLogPruneResult> deleteRecordedBefore(DateTime cutoff) async {
    final Database db = await _db;
    final int ms = cutoff.millisecondsSinceEpoch;
    return db.transaction((Transaction txn) async {
      final List<Map<String, Object?>> range = await txn.rawQuery(
        'SELECT COUNT(*) AS n, MIN(seq) AS lo, MAX(seq) AS hi '
        'FROM mqtt_logs WHERE recorded_at < ?',
        <Object?>[ms],
      );
      final int count = (range.first['n'] as int?) ?? 0;
      if (count == 0) {
        return (count: 0, firstSeq: null, lastSeq: null);
      }
      await txn.delete(
        'mqtt_logs',
        where: 'recorded_at < ?',
        whereArgs: <Object?>[ms],
      );
      return (
        count: count,
        firstSeq: range.first['lo'] as int?,
        lastSeq: range.first['hi'] as int?,
      );
    });
  }
}
