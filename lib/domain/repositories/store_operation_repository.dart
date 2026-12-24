import 'package:flowhub/domain/entities/store_operation/store_operation_settings.dart';

/// Store operation settings (staff list, DUMP time) saved on this Hub. The
/// staff list is shared with the other FlowHubs (a leader and a follower
/// can swap roles, so both must know it).
abstract interface class StoreOperationRepository {
  /// The saved settings, or the defaults when nothing was saved yet.
  Future<StoreOperationSettings> load();

  /// Saves [settings]; later [load] calls return them.
  Future<void> save(StoreOperationSettings settings);

  /// The settings after a staff list change from another FlowHub.
  Stream<StoreOperationSettings> get changes;
}
