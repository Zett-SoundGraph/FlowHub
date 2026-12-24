import 'dart:async';

import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/data/sources/local/known_device_data_source.dart';
import 'package:flowhub/domain/entities/device/known_device.dart';
import 'package:flowhub/domain/repositories/known_device_repository.dart';
import 'package:injectable/injectable.dart' hide Order;

/// Saved as `{devices: [...], removed: [...]}`: [removed] keeps the ids
/// staff removed, so a status left over on the broker can't bring them
/// back (see [KnownDeviceRepository.register]). Changes are saved one after
/// another.
@Singleton(as: KnownDeviceRepository)
class KnownDeviceRepositoryImpl implements KnownDeviceRepository {
  KnownDeviceRepositoryImpl(this._dataSource);

  static const String _tag = 'KnownDevices';

  final IKnownDeviceDataSource _dataSource;
  final StreamController<List<KnownDevice>> _changes =
      StreamController<List<KnownDevice>>.broadcast();

  List<KnownDevice>? _devices;
  Set<String> _removed = <String>{};
  Future<void>? _loading;
  Future<void> _saving = Future<void>.value();

  @override
  Stream<List<KnownDevice>> get changes => _changes.stream;

  Future<void> _ensureLoaded() {
    if (_devices != null) return Future<void>.value();
    return _loading ??= () async {
      final Map<String, dynamic>? json = await _dataSource.read();
      final Object? devices = json?['devices'];
      final Object? removed = json?['removed'];
      _devices = <KnownDevice>[
        if (devices is List)
          for (final Object? d in devices)
            if (d is Map) KnownDevice.fromJson(Map<String, dynamic>.from(d)),
      ].where((KnownDevice d) => d.id.isNotEmpty).toList();
      _removed = <String>{
        if (removed is List)
          for (final Object? id in removed) id.toString(),
      };
    }();
  }

  @override
  Future<List<KnownDevice>> load() async {
    await _ensureLoaded();
    return List<KnownDevice>.unmodifiable(_devices!);
  }

  @override
  Future<void> register(String id, {required bool connectedNow}) async {
    if (id.isEmpty) return;
    await _ensureLoaded();
    final List<KnownDevice> devices = _devices!;
    if (devices.any((KnownDevice d) => d.id == id)) return;
    if (_removed.contains(id) && !connectedNow) return;
    _removed.remove(id);
    devices.add(KnownDevice(id: id, firstSeenAt: DateTime.now()));
    Log.i(_tag, 'Device added: $id');
    _changed();
  }

  @override
  Future<void> remove(String id) async {
    await _ensureLoaded();
    final List<KnownDevice> devices = _devices!;
    final int before = devices.length;
    devices.removeWhere((KnownDevice d) => d.id == id);
    _removed.add(id);
    if (devices.length != before) Log.i(_tag, 'Device removed: $id');
    _changed();
  }

  @override
  Future<void> replaceAll(List<String> ids) async {
    await _ensureLoaded();
    final Map<String, KnownDevice> byId = <String, KnownDevice>{
      for (final KnownDevice d in _devices!) d.id: d,
    };
    final DateTime now = DateTime.now();
    _devices = <KnownDevice>[
      for (final String id in ids)
        if (id.isNotEmpty) byId[id] ?? KnownDevice(id: id, firstSeenAt: now),
    ];
    _changed();
  }

  void _changed() {
    _changes.add(List<KnownDevice>.unmodifiable(_devices!));
    final Map<String, dynamic> json = <String, dynamic>{
      'devices': <Map<String, dynamic>>[
        for (final KnownDevice d in _devices!) d.toJson(),
      ],
      'removed': _removed.toList(),
    };
    _saving = _saving.then((_) => _dataSource.write(json)).catchError(
          (Object e) => Log.e(_tag, 'Failed to save the known devices: $e'),
        );
  }
}
