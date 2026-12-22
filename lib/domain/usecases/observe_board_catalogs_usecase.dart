import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/repositories/board_content_repository.dart';

/// The boards' catalogs (contents and campaigns), starting with the ones
/// known now.
@injectable
class ObserveBoardCatalogsUseCase {
  final BoardContentRepository _repository;

  const ObserveBoardCatalogsUseCase(this._repository);

  Map<String, BoardCatalog> get current => _repository.catalogs;

  Stream<Map<String, BoardCatalog>> call() => _repository.watchCatalogs();
}
