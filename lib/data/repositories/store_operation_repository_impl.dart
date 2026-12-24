import 'dart:async';

import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/sources/local/store_operation_data_source.dart';
import 'package:flowhub/data/sources/remote/mqtt_data_source.dart';
import 'package:flowhub/domain/entities/staff/staff.dart';
import 'package:flowhub/domain/entities/store_operation/store_operation_settings.dart';
import 'package:flowhub/domain/repositories/store_operation_repository.dart';
import 'package:injectable/injectable.dart' hide Order;

/// Keeps the settings in memory after the first read, so the leader's DUMP
/// check can read them every few seconds without touching the file.
///
/// The staff list is shared between FlowHubs on the local broker
/// (`beta/flowhub/staff`, retained, with the change time): every change is
/// published, a newer list from another FlowHub replaces this one, and an
/// older one is answered with this list. When nothing came from the broker
/// shortly after connecting, this Hub's list is published.
@Singleton(as: StoreOperationRepository)
class StoreOperationRepositoryImpl implements StoreOperationRepository {
  StoreOperationRepositoryImpl(this._dataSource, this._mqtt) {
    _mqtt.staffListStream.listen((Map<String, dynamic> json) {
      _sharedSinceConnect = true;
      unawaited(_applyShared(json));
    });
    _mqtt.connectionStream.listen((bool connected) {
      if (!connected) return;
      _sharedSinceConnect = false;
      _shareCheck?.cancel();
      _shareCheck = Timer(_retainedWait, () => unawaited(_shareIfAlone()));
    });
  }

  static const String _tag = 'StoreOperation';

  /// How long to wait for the retained staff list after connecting.
  static const Duration _retainedWait = Duration(seconds: 3);

  final IStoreOperationDataSource _dataSource;
  final IMqttDataSource _mqtt;
  final StreamController<StoreOperationSettings> _changes =
      StreamController<StoreOperationSettings>.broadcast();

  StoreOperationSettings? _cached;
  bool _sharedSinceConnect = false;
  Timer? _shareCheck;

  @override
  Stream<StoreOperationSettings> get changes => _changes.stream;

  @override
  Future<StoreOperationSettings> load() async {
    final StoreOperationSettings? cached = _cached;
    if (cached != null) return cached;
    final Map<String, dynamic>? json = await _dataSource.read();
    final StoreOperationSettings settings = json == null
        ? const StoreOperationSettings()
        : StoreOperationSettings.fromJson(json);
    _cached = settings;
    return settings;
  }

  /// Saves [settings]; a changed staff list gets a new change time and is
  /// shared.
  @override
  Future<void> save(StoreOperationSettings settings) async {
    final StoreOperationSettings before = await load();
    final bool staffChanged = !_sameStaff(before.staff, settings.staff);
    final StoreOperationSettings saved = staffChanged
        ? settings.copyWith(staffUpdatedAt: DateTime.now())
        : settings;
    await _write(saved);
    if (staffChanged) _publishStaff(saved);
  }

  Future<void> _write(StoreOperationSettings settings) async {
    await _dataSource.write(settings.toJson());
    _cached = settings;
  }

  /// A staff list from the broker: newer → saved here; older → this Hub's
  /// newer list is published back.
  Future<void> _applyShared(Map<String, dynamic> json) async {
    final DateTime? remoteAt =
        DateTime.tryParse(json['updatedAt']?.toString() ?? '');
    if (remoteAt == null) return;
    final StoreOperationSettings local = await load();
    final DateTime? localAt = local.staffUpdatedAt;
    if (localAt != null && !remoteAt.isAfter(localAt)) {
      if (localAt.isAfter(remoteAt)) _publishStaff(local);
      return;
    }
    final List<Staff> staff = StoreOperationSettings.fromJson(
      <String, dynamic>{'staff': json['staff']},
    ).staff;
    final StoreOperationSettings updated =
        local.copyWith(staff: staff, staffUpdatedAt: remoteAt);
    try {
      await _write(updated);
    } catch (e) {
      Log.e(_tag, 'Shared staff list not saved: $e');
      return;
    }
    Log.i(_tag, 'Staff list updated from another FlowHub (${staff.length})');
    _changes.add(updated);
  }

  /// Nothing on the broker yet: shares this Hub's list (a list saved
  /// before sharing existed gets its change time now).
  Future<void> _shareIfAlone() async {
    if (_sharedSinceConnect) return;
    StoreOperationSettings local = await load();
    if (local.staffUpdatedAt == null) {
      if (local.staff.isEmpty) return;
      local = local.copyWith(staffUpdatedAt: DateTime.now());
      await _write(local);
    }
    _publishStaff(local);
  }

  void _publishStaff(StoreOperationSettings settings) {
    unawaited(_mqtt.publishStaffList(<String, dynamic>{
      'staff': <Map<String, dynamic>>[
        for (final Staff s in settings.staff) s.toJson(),
      ],
      'updatedAt': settings.staffUpdatedAt?.toIso8601String(),
    }));
  }

  static bool _sameStaff(List<Staff> a, List<Staff> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].name != b[i].name) return false;
    }
    return true;
  }
}
