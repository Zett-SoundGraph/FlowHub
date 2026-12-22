import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/repositories/board_content_repository.dart';

/// Switches Promotion Boards to a campaign now; false when not sent.
@injectable
class TriggerPromoUseCase {
  final BoardContentRepository _repository;

  const TriggerPromoUseCase(this._repository);

  Future<bool> call({
    required String campaignId,
    required int priority,
    required int durationSec,
    List<String> deviceIds = const [],
  }) =>
      _repository.triggerPromo(
        campaignId: campaignId,
        priority: priority,
        durationSec: durationSec,
        deviceIds: deviceIds,
      );
}
