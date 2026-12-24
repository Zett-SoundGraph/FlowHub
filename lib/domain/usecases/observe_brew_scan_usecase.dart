import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/repositories/order_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Brew-station scans (`beta/qr/order`) with the reader that sent them.
@injectable
class ObserveBrewScanUseCase
    extends StreamUseCase<({String raw, String source})> {
  const ObserveBrewScanUseCase(this._repository);

  final OrderRepository _repository;

  @override
  Stream<({String raw, String source})> call() => _repository.brewScanStream;
}
