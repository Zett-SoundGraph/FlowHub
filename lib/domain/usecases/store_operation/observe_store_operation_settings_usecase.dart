import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/entities/store_operation/store_operation_settings.dart';
import 'package:flowhub/domain/repositories/store_operation_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// The settings after a staff list change from another FlowHub.
@injectable
class ObserveStoreOperationSettingsUseCase
    extends StreamUseCase<StoreOperationSettings> {
  const ObserveStoreOperationSettingsUseCase(this._repository);

  final StoreOperationRepository _repository;

  @override
  Stream<StoreOperationSettings> call() => _repository.changes;
}
