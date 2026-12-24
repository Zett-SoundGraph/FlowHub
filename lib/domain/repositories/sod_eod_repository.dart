import 'package:flowhub/domain/entities/sod_eod/sod_eod_day.dart';
import 'package:flowhub/domain/entities/sod_eod/sod_eod_signal.dart';

/// SOD / EOD, leader only: the days kept on this Hub, the POS signals from
/// Flow Cloud, and the SOD / EOD events sent back to it.
abstract class SodEodRepository {
  Future<SodEodRecord> load();

  Future<void> save(SodEodRecord record);

  /// SOD / EOD signals for this Hub.
  Stream<SodEodSignal> get signals;

  /// Sends an SOD or EOD event ([event]: `SOD` / `EOD`) for [day] to Flow
  /// Cloud; false when not connected.
  Future<bool> publishEvent(String event, SodEodDay day);

  /// Publishes the store status ([StoreStatus]) for the order channels
  /// (kiosk) on the local broker, retained.
  Future<void> publishStoreStatus(String status, String? date);
}
