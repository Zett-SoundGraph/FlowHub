import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flowhub/domain/entities/index.dart';

part 'board_content_state.freezed.dart';

@freezed
abstract class BoardContentState with _$BoardContentState {
  const factory BoardContentState({
    /// Boards with a catalog, by name.
    @Default(<BoardCatalog>[]) List<BoardCatalog> boards,
    /// The content picked per board (deviceId: contentId).
    @Default(<String, String>{}) Map<String, String> selectedContent,
    /// How long a switched content stays (0: until switched again).
    @Default(0) int contentDurationSec,
    String? selectedCampaignId,
    /// Promotion Boards the campaign goes to; empty: every one.
    @Default(<String>{}) Set<String> promoTargets,
    @Default(1) int promoPriority,
    @Default(0) int promoDurationSec,
    @Default(false) bool isSending,
    /// The last command sent, shown under the buttons.
    String? lastSent,
  }) = _BoardContentState;
}
