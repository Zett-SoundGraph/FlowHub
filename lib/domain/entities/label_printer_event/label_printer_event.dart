/// One event from the label printer (SRP-S200), in the order the printer
/// sent it. Sensor and printed events share one stream on purpose: "the
/// label is gone" only counts when the sensor reads empty AFTER the printer
/// reported that label printed and cut.
sealed class LabelPrinterEvent {
  const LabelPrinterEvent();
}

/// Taken sensor at the paper exit: [attached] = a label is sitting there.
/// Sent on every change, and on every status packet while a label is
/// awaiting removal (see PrinterRepository.setAwaitingDetach).
final class LabelSensorEvent extends LabelPrinterEvent {
  const LabelSensorEvent({required this.attached});

  final bool attached;
}

/// The printer finished printing and cutting the label tagged [labelId]
/// (SRP-S200 `BS FS TAKEN` response). [remaining] = labels still in the
/// printer's receive buffer.
final class LabelPrintedEvent extends LabelPrinterEvent {
  const LabelPrintedEvent({required this.labelId, required this.remaining});

  final int labelId;
  final int remaining;
}

/// Printer faults now active, empty when none — any of coverOpen, offline,
/// cutterError, recoverableError, paperEnd, paperNearEnd. Sent on change.
final class LabelPrinterFaultEvent extends LabelPrinterEvent {
  const LabelPrinterFaultEvent({required this.faults});

  final List<String> faults;
}
