import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/store_operation/store_operation_settings.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/store_operation_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Saves the store operation settings (staff list, DUMP time).
@injectable
class SaveStoreOperationSettingsUseCase
    extends UseCase<bool, StoreOperationSettings> {
  SaveStoreOperationSettingsUseCase(this._repository);

  final StoreOperationRepository _repository;

  @override
  Future<Either<BaseException, bool>> call(
    StoreOperationSettings params,
  ) async {
    try {
      await _repository.save(params);
      return const Right(true);
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
