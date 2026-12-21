import 'package:flowhub/domain/entities/index.dart';

/// Board contents and campaigns: what each board has (its catalog) and the
/// commands that switch what it shows.
abstract class BoardContentRepository {
  /// Every known board's catalog, by deviceId; emits on every change.
  Stream<Map<String, BoardCatalog>> watchCatalogs();

  /// The catalogs known now.
  Map<String, BoardCatalog> get catalogs;

  /// Shows [contentId] on [board] for [durationSec] (0: no limit).
  Future<void> showContent(
    BoardCatalog board, {
    required String contentId,
    required int durationSec,
  });

  /// Switches Promotion Boards to [campaignId]; only [deviceIds] when not
  /// empty, else every Promotion Board.
  Future<void> triggerPromo({
    required String campaignId,
    required int priority,
    required int durationSec,
    List<String> deviceIds = const [],
  });
}
