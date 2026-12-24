/// Where QR reader scans lead (Device Setting > QR Reader). Kept on the
/// leader; followers show the leader's.
/// - Brew readers: each one's machine ([brewTargets]: a machine's device id,
///   or [none]). A reader not set yet uses Caye when Caye is in the device
///   list, else [none] (FlowHubCubit._brewTargetFor).
/// - Call: [callByOrderType] off → every cup goes to the pickup table
///   (takeout and dine-in alike). On → a dine-in cup is handed over by
///   staff and never goes to the pickup table; takeout and unknown cups do.
/// - Pickup readers: always the pickup table.
/// - [pickupDefaultLanguage]: the language the pickup table uses for an
///   order that carries none (POS orders have none): its thank-you message.
///   An order's own language always wins.
class QrRoutingSettings {
  const QrRoutingSettings({
    this.brewTargets = const <String, String>{},
    this.callByOrderType = false,
    this.pickupDefaultLanguage = defaultPickupLanguage,
  });

  /// Languages the pickup table has fonts and messages for.
  static const List<String> pickupLanguages = <String>['en', 'ja', 'ko', 'zh'];
  static const String defaultPickupLanguage = 'en';

  /// A brew reader that sends nothing to a machine.
  static const String none = 'none';

  final Map<String, String> brewTargets;
  final bool callByOrderType;
  final String pickupDefaultLanguage;

  QrRoutingSettings withBrewTarget(String readerId, String target) =>
      QrRoutingSettings(
        brewTargets: <String, String>{...brewTargets, readerId: target},
        callByOrderType: callByOrderType,
        pickupDefaultLanguage: pickupDefaultLanguage,
      );

  QrRoutingSettings withCallByOrderType(bool value) => QrRoutingSettings(
        brewTargets: brewTargets,
        callByOrderType: value,
        pickupDefaultLanguage: pickupDefaultLanguage,
      );

  QrRoutingSettings withPickupDefaultLanguage(String value) =>
      QrRoutingSettings(
        brewTargets: brewTargets,
        callByOrderType: callByOrderType,
        pickupDefaultLanguage: value,
      );

  factory QrRoutingSettings.fromJson(Map<String, dynamic> json) {
    final Object? brew = json['brewTargets'];
    return QrRoutingSettings(
      brewTargets: <String, String>{
        if (brew is Map)
          for (final MapEntry<Object?, Object?> e in brew.entries)
            if (e.key != null && e.value != null)
              e.key.toString(): e.value.toString(),
      },
      callByOrderType: json['callByOrderType'] == true,
      pickupDefaultLanguage: pickupLanguages
              .contains(json['pickupDefaultLanguage']?.toString())
          ? json['pickupDefaultLanguage'].toString()
          : defaultPickupLanguage,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'brewTargets': brewTargets,
        'callByOrderType': callByOrderType,
        'pickupDefaultLanguage': pickupDefaultLanguage,
      };

  @override
  bool operator ==(Object other) {
    if (other is! QrRoutingSettings) return false;
    if (other.callByOrderType != callByOrderType) return false;
    if (other.pickupDefaultLanguage != pickupDefaultLanguage) return false;
    if (other.brewTargets.length != brewTargets.length) return false;
    for (final MapEntry<String, String> e in brewTargets.entries) {
      if (other.brewTargets[e.key] != e.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        callByOrderType,
        pickupDefaultLanguage,
        Object.hashAllUnordered(
          brewTargets.entries.map((MapEntry<String, String> e) => '${e.key}=${e.value}'),
        ),
      );
}
