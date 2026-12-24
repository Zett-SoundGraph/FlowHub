import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/sod_eod/sod_eod_day.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/sod_eod_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Saves the SOD / EOD days.
@injectable
class SaveSodEodRecordUseCase extends UseCase<void, SodEodRecord> {
  SaveSodEodRecordUseCase(this._repository);

  final SodEodRepository _repository;

  @override
  Future<Either<BaseException, void>> call(SodEodRecord params) async {
    try {
      await _repository.save(params);
      return const Right(null);
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
