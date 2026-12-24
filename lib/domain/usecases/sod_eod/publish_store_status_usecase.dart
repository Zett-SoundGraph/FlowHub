import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/sod_eod_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Params: a StoreStatus value and the day it is about.
typedef StoreStatusParams = ({String status, String? date});

/// Publishes the store status for the order channels (kiosk).
@injectable
class PublishStoreStatusUseCase extends UseCase<void, StoreStatusParams> {
  PublishStoreStatusUseCase(this._repository);

  final SodEodRepository _repository;

  @override
  Future<Either<BaseException, void>> call(StoreStatusParams params) async {
    try {
      await _repository.publishStoreStatus(params.status, params.date);
      return const Right(null);
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
