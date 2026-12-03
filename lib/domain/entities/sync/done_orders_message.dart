import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flowhub/domain/entities/order/order.dart';

part 'done_orders_message.freezed.dart';
part 'done_orders_message.g.dart';

/// Payload for `beta/flowhub/leader/done` — DONE orders sent to followers
/// apart from `leader/update` (which carries only unfinished orders plus
/// [LeaderUpdateMessage.doneCount]/[LeaderUpdateMessage.doneDigest]), so
/// the DONE backlog never has to fit in one message.
///
/// Interim scheme until the local broker's size limit is raised; the
/// follower sync may be redesigned.
@freezed
abstract class DoneOrdersMessage with _$DoneOrdersMessage {
  const factory DoneOrdersMessage({
    // 'append': orders that just became DONE, added to the follower's list.
    // 'resync': one part of the leader's full DONE list (asked for with the
    // `done_resync` follower request); the follower replaces its list once
    // every part of [batchId] has arrived.
    @Default(DoneOrdersMessage.append) String mode,
    @Default('') String batchId,
    @Default(1) int part,
    @Default(1) int parts,
    @Default([]) List<Order> orders,
  }) = _DoneOrdersMessage;

  factory DoneOrdersMessage.fromJson(Map<String, dynamic> json) =>
      _$DoneOrdersMessageFromJson(json);

  static const String append = 'append';
  static const String resync = 'resync';
}
