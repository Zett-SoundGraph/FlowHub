import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/entities/device/known_device.dart';
import 'package:flowhub/domain/repositories/known_device_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// The known device list now, then after every change.
@injectable
class ObserveKnownDevicesUseCase extends StreamUseCase<List<KnownDevice>> {
  const ObserveKnownDevicesUseCase(this._repository);

  final KnownDeviceRepository _repository;

  @override
  Stream<List<KnownDevice>> call() async* {
    yield await _repository.load();
    yield* _repository.changes;
  }
}
