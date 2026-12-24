import 'package:flowhub/domain/entities/sod_eod/sod_eod_rules.dart';
import 'package:flowhub/domain/entities/sod_eod/sod_eod_signal.dart';

/// Reads one `sod-eod` payload from Flow Cloud.
///
/// Provisional format, until agreed with the server: `messageType` (SOD /
/// EOD; EOD when absent), `action` (executed when absent), `date` or
/// `sumDate` (`yyyy-MM-dd` or `yyyy/MM/dd`), `source`, `messageId`. The raw
/// Smaregi closing webhook (`ids: [{sumDate, ...}]`) is read too.
abstract final class SodEodSignalParser {
  static SodEodSignal parse(Map<String, dynamic> json) {
    String? date = SodEodRules.normalizeDate(
      (json['date'] ?? json['sumDate'])?.toString(),
    );
    final Object? ids = json['ids'];
    if (date == null && ids is List) {
      // Several cash drawers can close the same store day: the latest date.
      for (final Object? id in ids) {
        if (id is! Map) continue;
        final String? d = SodEodRules.normalizeDate(id['sumDate']?.toString());
        if (d != null && (date == null || d.compareTo(date) > 0)) date = d;
      }
    }
    return SodEodSignal(
      type: (json['messageType'] ?? json['type'] ?? SodEodSignal.eod)
          .toString()
          .toUpperCase(),
      action: (json['action'] ?? SodEodSignal.actionExecuted)
          .toString()
          .toLowerCase(),
      date: date,
      source: json['source']?.toString(),
      messageId: json['messageId']?.toString(),
    );
  }
}
