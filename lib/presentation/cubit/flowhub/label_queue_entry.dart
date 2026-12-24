/// Where a label is in the label printer queue (Label Queue screen).
enum LabelQueueStatus {
  /// Printed, but its removal was not seen yet: the next label waits for it.
  waitingRemoval,

  /// Being sent to the printer right now.
  printing,

  /// Not printed yet.
  queued,
}

/// One label in the label printer queue, as the Label Queue screen lists
/// it: the order's display number, the cups on the label and their menus.
class LabelQueueEntry {
  const LabelQueueEntry({
    required this.orderNo,
    required this.subItemIndex,
    required this.displayNo,
    required this.cups,
    required this.menus,
    required this.status,
  });

  /// The order's unique orderNo (the key; never shown).
  final String orderNo;

  /// The label's first item index (see Order.labelGroups).
  final int subItemIndex;

  /// The number people see (POS displayNo, else orderNo).
  final String displayNo;

  /// The cup numbers on the label out of the order's total, e.g. `02/03`,
  /// or `02-03/04` for two food items on one label.
  final String cups;

  /// The menus on the label.
  final List<String> menus;

  final LabelQueueStatus status;

  /// Whether [other] is the same label job in the same place.
  bool sameJob(LabelQueueEntry other) =>
      orderNo == other.orderNo &&
      subItemIndex == other.subItemIndex &&
      status == other.status;
}
