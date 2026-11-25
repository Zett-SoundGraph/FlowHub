// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nudof_dispense_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NudofDispenseMessage {

 String get eventId; int get version; String get orderNo;/// Cup sequence in the order, 1-based.
 int get seq;/// Always `COMPLETED` for now.
 String get status;/// The reading that ended the dispense, and the idle draw before it (W).
 double get apower; double get baseline;
/// Create a copy of NudofDispenseMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NudofDispenseMessageCopyWith<NudofDispenseMessage> get copyWith => _$NudofDispenseMessageCopyWithImpl<NudofDispenseMessage>(this as NudofDispenseMessage, _$identity);

  /// Serializes this NudofDispenseMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NudofDispenseMessage&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.version, version) || other.version == version)&&(identical(other.orderNo, orderNo) || other.orderNo == orderNo)&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.status, status) || other.status == status)&&(identical(other.apower, apower) || other.apower == apower)&&(identical(other.baseline, baseline) || other.baseline == baseline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,version,orderNo,seq,status,apower,baseline);

@override
String toString() {
  return 'NudofDispenseMessage(eventId: $eventId, version: $version, orderNo: $orderNo, seq: $seq, status: $status, apower: $apower, baseline: $baseline)';
}


}

/// @nodoc
abstract mixin class $NudofDispenseMessageCopyWith<$Res>  {
  factory $NudofDispenseMessageCopyWith(NudofDispenseMessage value, $Res Function(NudofDispenseMessage) _then) = _$NudofDispenseMessageCopyWithImpl;
@useResult
$Res call({
 String eventId, int version, String orderNo, int seq, String status, double apower, double baseline
});




}
/// @nodoc
class _$NudofDispenseMessageCopyWithImpl<$Res>
    implements $NudofDispenseMessageCopyWith<$Res> {
  _$NudofDispenseMessageCopyWithImpl(this._self, this._then);

  final NudofDispenseMessage _self;
  final $Res Function(NudofDispenseMessage) _then;

/// Create a copy of NudofDispenseMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? version = null,Object? orderNo = null,Object? seq = null,Object? status = null,Object? apower = null,Object? baseline = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,orderNo: null == orderNo ? _self.orderNo : orderNo // ignore: cast_nullable_to_non_nullable
as String,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,apower: null == apower ? _self.apower : apower // ignore: cast_nullable_to_non_nullable
as double,baseline: null == baseline ? _self.baseline : baseline // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [NudofDispenseMessage].
extension NudofDispenseMessagePatterns on NudofDispenseMessage {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NudofDispenseMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NudofDispenseMessage() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NudofDispenseMessage value)  $default,){
final _that = this;
switch (_that) {
case _NudofDispenseMessage():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NudofDispenseMessage value)?  $default,){
final _that = this;
switch (_that) {
case _NudofDispenseMessage() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  int version,  String orderNo,  int seq,  String status,  double apower,  double baseline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NudofDispenseMessage() when $default != null:
return $default(_that.eventId,_that.version,_that.orderNo,_that.seq,_that.status,_that.apower,_that.baseline);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  int version,  String orderNo,  int seq,  String status,  double apower,  double baseline)  $default,) {final _that = this;
switch (_that) {
case _NudofDispenseMessage():
return $default(_that.eventId,_that.version,_that.orderNo,_that.seq,_that.status,_that.apower,_that.baseline);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  int version,  String orderNo,  int seq,  String status,  double apower,  double baseline)?  $default,) {final _that = this;
switch (_that) {
case _NudofDispenseMessage() when $default != null:
return $default(_that.eventId,_that.version,_that.orderNo,_that.seq,_that.status,_that.apower,_that.baseline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NudofDispenseMessage implements NudofDispenseMessage {
  const _NudofDispenseMessage({this.eventId = '', this.version = 0, this.orderNo = '', this.seq = 0, this.status = 'COMPLETED', this.apower = 0.0, this.baseline = 0.0});
  factory _NudofDispenseMessage.fromJson(Map<String, dynamic> json) => _$NudofDispenseMessageFromJson(json);

@override@JsonKey() final  String eventId;
@override@JsonKey() final  int version;
@override@JsonKey() final  String orderNo;
/// Cup sequence in the order, 1-based.
@override@JsonKey() final  int seq;
/// Always `COMPLETED` for now.
@override@JsonKey() final  String status;
/// The reading that ended the dispense, and the idle draw before it (W).
@override@JsonKey() final  double apower;
@override@JsonKey() final  double baseline;

/// Create a copy of NudofDispenseMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NudofDispenseMessageCopyWith<_NudofDispenseMessage> get copyWith => __$NudofDispenseMessageCopyWithImpl<_NudofDispenseMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NudofDispenseMessageToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NudofDispenseMessage&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.version, version) || other.version == version)&&(identical(other.orderNo, orderNo) || other.orderNo == orderNo)&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.status, status) || other.status == status)&&(identical(other.apower, apower) || other.apower == apower)&&(identical(other.baseline, baseline) || other.baseline == baseline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,eventId,version,orderNo,seq,status,apower,baseline);

@override
String toString() {
  return 'NudofDispenseMessage(eventId: $eventId, version: $version, orderNo: $orderNo, seq: $seq, status: $status, apower: $apower, baseline: $baseline)';
}


}

/// @nodoc
abstract mixin class _$NudofDispenseMessageCopyWith<$Res> implements $NudofDispenseMessageCopyWith<$Res> {
  factory _$NudofDispenseMessageCopyWith(_NudofDispenseMessage value, $Res Function(_NudofDispenseMessage) _then) = __$NudofDispenseMessageCopyWithImpl;
@override @useResult
$Res call({
 String eventId, int version, String orderNo, int seq, String status, double apower, double baseline
});




}
/// @nodoc
class __$NudofDispenseMessageCopyWithImpl<$Res>
    implements _$NudofDispenseMessageCopyWith<$Res> {
  __$NudofDispenseMessageCopyWithImpl(this._self, this._then);

  final _NudofDispenseMessage _self;
  final $Res Function(_NudofDispenseMessage) _then;

/// Create a copy of NudofDispenseMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? version = null,Object? orderNo = null,Object? seq = null,Object? status = null,Object? apower = null,Object? baseline = null,}) {
  return _then(_NudofDispenseMessage(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,orderNo: null == orderNo ? _self.orderNo : orderNo // ignore: cast_nullable_to_non_nullable
as String,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,apower: null == apower ? _self.apower : apower // ignore: cast_nullable_to_non_nullable
as double,baseline: null == baseline ? _self.baseline : baseline // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
