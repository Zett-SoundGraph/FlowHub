/// How a day was opened (SOD) or closed (EOD).
abstract final class SodEodTrigger {
  /// SOD / EOD signal from the POS, through Flow Cloud.
  static const String signal = 'SIGNAL';

  /// SOD: the first order while no day was open (no SOD signal came).
  static const String firstOrder = 'FIRST_ORDER';

  /// EOD: no EOD signal came; closed by the next day's SOD signal or first
  /// order (autoClosed).
  static const String auto = 'AUTO';
}

/// What staff chose at EOD for the orders still in progress.
abstract final class EodOpenOrdersAction {
  /// Every cup marked DUMP; the orders leave the board.
  static const String dump = 'DUMP';

  /// The orders stay on the board into the next day.
  static const String carryOver = 'CARRY_OVER';
}

/// Store status published for the order channels (kiosk), see
/// [SodEodDay].
abstract final class StoreStatus {
  /// SOD running (device check).
  static const String preparing = 'PREPARING';
  static const String open = 'OPEN';

  /// After EOD, until the next SOD.
  static const String closed = 'CLOSED';
}

/// One device checked at SOD.
class SodDeviceCheck {
  const SodDeviceCheck({
    required this.device,
    required this.online,
    this.lastSeenAt,
  });

  /// The device id (heartbeat) or name (label printer, Caye, ...).
  final String device;
  final bool online;

  /// Its last heartbeat; null for a device checked another way.
  final DateTime? lastSeenAt;

  factory SodDeviceCheck.fromJson(Map<String, dynamic> json) => SodDeviceCheck(
        device: json['device']?.toString() ?? '',
        online: json['online'] == true,
        lastSeenAt: DateTime.tryParse(json['lastSeenAt']?.toString() ?? ''),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'device': device,
        'online': online,
        if (lastSeenAt != null) 'lastSeenAt': lastSeenAt!.toIso8601String(),
      };
}

/// Counts recorded at EOD.
class EodSummary {
  const EodSummary({
    this.finishedOrders = 0,
    this.cancelledOrders = 0,
    this.dumpedCups = 0,
    this.recalledCups = 0,
    this.openOrders = 0,
    this.unsyncedOrders,
  });

  /// Orders taken off the board at EOD: picked up or cancelled.
  final int finishedOrders;

  /// Of [finishedOrders], the cancelled ones.
  final int cancelledOrders;

  /// Cups marked DUMP among [finishedOrders].
  final int dumpedCups;

  /// Cups recalled at least once among [finishedOrders].
  final int recalledCups;

  /// Orders still in progress (NEW / BREW / CALL) at EOD: see
  /// [SodEodDay.openOrdersAction].
  final int openOrders;

  /// Orders not yet synced to Flow Manager when the EOD event went out
  /// (after waiting for the sync); null until then.
  final int? unsyncedOrders;

  EodSummary withUnsyncedOrders(int count) => EodSummary(
        finishedOrders: finishedOrders,
        cancelledOrders: cancelledOrders,
        dumpedCups: dumpedCups,
        recalledCups: recalledCups,
        openOrders: openOrders,
        unsyncedOrders: count,
      );

