/// An SOD / EOD signal from the POS, forwarded by Flow Cloud (Smaregi sends
/// only EOD, its closing 締め).
class SodEodSignal {
  const SodEodSignal({
    required this.type,
    required this.action,
    this.date,
    this.source,
    this.messageId,
  });

  static const String sod = 'SOD';
  static const String eod = 'EOD';
  static const String actionExecuted = 'executed';

  /// [sod] or [eod].
  final String type;

  /// [actionExecuted] runs it; Smaregi also sends edited / canceled (締め
  /// undone) / bulk-update for EOD, which are only logged.
  final String action;

  /// The day the signal is for, `yyyy-MM-dd` (Smaregi sumDate); null when
  /// the message has none.
  final String? date;

  /// e.g. SMAREGI.
  final String? source;

  final String? messageId;

  bool get opensDay => type == sod && action == actionExecuted;

  bool get closesDay => type == eod && action == actionExecuted;

  @override
  String toString() =>
      'SodEodSignal($type $action ${date ?? '-'} ${source ?? ''} '
      '${messageId ?? ''})';
}
