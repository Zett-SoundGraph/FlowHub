import 'package:flowhub/domain/entities/qr_routing/qr_routing_settings.dart';

/// The QR reader settings saved on this Hub (a follower saves the
/// leader's).
abstract interface class QrRoutingRepository {
  Future<QrRoutingSettings> load();

  Future<void> save(QrRoutingSettings settings);

  /// The settings after every save.
  Stream<QrRoutingSettings> get changes;
}
