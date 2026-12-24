import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/entities/device/known_device.dart';
import 'package:flowhub/domain/usecases/device/observe_known_devices_usecase.dart';

/// Device Management's device list (the store's devices, in the order they
/// were first seen).
class KnownDevicesState {
  const KnownDevicesState({
    this.devices = const <KnownDevice>[],
    this.loaded = false,
  });

  final List<KnownDevice> devices;
  final bool loaded;
}

@injectable
class KnownDevicesCubit extends Cubit<KnownDevicesState> {
  KnownDevicesCubit(this._observe)
      : super(const KnownDevicesState()) {
    _subscription = _observe().listen(
      (List<KnownDevice> devices) =>
          emit(KnownDevicesState(devices: devices, loaded: true)),
    );
  }

  final ObserveKnownDevicesUseCase _observe;
  StreamSubscription<List<KnownDevice>>? _subscription;

  /// Takes [id] off the list shown right away (the swiped row is gone);
  /// the removal itself is [FlowHubCubitKnownDeviceActions.removeKnownDevice].
  void hide(String id) {
    emit(KnownDevicesState(
      devices: state.devices.where((KnownDevice d) => d.id != id).toList(),
      loaded: state.loaded,
    ));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
