import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/sod_eod/sod_eod_day.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/sod_eod_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Reads the SOD / EOD days kept on this Hub.
@injectable
class GetSodEodRecordUseCase extends UseCase<SodEodRecord, void> {
  GetSodEodRecordUseCase(this._repository);

  final SodEodRepository _repository;

  @override
  Future<Either<BaseException, SodEodRecord>> call(void params) async {
    try {
      return Right(await _repository.load());
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
