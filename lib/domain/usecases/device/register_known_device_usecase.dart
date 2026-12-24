import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/known_device_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// A device seen connected; see [KnownDeviceRepository.register].
typedef KnownDeviceParams = ({String id, bool connectedNow});

/// Adds a connected device to the known device list.
@injectable
class RegisterKnownDeviceUseCase extends UseCase<void, KnownDeviceParams> {
  RegisterKnownDeviceUseCase(this._repository);

  final KnownDeviceRepository _repository;

  @override
  Future<Either<BaseException, void>> call(KnownDeviceParams params) async {
    try {
      await _repository.register(
        params.id,
        connectedNow: params.connectedNow,
      );
      return const Right(null);
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
