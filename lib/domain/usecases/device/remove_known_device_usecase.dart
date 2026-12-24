import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/known_device_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Removes a device from the known device list (Device Management swipe).
@injectable
class RemoveKnownDeviceUseCase extends UseCase<void, String> {
  RemoveKnownDeviceUseCase(this._repository);

  final KnownDeviceRepository _repository;

  @override
  Future<Either<BaseException, void>> call(String id) async {
    try {
      await _repository.remove(id);
      return const Right(null);
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
