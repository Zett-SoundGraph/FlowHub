import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/repositories/board_content_repository.dart';

/// Switches the image a board (or the pickup table) shows; false when the
/// command could not be sent.
@injectable
class ShowBoardContentUseCase {
  final BoardContentRepository _repository;

  const ShowBoardContentUseCase(this._repository);

  Future<bool> call(
    BoardCatalog board, {
    required String contentId,
    required int durationSec,
  }) =>
      _repository.showContent(board,
          contentId: contentId, durationSec: durationSec);
}
