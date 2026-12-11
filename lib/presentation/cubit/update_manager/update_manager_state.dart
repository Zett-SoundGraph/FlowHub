import 'package:flowhub/domain/entities/flow_installation/device_build.dart';
import 'package:flowhub/domain/entities/flow_installation/flow_app_update_progress.dart';
import 'package:flowhub/domain/entities/flow_installation/store_device.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_manager_state.freezed.dart';

/// Loading state of the Update Manager screen.
enum UpdateManagerStatus { loading, ready, error }

/// Kind of the one banner under the header.
enum UpdateBannerKind {
  /// Neutral news: an update was requested, a new release came out.
  info,

  /// An update finished.
  success,

  /// Checking for updates failed, or a request was not accepted.
  error,

  /// This tablet is offline.
  offline,
}

/// The banner under the header; [deviceId] makes "View" open that device.
class UpdateBanner {
  const UpdateBanner({required this.kind, required this.message, this.deviceId});

  final UpdateBannerKind kind;
  final String message;
  final String? deviceId;
}

@freezed
abstract class UpdateManagerState with _$UpdateManagerState {
  const factory UpdateManagerState({
    @Default(UpdateManagerStatus.loading) UpdateManagerStatus status,
    // FlowManager store ID from the device record; empty until loaded.
    @Default('') String storeId,
    @Default(<StoreDevice>[]) List<StoreDevice> devices,
    // Latest progress report per deviceId (highest seq).
    @Default(<String, FlowAppUpdateProgress>{})
    Map<String, FlowAppUpdateProgress> progress,
    // Devices whose update request is being sent right now.
    @Default(<String>{}) Set<String> requesting,
    // When the device list was last read successfully.
    DateTime? loadedAt,
    // Whether this tablet is connected to Flow Cloud.
    @Default(true) bool tabletOnline,
    // Devices whose card is open.
    @Default(<String>{}) Set<String> expanded,
    // Builds per device, read when its card opens.
    @Default(<String, List<DeviceBuild>>{})
    Map<String, List<DeviceBuild>> builds,
    // The build picked per device (update target or rollback target).
    @Default(<String, int>{}) Map<String, int> selected,
    UpdateBanner? banner,
    // Device to scroll to ("View"); [focusSeq] changes on every request.
    String? focusDeviceId,
    @Default(0) int focusSeq,
  }) = _UpdateManagerState;
}
