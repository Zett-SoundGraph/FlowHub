/// Why a cup was recalled (remade), picked in the RECALL popup. [code] goes
/// to the cloud; [label] is what staff see. [other] comes with free text
/// (the note).
///
/// From the RECALL thread: preparation error, option error, foreign object,
/// spilled by staff, customer request, plus a remake for a customer who
/// came after the DUMP time.
enum RecallReason {
  wrongPreparation('WRONG_PREPARATION', 'Made incorrectly'),
  wrongOption('WRONG_OPTION', 'Wrong option'),
  foreignObject('FOREIGN_OBJECT', 'Foreign object'),
  spilledByStaff('SPILLED_BY_STAFF', 'Spilled by staff'),
  customerRequest('CUSTOMER_REQUEST', 'Customer request'),
  latePickup('LATE_PICKUP', 'Customer came after the DUMP time'),
  other('OTHER', 'Other');

  const RecallReason(this.code, this.label);

  final String code;
  final String label;

  /// The reason with [code], or null for an unknown / missing code.
  static RecallReason? fromCode(String? code) {
    for (final RecallReason reason in values) {
      if (reason.code == code) return reason;
    }
    return null;
  }
}
