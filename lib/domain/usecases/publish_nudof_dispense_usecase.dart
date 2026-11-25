import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/repositories/order_repository.dart';

@injectable
class PublishNudofDispenseUseCase {
  final OrderRepository _orderRepository;
  const PublishNudofDispenseUseCase(this._orderRepository);
  Future<void> call(NudofDispenseMessage message) =>
      _orderRepository.publishNudofDispense(message);
}
