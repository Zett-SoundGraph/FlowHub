import 'package:injectable/injectable.dart';
import 'package:flowhub/core/constants/network.dart';
import 'package:flowhub/data/mappers/board_catalog_mapper.dart';
import 'package:flowhub/data/sources/remote/mqtt_data_source.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/repositories/board_content_repository.dart';

@Singleton(as: BoardContentRepository)
class BoardContentRepositoryImpl implements BoardContentRepository {
  BoardContentRepositoryImpl(this._mqtt);

  final IMqttDataSource _mqtt;

  static Map<String, BoardCatalog> _map(Map<String, Map<String, dynamic>> raw) =>
      {
        for (final MapEntry<String, Map<String, dynamic>> e in raw.entries)
          e.key: BoardCatalogMapper.fromJson(e.key, e.value),
      };

  @override
  Stream<Map<String, BoardCatalog>> watchCatalogs() =>
      _mqtt.boardCatalogStream.map(_map);

  @override
  Map<String, BoardCatalog> get catalogs => _map(_mqtt.boardCatalogs);

  /// `<this FlowHub's deviceId>-<millis>`, like the other Flow events.
  static String _eventId() =>
      '${NetworkConstants.mqttDeviceId}-${DateTime.now().millisecondsSinceEpoch}';

  @override
  Future<bool> showContent(
    BoardCatalog board, {
    required String contentId,
    required int durationSec,
  }) {
    final Map<String, dynamic> body = {
      'eventId': _eventId(),
      'contentId': contentId,
      'durationSec': durationSec,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    };
    return board.isPickupTable
        ? _mqtt.publishPickupTableContent(body)
        : _mqtt.publishBoardContent(board.deviceId, body);
  }

  @override
  Future<bool> triggerPromo({
    required String campaignId,
    required int priority,
    required int durationSec,
    List<String> deviceIds = const [],
  }) {
    return _mqtt.publishPromoTrigger({
      'eventId': _eventId(),
      'campaignId': campaignId,
      'priority': priority,
      'durationSec': durationSec,
      if (deviceIds.isNotEmpty) 'deviceIds': deviceIds,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
