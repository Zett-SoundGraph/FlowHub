/// What a board can show, from its `beta/board/{deviceId}/catalog`: the
/// campaigns and contents it has downloaded, so FlowHub only offers ids the
/// board has.
class BoardCatalog {
  const BoardCatalog({
    required this.deviceId,
    required this.deviceName,
    this.deviceType = '',
    this.updatedAt,
    this.campaigns = const [],
    this.contents = const [],
  });

  /// Device type the pickup table adds to its catalog; boards leave it out.
  static const String pickupTableType = 'pickupTable';

  final String deviceId;
  final String deviceName;
  final String deviceType;
  final DateTime? updatedAt;
  final List<BoardCampaign> campaigns;
  final List<BoardContent> contents;

  /// The pickup table takes its content on beta/flowhub/pickuptable
  /// (SET_CONTENT) instead of board/{deviceId}/content.
  bool get isPickupTable => deviceType == pickupTableType;

  /// The board's name for display: deviceName, else deviceId.
  String get displayName => deviceName.isNotEmpty ? deviceName : deviceId;
}

/// A campaign a Promotion Board can switch to (beta/flowhub/promo/trigger).
class BoardCampaign {
  const BoardCampaign({
    required this.campaignId,
    required this.name,
    this.durationSec = 0,
  });

  final String campaignId;
  final String name;
  final int durationSec;

  String get displayName => name.isNotEmpty ? name : campaignId;
}

/// An image a board can show (beta/flowhub/board/{deviceId}/content).
class BoardContent {
  const BoardContent({required this.contentId, required this.name});

  final String contentId;
  final String name;

  String get displayName => name.isNotEmpty ? name : contentId;
}
