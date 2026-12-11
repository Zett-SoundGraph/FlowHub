import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/repositories/order_repository.dart';

typedef PublishDoneOrdersParams = ({
  String mode,
  String batchId,
  List<Order> orders,
});

/// Leader-only: sends DONE orders to followers (see DoneOrdersMessage).
@injectable
class PublishDoneOrdersUseCase {
  final OrderRepository _orderRepository;
  const PublishDoneOrdersUseCase(this._orderRepository);
  Future<void> call(PublishDoneOrdersParams params) =>
      _orderRepository.publishDoneOrders(
        mode: params.mode,
        batchId: params.batchId,
        orders: params.orders,
      );
}
