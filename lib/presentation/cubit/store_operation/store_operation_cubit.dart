import 'dart:async';

import 'package:flowhub/domain/entities/staff/staff.dart';
import 'package:flowhub/domain/entities/store_operation/store_operation_settings.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/usecases/store_operation/get_store_operation_settings_usecase.dart';
import 'package:flowhub/domain/usecases/store_operation/observe_store_operation_settings_usecase.dart';
import 'package:flowhub/domain/usecases/store_operation/save_store_operation_settings_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart' hide Order;

import 'store_operation_state.dart';

/// Staff Management screen, the DUMP popup's staff list, and the DUMP time
/// on the Device Setting screen. Every change is saved right away.
@injectable
class StoreOperationCubit extends Cubit<StoreOperationState> {
  StoreOperationCubit(this._getSettings, this._saveSettings, this._observe)
      : super(const StoreOperationState()) {
    // A staff list changed on another FlowHub shows here right away.
    _subscription = _observe().listen((StoreOperationSettings settings) {
      if (!isClosed) emit(state.copyWith(settings: settings));
    });
  }

  final GetStoreOperationSettingsUseCase _getSettings;
  final SaveStoreOperationSettingsUseCase _saveSettings;
  final ObserveStoreOperationSettingsUseCase _observe;
  StreamSubscription<StoreOperationSettings>? _subscription;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }

  Future<void> load() async {
    final result = await _getSettings(null);
    if (isClosed) return;
    result.fold(
      (BaseException e) => emit(state.copyWith(
        isLoaded: true,
        errorMessage: () => e.message,
      )),
      (StoreOperationSettings settings) => emit(state.copyWith(
        settings: settings,
        isLoaded: true,
        errorMessage: () => null,
      )),
    );
  }

  /// Adds a staff member named [name]; a blank or duplicate name is ignored.
  Future<void> addStaff(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (state.staff.any((Staff s) => s.name == trimmed)) return;
    final Staff staff = Staff(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
    );
    await _update(
      (StoreOperationSettings s) =>
          s.copyWith(staff: <Staff>[...s.staff, staff]),
    );
  }

  Future<void> removeStaff(String id) => _update(
        (StoreOperationSettings s) => s.copyWith(
          staff: s.staff.where((Staff staff) => staff.id != id).toList(),
        ),
      );

  /// Sets the DUMP time, kept within the allowed range.
  Future<void> setDumpAfterMinutes(int minutes) => _update(
        (StoreOperationSettings s) => s.copyWith(
          dumpAfterMinutes: minutes
              .clamp(
                StoreOperationSettings.minDumpAfterMinutes,
                StoreOperationSettings.maxDumpAfterMinutes,
              )
              .toInt(),
        ),
      );

  /// Applies [change] to the saved settings (not this screen's copy: the
  /// staff list may have just changed on another FlowHub), saves, and shows
  /// what was saved.
  Future<void> _update(
    StoreOperationSettings Function(StoreOperationSettings) change,
  ) async {
    final StoreOperationSettings current = (await _getSettings(null))
        .fold((_) => state.settings, (StoreOperationSettings s) => s);
    final result = await _saveSettings(change(current));
    if (isClosed) return;
    final BaseException? error =
        result.fold((BaseException e) => e, (_) => null);
    if (error != null) {
      emit(state.copyWith(errorMessage: () => error.message));
      return;
    }
    final StoreOperationSettings saved = (await _getSettings(null))
        .fold((_) => change(current), (StoreOperationSettings s) => s);
    if (isClosed) return;
    emit(state.copyWith(settings: saved, errorMessage: () => null));
  }
}
