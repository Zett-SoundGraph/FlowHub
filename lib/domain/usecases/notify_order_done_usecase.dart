import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/index.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Tells the pickup table an order was moved to DONE by hand (ORDER_DONE).
/// Params: the order's display number, the same one ORDER_READY carried.
@injectable
class NotifyOrderDoneUseCase extends UseCase<bool, String> {
  final OrderRepository orderRepository;

  NotifyOrderDoneUseCase(this.orderRepository);

  @override
  Future<Either<BaseException, bool>> call(String orderNo) async {
    try {
      return Right(await orderRepository.notifyOrderDone(orderNo));
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
