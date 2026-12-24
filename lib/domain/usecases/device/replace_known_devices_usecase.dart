import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/known_device_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Follower: shows the leader's device list (ids in order).
@injectable
class ReplaceKnownDevicesUseCase extends UseCase<void, List<String>> {
  ReplaceKnownDevicesUseCase(this._repository);

  final KnownDeviceRepository _repository;

  @override
  Future<Either<BaseException, void>> call(List<String> ids) async {
    try {
      await _repository.replaceAll(ids);
      return const Right(null);
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
