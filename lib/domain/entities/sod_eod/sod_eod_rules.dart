import 'package:flowhub/domain/entities/sod_eod/sod_eod_day.dart';

/// SOD / EOD date rules, kept pure so they can be tested.
///
/// SOD / EOD run on signals. The only time used is [cutoffHour], which
/// decides which day an order belongs to when a signal is missing: an order
/// before it belongs to the day before.
abstract final class SodEodRules {
  /// 05:00: no store's closing or opening runs across it.
  static const int cutoffHour = 5;

  /// The day of [time] (`yyyy-MM-dd`), counted from [cutoffHour].
  static String dateOf(DateTime time, {int cutoff = cutoffHour}) {
    final DateTime shifted = time.subtract(Duration(hours: cutoff));
    return formatDate(DateTime(shifted.year, shifted.month, shifted.day));
  }

  /// `yyyy-MM-dd`.
  static String formatDate(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  /// [raw] as `yyyy-MM-dd`, from `yyyy-MM-dd`, `yyyy/MM/dd` (Smaregi
  /// documents both for sumDate) or a full timestamp; null when it is none
  /// of these.
  static String? normalizeDate(String? raw) {
    final String value = raw?.trim() ?? '';
    final RegExpMatch? match =
        RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})').firstMatch(value);
    if (match == null) return null;
    final int year = int.parse(match.group(1)!);
    final int month = int.parse(match.group(2)!);
    final int day = int.parse(match.group(3)!);
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    return formatDate(DateTime(year, month, day));
  }

  /// The day after [date] (`yyyy-MM-dd`).
  static String nextDate(String date) {
    final DateTime parsed = DateTime.parse(date);
    return formatDate(DateTime(parsed.year, parsed.month, parsed.day + 1));
  }

  /// The date of a day opened at [now] after [last] (the latest day, closed,
  /// or null): [now]'s day, but never on or before [last] — after a closing
  /// past the cutoff, the next day is the one after it.
  static String dateForNewDay(DateTime now, SodEodDay? last) {
    final String date = dateOf(now);
    if (last == null || date.compareTo(last.date) > 0) return date;
    return nextDate(last.date);
  }

  /// Whether the open [day] is left over at [now]: [now] belongs to a later
  /// day, so [day] is closed automatically (no EOD signal came).
  static bool isLeftOver(SodEodDay day, DateTime now) =>
      day.isOpen && dateOf(now).compareTo(day.date) > 0;

  /// Whether an EOD signal for [signalDate] closes the open [day]: its date
  /// is on or after [day]'s (or the signal has none). A late EOD for a day
  /// already closed automatically never closes the next one.
  static bool eodCloses(SodEodDay day, String? signalDate) =>
      day.isOpen && (signalDate == null || day.date.compareTo(signalDate) <= 0);
}
