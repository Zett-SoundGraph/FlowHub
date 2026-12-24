import 'package:flowhub/domain/entities/device/known_device.dart';

/// The devices this FlowHub has seen connected, in the order they were
/// first seen. Kept on this Hub until staff remove one (or the app is
/// reinstalled), so Device Management lists only the store's devices.
abstract interface class KnownDeviceRepository {
  Future<List<KnownDevice>> load();

  /// Adds [id] when it is not listed yet. A device staff removed comes
  /// back only with [connectedNow] (it was just seen actually connecting),
  /// not from a status that may be left over on the broker.
  Future<void> register(String id, {required bool connectedNow});

  /// Removes [id] (staff swiped it away).
  Future<void> remove(String id);

  /// Follower: replaces the list with the leader's [ids] (in order).
  Future<void> replaceAll(List<String> ids);

  /// The list after every change.
  Stream<List<KnownDevice>> get changes;
}
