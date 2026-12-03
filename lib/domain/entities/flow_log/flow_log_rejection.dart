/// A Flow Log batch Flow Manager refused for good (`REJECTED`): its logs
/// are quarantined on the hub and never sent again, and the cloud records
/// the range as a gap.
class FlowLogRejection {
  const FlowLogRejection({
    required this.firstSeq,
    required this.lastSeq,
    required this.error,
  });

  final int firstSeq;
  final int lastSeq;

  /// Flow Manager's reject reason, when the ack carries one; else empty.
  final String error;

  int get count => lastSeq - firstSeq + 1;

  @override
  String toString() => 'FlowLogRejection($firstSeq..$lastSeq $error)';
}
