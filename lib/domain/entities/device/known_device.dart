/// A device this FlowHub has seen connected (see KnownDeviceRepository).
class KnownDevice {
  const KnownDevice({required this.id, required this.firstSeenAt});

  /// The heartbeat deviceId, or one of [KnownDeviceIds] for a device this
  /// Hub connects to itself.
  final String id;
  final DateTime firstSeenAt;

  factory KnownDevice.fromJson(Map<String, dynamic> json) => KnownDevice(
        id: json['id']?.toString() ?? '',
        firstSeenAt: DateTime.tryParse(json['firstSeenAt']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'firstSeenAt': firstSeenAt.toIso8601String(),
      };
}

/// Ids of the devices FlowHub connects to itself (no heartbeat).
abstract final class KnownDeviceIds {
  static const String labelPrinter = 'label-printer';
  static const String caye = 'caye';
  static const String nudof = 'nudof';
  static const String wledNudof = 'wled-nudof-01';
  static const String wledCaye = 'wled-caye-01';

  static const List<String> direct = <String>[
    labelPrinter,
    caye,
    nudof,
    wledNudof,
    wledCaye,
  ];
}
