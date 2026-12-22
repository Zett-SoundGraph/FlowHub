import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/usecases/observe_board_catalogs_usecase.dart';
import 'package:flowhub/domain/usecases/show_board_content_usecase.dart';
import 'package:flowhub/domain/usecases/trigger_promo_usecase.dart';

import 'board_content_state.dart';

/// Board Content screen: lists the boards' catalogs, switches a board's
/// image and triggers Promotion Board campaigns.
@injectable
class BoardContentCubit extends Cubit<BoardContentState> {
  BoardContentCubit(
    this._observeCatalogs,
    this._showContent,
    this._triggerPromo,
  ) : super(const BoardContentState()) {
    _applyCatalogs(_observeCatalogs.current);
    _sub = _observeCatalogs().listen(_applyCatalogs);
  }

  final ObserveBoardCatalogsUseCase _observeCatalogs;
  final ShowBoardContentUseCase _showContent;
  final TriggerPromoUseCase _triggerPromo;
  StreamSubscription<Map<String, BoardCatalog>>? _sub;

  /// Every campaign offered by a board, once per campaignId.
  List<BoardCampaign> get campaigns {
    final Map<String, BoardCampaign> byId = {};
    for (final BoardCatalog b in state.boards) {
      for (final BoardCampaign c in b.campaigns) {
        byId.putIfAbsent(c.campaignId, () => c);
      }
    }
    return byId.values.toList();
  }

  /// Boards that have [campaignId] in their catalog.
  List<BoardCatalog> boardsWithCampaign(String campaignId) => [
        for (final BoardCatalog b in state.boards)
          if (b.campaigns.any((c) => c.campaignId == campaignId)) b,
      ];

  void _applyCatalogs(Map<String, BoardCatalog> catalogs) {
    if (isClosed) return;
    final List<BoardCatalog> boards = catalogs.values.toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    // Drop picks the boards no longer offer.
    final Map<String, String> selected = {
      for (final MapEntry<String, String> e in state.selectedContent.entries)
        if (catalogs[e.key]?.contents.any((c) => c.contentId == e.value) ??
            false)
          e.key: e.value,
    };
    final bool campaignKept = state.selectedCampaignId != null &&
        boards.any((b) =>
            b.campaigns.any((c) => c.campaignId == state.selectedCampaignId));
    emit(state.copyWith(
      boards: boards,
      selectedContent: selected,
      selectedCampaignId: campaignKept ? state.selectedCampaignId : null,
      promoTargets: state.promoTargets.where(catalogs.containsKey).toSet(),
    ));
  }

  void selectContent(String deviceId, String contentId) => emit(state.copyWith(
      selectedContent: {...state.selectedContent, deviceId: contentId}));

  void selectContentDuration(int seconds) =>
      emit(state.copyWith(contentDurationSec: seconds));

  void selectCampaign(String campaignId) => emit(state.copyWith(
      selectedCampaignId: campaignId, promoTargets: const <String>{}));

  void togglePromoTarget(String deviceId) {
    final Set<String> targets = {...state.promoTargets};
    if (!targets.remove(deviceId)) targets.add(deviceId);
    emit(state.copyWith(promoTargets: targets));
  }

  void selectPromoPriority(int priority) =>
      emit(state.copyWith(promoPriority: priority));

  void selectPromoDuration(int seconds) =>
      emit(state.copyWith(promoDurationSec: seconds));

  static const String _notConnected =
      'the local MQTT broker is not connected. Try again.';

  Future<void> applyContent(BoardCatalog board) async {
    final String? contentId = state.selectedContent[board.deviceId];
    if (contentId == null || state.isSending) return;
    emit(state.copyWith(isSending: true));
    try {
      final bool sent = await _showContent(board,
          contentId: contentId, durationSec: state.contentDurationSec);
      if (!isClosed) {
        emit(state.copyWith(
            lastSent: sent
                ? 'Sent to ${board.displayName}: $contentId'
                    '${_durationLabel(state.contentDurationSec)}'
                : 'Not sent to ${board.displayName}: $_notConnected'));
      }
    } finally {
      if (!isClosed) emit(state.copyWith(isSending: false));
    }
  }

  Future<void> triggerPromo() async {
    final String? campaignId = state.selectedCampaignId;
    if (campaignId == null || state.isSending) return;
    emit(state.copyWith(isSending: true));
    try {
      final bool sent = await _triggerPromo(
        campaignId: campaignId,
        priority: state.promoPriority,
        durationSec: state.promoDurationSec,
        deviceIds: state.promoTargets.toList(),
      );
      if (!isClosed) {
        final String to = state.promoTargets.isEmpty
            ? 'all Promotion Boards'
            : '${state.promoTargets.length} board(s)';
        emit(state.copyWith(
            lastSent: sent
                ? 'Campaign $campaignId sent to $to'
                    '${_durationLabel(state.promoDurationSec)}'
                : 'Campaign $campaignId not sent: $_notConnected'));
      }
    } finally {
      if (!isClosed) emit(state.copyWith(isSending: false));
    }
  }

  static String _durationLabel(int seconds) =>
      seconds == 0 ? '' : ' (${seconds}s)';

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
