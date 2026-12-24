/// Why a cup was dumped, picked in the DUMP popup. [code] goes to the cloud;
/// [label] is what staff see. [other] comes with free text (the note).
///
/// The list is a first draft until the reasons are agreed with the store
/// team; only [other] and [notPickedUp] are fixed by the DUMP spec.
/// DUMP reason recorded for every cup of an order DUMPed at EOD (the
/// staff's EOD choice). Not one staff can pick in the popup.
const String eodDumpReasonCode = 'EOD';

enum DumpReason {
  notPickedUp('NOT_PICKED_UP', 'Not picked up in time'),
  latePickup('LATE_PICKUP', 'Customer came after the DUMP time'),
  qualityIssue('QUALITY_ISSUE', 'Quality issue'),
  other('OTHER', 'Other');

  const DumpReason(this.code, this.label);

  final String code;
  final String label;

  /// The reason with [code], or null for an unknown / missing code.
  static DumpReason? fromCode(String? code) {
    for (final DumpReason reason in values) {
      if (reason.code == code) return reason;
    }
    return null;
  }
}
