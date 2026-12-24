import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/index.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Tells the pickup table an order passed its DUMP time (ORDER_DUMP).
/// Params: the order's display number, the same one ORDER_READY carried.
@injectable
class NotifyOrderDumpUseCase extends UseCase<bool, String> {
  final OrderRepository orderRepository;

  NotifyOrderDumpUseCase(this.orderRepository);

  @override
  Future<Either<BaseException, bool>> call(String orderNo) async {
    try {
      return Right(await orderRepository.notifyOrderDump(orderNo));
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
