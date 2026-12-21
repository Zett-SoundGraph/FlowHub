import 'package:flowhub/domain/entities/index.dart';

/// Reads a `beta/board/{deviceId}/catalog` payload; missing or wrongly
/// typed fields fall back to empty values, and entries without an id are
/// dropped.
class BoardCatalogMapper {
  BoardCatalogMapper._();

  static BoardCatalog fromJson(String deviceId, Map<String, dynamic> json) {
    return BoardCatalog(
      // The topic's deviceId is the address commands go to.
      deviceId: deviceId,
      deviceName: _str(json['deviceName']),
      deviceType: _str(json['deviceType']),
      updatedAt: DateTime.tryParse(_str(json['updatedAt'])),
      campaigns: [
        for (final Object? c in _list(json['campaigns']))
          if (c is Map && _str(c['campaignId']).isNotEmpty)
            BoardCampaign(
              campaignId: _str(c['campaignId']),
              name: _str(c['name']),
              durationSec: _int(c['durationSec']),
            ),
      ],
      contents: [
        for (final Object? c in _list(json['contents']))
          if (c is Map && _str(c['contentId']).isNotEmpty)
            BoardContent(
              contentId: _str(c['contentId']),
              name: _str(c['name']),
            ),
      ],
    );
  }

  static String _str(Object? v) => v?.toString() ?? '';

  static int _int(Object? v) =>
      v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

  static List<Object?> _list(Object? v) => v is List ? v : const [];
}
