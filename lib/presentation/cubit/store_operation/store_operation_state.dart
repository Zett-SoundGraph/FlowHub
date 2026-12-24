import 'package:flowhub/domain/entities/staff/staff.dart';
import 'package:flowhub/domain/entities/store_operation/store_operation_settings.dart';

class StoreOperationState {
  const StoreOperationState({
    this.settings = const StoreOperationSettings(),
    this.isLoaded = false,
    this.errorMessage,
  });

  final StoreOperationSettings settings;

  /// False until the saved settings were read once.
  final bool isLoaded;

  /// The last load / save failure, shown on the screen; null when fine.
  final String? errorMessage;

  List<Staff> get staff => settings.staff;
  int get dumpAfterMinutes => settings.dumpAfterMinutes;

  StoreOperationState copyWith({
    StoreOperationSettings? settings,
    bool? isLoaded,
    String? Function()? errorMessage,
  }) =>
      StoreOperationState(
        settings: settings ?? this.settings,
        isLoaded: isLoaded ?? this.isLoaded,
        errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
