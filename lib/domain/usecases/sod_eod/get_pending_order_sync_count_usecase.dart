import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/order_store_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// How many orders still wait to be synced to Flow Manager (EOD waits for
/// them).
@injectable
class GetPendingOrderSyncCountUseCase extends UseCase<int, void> {
  GetPendingOrderSyncCountUseCase(this._repository);

  final OrderStoreRepository _repository;

  @override
  Future<Either<BaseException, int>> call(void params) async {
    try {
      return Right(await _repository.pendingSyncCount());
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
