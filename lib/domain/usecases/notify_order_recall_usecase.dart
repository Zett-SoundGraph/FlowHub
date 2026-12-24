import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/index.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Params of [NotifyOrderRecallUseCase]: the order's display number (the
/// one ORDER_READY carried), the recalled cup's number (from 1) and menu.
typedef OrderRecallParams = ({String orderNo, int seq, String menuName});

/// Tells the pickup table a cup was recalled to be remade (ORDER_RECALL).
@injectable
class NotifyOrderRecallUseCase extends UseCase<bool, OrderRecallParams> {
  final OrderRepository orderRepository;

  NotifyOrderRecallUseCase(this.orderRepository);

  @override
  Future<Either<BaseException, bool>> call(OrderRecallParams params) async {
    try {
      return Right(await orderRepository.notifyOrderRecall(
        params.orderNo,
        params.seq,
        params.menuName,
      ));
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}
