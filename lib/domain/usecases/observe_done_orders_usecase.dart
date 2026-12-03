import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/repositories/order_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Follower-side: DONE orders from the leader (see DoneOrdersMessage).
@injectable
class ObserveDoneOrdersUseCase extends StreamUseCase<DoneOrdersMessage> {
  final OrderRepository _orderRepository;

  const ObserveDoneOrdersUseCase(this._orderRepository);

  @override
  Stream<DoneOrdersMessage> call() => _orderRepository.doneOrdersStream;
}
