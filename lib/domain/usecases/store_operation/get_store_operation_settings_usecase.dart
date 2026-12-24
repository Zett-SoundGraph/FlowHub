import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/store_operation/store_operation_settings.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/store_operation_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Reads the store operation settings (staff list, DUMP time).
@injectable
class GetStoreOperationSettingsUseCase
    extends UseCase<StoreOperationSettings, void> {
  GetStoreOperationSettingsUseCase(this._repository);

  final StoreOperationRepository _repository;

  @override
  Future<Either<BaseException, StoreOperationSettings>> call(void params) async {
    try {
      return Right(await _repository.load());
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
