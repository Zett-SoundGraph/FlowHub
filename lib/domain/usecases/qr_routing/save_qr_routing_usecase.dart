import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/qr_routing/qr_routing_settings.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/qr_routing_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Saves the QR reader settings.
@injectable
class SaveQrRoutingUseCase extends UseCase<void, QrRoutingSettings> {
  SaveQrRoutingUseCase(this._repository);

  final QrRoutingRepository _repository;

  @override
  Future<Either<BaseException, void>> call(QrRoutingSettings params) async {
    try {
      await _repository.save(params);
      return const Right<BaseException, void>(null);
    } catch (e) {
      return Left<BaseException, void>(exceptionHandler.handle(e));
    }
  }
}
