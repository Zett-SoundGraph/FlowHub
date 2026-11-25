import 'package:freezed_annotation/freezed_annotation.dart';

part 'nudof_dispense_message.freezed.dart';
part 'nudof_dispense_message.g.dart';

/// A Nudof dispense the leader saw end, from the Shelly plug's power draw
/// (see FlowHubCubit._handleNudofPowerReading), published once on
/// `beta/flowhub/nudof/dispense`. The Flow Log keeps this one message
/// instead of every power reading.
@freezed
abstract class NudofDispenseMessage with _$NudofDispenseMessage {
  const factory NudofDispenseMessage({
    @Default('') String eventId,
    @Default(0) int version,
    @Default('') String orderNo,

    /// Cup sequence in the order, 1-based.
    @Default(0) int seq,

    /// Always `COMPLETED` for now.
    @Default('COMPLETED') String status,

    /// The reading that ended the dispense, and the idle draw before it (W).
    @Default(0.0) double apower,
    @Default(0.0) double baseline,
  }) = _NudofDispenseMessage;

  factory NudofDispenseMessage.fromJson(Map<String, dynamic> json) =>
      _$NudofDispenseMessageFromJson(json);
}
