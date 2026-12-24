import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/sod_eod/sod_eod_day.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/sod_eod_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Params: `SOD` / `EOD` and the day it is about.
typedef SodEodEventParams = ({String event, SodEodDay day});

/// Sends an SOD / EOD event to Flow Cloud; Right(false) when not connected.
@injectable
class PublishSodEodEventUseCase extends UseCase<bool, SodEodEventParams> {
  PublishSodEodEventUseCase(this._repository);

  final SodEodRepository _repository;

  @override
  Future<Either<BaseException, bool>> call(SodEodEventParams params) async {
    try {
      return Right(await _repository.publishEvent(params.event, params.day));
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
