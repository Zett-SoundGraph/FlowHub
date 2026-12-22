import 'package:flowhub/domain/entities/index.dart';

/// Board contents and campaigns: what each board has (its catalog) and the
/// commands that switch what it shows.
abstract class BoardContentRepository {
  /// Every known board's catalog, by deviceId; emits on every change.
  Stream<Map<String, BoardCatalog>> watchCatalogs();

  /// The catalogs known now.
  Map<String, BoardCatalog> get catalogs;

  /// Shows [contentId] on [board] for [durationSec] (0: no limit). False
  /// when the command could not be sent (broker not connected).
  Future<bool> showContent(
    BoardCatalog board, {
    required String contentId,
    required int durationSec,
  });

  /// Switches Promotion Boards to [campaignId]; only [deviceIds] when not
  /// empty, else every Promotion Board. False when not sent.
  Future<bool> triggerPromo({
    required String campaignId,
    required int priority,
    required int durationSec,
    List<String> deviceIds = const [],
  });
}
