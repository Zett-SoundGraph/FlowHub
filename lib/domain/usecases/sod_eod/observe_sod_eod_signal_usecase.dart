import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/entities/sod_eod/sod_eod_signal.dart';
import 'package:flowhub/domain/repositories/sod_eod_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// SOD / EOD signals from Flow Cloud.
@injectable
class ObserveSodEodSignalUseCase extends StreamUseCase<SodEodSignal> {
  const ObserveSodEodSignalUseCase(this._repository);

  final SodEodRepository _repository;

  @override
  Stream<SodEodSignal> call() => _repository.signals;
}
