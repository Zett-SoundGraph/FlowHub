import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/entities/qr_routing/qr_routing_settings.dart';
import 'package:flowhub/domain/repositories/qr_routing_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// The QR reader settings now, then after every save.
@injectable
class ObserveQrRoutingUseCase extends StreamUseCase<QrRoutingSettings> {
  const ObserveQrRoutingUseCase(this._repository);

  final QrRoutingRepository _repository;

  @override
  Stream<QrRoutingSettings> call() async* {
    yield await _repository.load();
    yield* _repository.changes;
  }
}