  factory EodSummary.fromJson(Map<String, dynamic> json) => EodSummary(
        finishedOrders: (json['finishedOrders'] as num?)?.toInt() ?? 0,
        cancelledOrders: (json['cancelledOrders'] as num?)?.toInt() ?? 0,
        dumpedCups: (json['dumpedCups'] as num?)?.toInt() ?? 0,
        recalledCups: (json['recalledCups'] as num?)?.toInt() ?? 0,
        openOrders: (json['openOrders'] as num?)?.toInt() ?? 0,
        unsyncedOrders: (json['unsyncedOrders'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'finishedOrders': finishedOrders,
        'cancelledOrders': cancelledOrders,
        'dumpedCups': dumpedCups,
        'recalledCups': recalledCups,
        'openOrders': openOrders,
        if (unsyncedOrders != null) 'unsyncedOrders': unsyncedOrders,
      };
}

/// One day of the store, from SOD to EOD, kept by the leader Hub.
class SodEodDay {
  const SodEodDay({
    required this.date,
    required this.openedAt,
    this.openedBy = SodEodTrigger.firstOrder,
    this.closedAt,
    this.closedBy,
    this.summary,
    this.openOrderNos = const <String>[],
    this.openOrdersAction,
    this.decidedAt,
    this.devices = const <SodDeviceCheck>[],
  });

  /// The day's date, `yyyy-MM-dd`.
  final String date;

  final DateTime openedAt;

  /// [SodEodTrigger] of the SOD.
  final String openedBy;

  /// Null while the day is open.
  final DateTime? closedAt;

  /// [SodEodTrigger] of the EOD.
  final String? closedBy;

  /// Recorded at EOD.
  final EodSummary? summary;

  /// orderNo of each order still in progress at EOD.
  final List<String> openOrderNos;

  /// [EodOpenOrdersAction] staff chose for [openOrderNos]; null until then.
  final String? openOrdersAction;

  final DateTime? decidedAt;

  /// The device check at SOD.
  final List<SodDeviceCheck> devices;

  bool get isOpen => closedAt == null;

  /// Closed without an EOD signal.
  bool get autoClosed => closedBy == SodEodTrigger.auto;

  /// Closed with orders in progress, and staff haven't chosen yet.
  bool get awaitsDecision =>
      !isOpen && openOrderNos.isNotEmpty && openOrdersAction == null;

  SodEodDay _copy({
    DateTime? closedAt,
    String? closedBy,
    EodSummary? summary,
    List<String>? openOrderNos,
    String? openOrdersAction,
    DateTime? decidedAt,
    List<SodDeviceCheck>? devices,
  }) =>
      SodEodDay(
        date: date,
        openedAt: openedAt,
        openedBy: openedBy,
        closedAt: closedAt ?? this.closedAt,
        closedBy: closedBy ?? this.closedBy,
        summary: summary ?? this.summary,
        openOrderNos: openOrderNos ?? this.openOrderNos,
        openOrdersAction: openOrdersAction ?? this.openOrdersAction,
        decidedAt: decidedAt ?? this.decidedAt,
        devices: devices ?? this.devices,
      );

  SodEodDay close({
    required DateTime at,
    required String by,
    required EodSummary summary,
    required List<String> openOrderNos,
  }) =>
      _copy(
        closedAt: at,
        closedBy: by,
        summary: summary,
        openOrderNos: openOrderNos,
      );

  SodEodDay decide(String action, DateTime at) =>
      _copy(openOrdersAction: action, decidedAt: at);

  SodEodDay withDevices(List<SodDeviceCheck> devices) =>
      _copy(devices: devices);

  SodEodDay withSummary(EodSummary summary) => _copy(summary: summary);

  factory SodEodDay.fromJson(Map<String, dynamic> json) {
    final Object? openOrderNos = json['openOrderNos'];
    return SodEodDay(
      date: json['date']?.toString() ?? '',
      openedAt: DateTime.tryParse(json['openedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      openedBy: json['openedBy']?.toString() ?? SodEodTrigger.firstOrder,
      closedAt: DateTime.tryParse(json['closedAt']?.toString() ?? ''),
      closedBy: json['closedBy']?.toString(),
      summary: json['summary'] is Map
          ? EodSummary.fromJson(
              Map<String, dynamic>.from(json['summary'] as Map),
            )
          : null,
      openOrderNos: openOrderNos is List
          ? <String>[for (final Object? n in openOrderNos) '$n']
          : const <String>[],
      openOrdersAction: json['openOrdersAction']?.toString(),
      decidedAt: DateTime.tryParse(json['decidedAt']?.toString() ?? ''),
      devices: json['devices'] is List
          ? <SodDeviceCheck>[
              for (final Object? d in json['devices'] as List)
                if (d is Map)
                  SodDeviceCheck.fromJson(Map<String, dynamic>.from(d)),
            ]
          : const <SodDeviceCheck>[],
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'date': date,
        'openedAt': openedAt.toIso8601String(),
        'openedBy': openedBy,
        if (closedAt != null) 'closedAt': closedAt!.toIso8601String(),
        if (closedBy != null) 'closedBy': closedBy,
        if (summary != null) 'summary': summary!.toJson(),
        if (openOrderNos.isNotEmpty) 'openOrderNos': openOrderNos,
        if (openOrdersAction != null) 'openOrdersAction': openOrdersAction,
        if (decidedAt != null) 'decidedAt': decidedAt!.toIso8601String(),
        if (devices.isNotEmpty)
          'devices': <Map<String, dynamic>>[
            for (final SodDeviceCheck d in devices) d.toJson(),
          ],
      };
}

/// What the leader keeps: the latest day, and a closed day whose open
/// orders still wait for staff's choice (the next day may already be open).
class SodEodRecord {
  const SodEodRecord({this.current, this.awaitingDecision});

  /// The latest day, open or closed; null before the first SOD.
  final SodEodDay? current;

  /// A closed day with [SodEodDay.awaitsDecision].
  final SodEodDay? awaitingDecision;

  factory SodEodRecord.fromJson(Map<String, dynamic> json) {
    SodEodDay? read(Object? value) {
      if (value is! Map) return null;
      final SodEodDay day =
          SodEodDay.fromJson(Map<String, dynamic>.from(value));
      return day.date.isEmpty ? null : day;
    }

    return SodEodRecord(
      current: read(json['current']),
      awaitingDecision: read(json['awaitingDecision']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (current != null) 'current': current!.toJson(),
        if (awaitingDecision != null)
          'awaitingDecision': awaitingDecision!.toJson(),
      };
}
