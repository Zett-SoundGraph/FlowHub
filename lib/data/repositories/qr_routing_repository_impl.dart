import 'dart:async';

import 'package:flowhub/data/sources/local/qr_routing_data_source.dart';
import 'package:flowhub/domain/entities/qr_routing/qr_routing_settings.dart';
import 'package:flowhub/domain/repositories/qr_routing_repository.dart';
import 'package:injectable/injectable.dart' hide Order;

/// Keeps the settings in memory after the first read.
@Singleton(as: QrRoutingRepository)
class QrRoutingRepositoryImpl implements QrRoutingRepository {
  QrRoutingRepositoryImpl(this._dataSource);

  final IQrRoutingDataSource _dataSource;
  final StreamController<QrRoutingSettings> _changes =
      StreamController<QrRoutingSettings>.broadcast();

  QrRoutingSettings? _cached;

  @override
  Stream<QrRoutingSettings> get changes => _changes.stream;

  @override
  Future<QrRoutingSettings> load() async {
    final QrRoutingSettings? cached = _cached;
    if (cached != null) {
      return cached;
    }
    final Map<String, dynamic>? json = await _dataSource.read();
    final QrRoutingSettings settings = json == null
        ? const QrRoutingSettings()
        : QrRoutingSettings.fromJson(json);
    _cached = settings;
    return settings;
  }

  @override
  Future<void> save(QrRoutingSettings settings) async {
    await _dataSource.write(settings.toJson());
    _cached = settings;
    _changes.add(settings);
  }
}
