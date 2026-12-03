import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/index.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Tells the pickup table an order was cancelled, so it drops the order and
/// its grid. Params: the cancelled orderNo.
@injectable
class NotifyOrderCancelledUseCase extends UseCase<bool, String> {
  final OrderRepository orderRepository;

  NotifyOrderCancelledUseCase(this.orderRepository);

  @override
  Future<Either<BaseException, bool>> call(String orderNo) async {
    try {
      return Right(await orderRepository.notifyOrderCancelled(orderNo));
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
