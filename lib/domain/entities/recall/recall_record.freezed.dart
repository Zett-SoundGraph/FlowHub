// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recall_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecallRecord {

// When the cup was sent back to BREW.
 DateTime get recalledAt;// The QR reader that read the 3 scans (e.g. `flow-qr-reader-call01`),
// or the Hub where staff recalled it by hand.
 String? get recalledBy;// [methodQr] or [methodManual].
 String get method;// The stage the cup was recalled from: CALL or DONE.
 String get fromStage;// RecallReason.code, the free text for OTHER, and the staff member
// (name) who recorded it — set later in the RECALL popup.
 String? get reason; String? get note; String? get staff;// The remade cup's complete scan (or manual CALL): the end of this
// round's making. Null while it is being remade.
 DateTime? get brewCompletedAt; String? get brewCompletedBy;// The reprinted label's peel: the start of this round's making, so the
// remake time can be told apart from the time it waited in the queue.
// Null when the cup was moved on without its label being peeled.
 DateTime? get brewStartedAt; String? get brewStartedBy;// When staff cancelled this round (recalled by mistake). A cancelled
// round is kept for audit (SubItem.cancelledRecalls) and not counted.
 DateTime? get cancelledAt;
/// Create a copy of RecallRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecallRecordCopyWith<RecallRecord> get copyWith => _$RecallRecordCopyWithImpl<RecallRecord>(this as RecallRecord, _$identity);

  /// Serializes this RecallRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecallRecord&&(identical(other.recalledAt, recalledAt) || other.recalledAt == recalledAt)&&(identical(other.recalledBy, recalledBy) || other.recalledBy == recalledBy)&&(identical(other.method, method) || other.method == method)&&(identical(other.fromStage, fromStage) || other.fromStage == fromStage)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.note, note) || other.note == note)&&(identical(other.staff, staff) || other.staff == staff)&&(identical(other.brewCompletedAt, brewCompletedAt) || other.brewCompletedAt == brewCompletedAt)&&(identical(other.brewCompletedBy, brewCompletedBy) || other.brewCompletedBy == brewCompletedBy)&&(identical(other.brewStartedAt, brewStartedAt) || other.brewStartedAt == brewStartedAt)&&(identical(other.brewStartedBy, brewStartedBy) || other.brewStartedBy == brewStartedBy)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,recalledAt,recalledBy,method,fromStage,reason,note,staff,brewCompletedAt,brewCompletedBy,brewStartedAt,brewStartedBy,cancelledAt);

@override
String toString() {
  return 'RecallRecord(recalledAt: $recalledAt, recalledBy: $recalledBy, method: $method, fromStage: $fromStage, reason: $reason, note: $note, staff: $staff, brewCompletedAt: $brewCompletedAt, brewCompletedBy: $brewCompletedBy, brewStartedAt: $brewStartedAt, brewStartedBy: $brewStartedBy, cancelledAt: $cancelledAt)';
}


}

/// @nodoc
abstract mixin class $RecallRecordCopyWith<$Res>  {
  factory $RecallRecordCopyWith(RecallRecord value, $Res Function(RecallRecord) _then) = _$RecallRecordCopyWithImpl;
@useResult
$Res call({
 DateTime recalledAt, String? recalledBy, String method, String fromStage, String? reason, String? note, String? staff, DateTime? brewCompletedAt, String? brewCompletedBy, DateTime? brewStartedAt, String? brewStartedBy, DateTime? cancelledAt
});




}
/// @nodoc
class _$RecallRecordCopyWithImpl<$Res>
    implements $RecallRecordCopyWith<$Res> {
  _$RecallRecordCopyWithImpl(this._self, this._then);

  final RecallRecord _self;
  final $Res Function(RecallRecord) _then;

/// Create a copy of RecallRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recalledAt = null,Object? recalledBy = freezed,Object? method = null,Object? fromStage = null,Object? reason = freezed,Object? note = freezed,Object? staff = freezed,Object? brewCompletedAt = freezed,Object? brewCompletedBy = freezed,Object? brewStartedAt = freezed,Object? brewStartedBy = freezed,Object? cancelledAt = freezed,}) {
  return _then(_self.copyWith(
recalledAt: null == recalledAt ? _self.recalledAt : recalledAt // ignore: cast_nullable_to_non_nullable
as DateTime,recalledBy: freezed == recalledBy ? _self.recalledBy : recalledBy // ignore: cast_nullable_to_non_nullable
as String?,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,fromStage: null == fromStage ? _self.fromStage : fromStage // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,staff: freezed == staff ? _self.staff : staff // ignore: cast_nullable_to_non_nullable
as String?,brewCompletedAt: freezed == brewCompletedAt ? _self.brewCompletedAt : brewCompletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,brewCompletedBy: freezed == brewCompletedBy ? _self.brewCompletedBy : brewCompletedBy // ignore: cast_nullable_to_non_nullable
as String?,brewStartedAt: freezed == brewStartedAt ? _self.brewStartedAt : brewStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,brewStartedBy: freezed == brewStartedBy ? _self.brewStartedBy : brewStartedBy // ignore: cast_nullable_to_non_nullable
as String?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecallRecord].
extension RecallRecordPatterns on RecallRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecallRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecallRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecallRecord value)  $default,){
final _that = this;
switch (_that) {
case _RecallRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecallRecord value)?  $default,){
final _that = this;
switch (_that) {
case _RecallRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime recalledAt,  String? recalledBy,  String method,  String fromStage,  String? reason,  String? note,  String? staff,  DateTime? brewCompletedAt,  String? brewCompletedBy,  DateTime? brewStartedAt,  String? brewStartedBy,  DateTime? cancelledAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecallRecord() when $default != null:
return $default(_that.recalledAt,_that.recalledBy,_that.method,_that.fromStage,_that.reason,_that.note,_that.staff,_that.brewCompletedAt,_that.brewCompletedBy,_that.brewStartedAt,_that.brewStartedBy,_that.cancelledAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime recalledAt,  String? recalledBy,  String method,  String fromStage,  String? reason,  String? note,  String? staff,  DateTime? brewCompletedAt,  String? brewCompletedBy,  DateTime? brewStartedAt,  String? brewStartedBy,  DateTime? cancelledAt)  $default,) {final _that = this;
switch (_that) {
case _RecallRecord():
return $default(_that.recalledAt,_that.recalledBy,_that.method,_that.fromStage,_that.reason,_that.note,_that.staff,_that.brewCompletedAt,_that.brewCompletedBy,_that.brewStartedAt,_that.brewStartedBy,_that.cancelledAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime recalledAt,  String? recalledBy,  String method,  String fromStage,  String? reason,  String? note,  String? staff,  DateTime? brewCompletedAt,  String? brewCompletedBy,  DateTime? brewStartedAt,  String? brewStartedBy,  DateTime? cancelledAt)?  $default,) {final _that = this;
switch (_that) {
case _RecallRecord() when $default != null:
return $default(_that.recalledAt,_that.recalledBy,_that.method,_that.fromStage,_that.reason,_that.note,_that.staff,_that.brewCompletedAt,_that.brewCompletedBy,_that.brewStartedAt,_that.brewStartedBy,_that.cancelledAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecallRecord extends RecallRecord {
  const _RecallRecord({required this.recalledAt, this.recalledBy, this.method = RecallRecord.methodManual, this.fromStage = 'CALL', this.reason, this.note, this.staff, this.brewCompletedAt, this.brewCompletedBy, this.brewStartedAt, this.brewStartedBy, this.cancelledAt}): super._();
  factory _RecallRecord.fromJson(Map<String, dynamic> json) => _$RecallRecordFromJson(json);

// When the cup was sent back to BREW.
@override final  DateTime recalledAt;
// The QR reader that read the 3 scans (e.g. `flow-qr-reader-call01`),
// or the Hub where staff recalled it by hand.
@override final  String? recalledBy;
// [methodQr] or [methodManual].
@override@JsonKey() final  String method;
// The stage the cup was recalled from: CALL or DONE.
@override@JsonKey() final  String fromStage;
// RecallReason.code, the free text for OTHER, and the staff member
// (name) who recorded it — set later in the RECALL popup.
@override final  String? reason;
@override final  String? note;
@override final  String? staff;
// The remade cup's complete scan (or manual CALL): the end of this
// round's making. Null while it is being remade.
@override final  DateTime? brewCompletedAt;
@override final  String? brewCompletedBy;
// The reprinted label's peel: the start of this round's making, so the
// remake time can be told apart from the time it waited in the queue.
// Null when the cup was moved on without its label being peeled.
@override final  DateTime? brewStartedAt;
@override final  String? brewStartedBy;
// When staff cancelled this round (recalled by mistake). A cancelled
// round is kept for audit (SubItem.cancelledRecalls) and not counted.
@override final  DateTime? cancelledAt;

/// Create a copy of RecallRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecallRecordCopyWith<_RecallRecord> get copyWith => __$RecallRecordCopyWithImpl<_RecallRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecallRecordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecallRecord&&(identical(other.recalledAt, recalledAt) || other.recalledAt == recalledAt)&&(identical(other.recalledBy, recalledBy) || other.recalledBy == recalledBy)&&(identical(other.method, method) || other.method == method)&&(identical(other.fromStage, fromStage) || other.fromStage == fromStage)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.note, note) || other.note == note)&&(identical(other.staff, staff) || other.staff == staff)&&(identical(other.brewCompletedAt, brewCompletedAt) || other.brewCompletedAt == brewCompletedAt)&&(identical(other.brewCompletedBy, brewCompletedBy) || other.brewCompletedBy == brewCompletedBy)&&(identical(other.brewStartedAt, brewStartedAt) || other.brewStartedAt == brewStartedAt)&&(identical(other.brewStartedBy, brewStartedBy) || other.brewStartedBy == brewStartedBy)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,recalledAt,recalledBy,method,fromStage,reason,note,staff,brewCompletedAt,brewCompletedBy,brewStartedAt,brewStartedBy,cancelledAt);

@override
String toString() {
  return 'RecallRecord(recalledAt: $recalledAt, recalledBy: $recalledBy, method: $method, fromStage: $fromStage, reason: $reason, note: $note, staff: $staff, brewCompletedAt: $brewCompletedAt, brewCompletedBy: $brewCompletedBy, brewStartedAt: $brewStartedAt, brewStartedBy: $brewStartedBy, cancelledAt: $cancelledAt)';
}


}

/// @nodoc
abstract mixin class _$RecallRecordCopyWith<$Res> implements $RecallRecordCopyWith<$Res> {
  factory _$RecallRecordCopyWith(_RecallRecord value, $Res Function(_RecallRecord) _then) = __$RecallRecordCopyWithImpl;
@override @useResult
$Res call({
 DateTime recalledAt, String? recalledBy, String method, String fromStage, String? reason, String? note, String? staff, DateTime? brewCompletedAt, String? brewCompletedBy, DateTime? brewStartedAt, String? brewStartedBy, DateTime? cancelledAt
});




}
/// @nodoc
class __$RecallRecordCopyWithImpl<$Res>
    implements _$RecallRecordCopyWith<$Res> {
  __$RecallRecordCopyWithImpl(this._self, this._then);

  final _RecallRecord _self;
  final $Res Function(_RecallRecord) _then;

/// Create a copy of RecallRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recalledAt = null,Object? recalledBy = freezed,Object? method = null,Object? fromStage = null,Object? reason = freezed,Object? note = freezed,Object? staff = freezed,Object? brewCompletedAt = freezed,Object? brewCompletedBy = freezed,Object? brewStartedAt = freezed,Object? brewStartedBy = freezed,Object? cancelledAt = freezed,}) {
  return _then(_RecallRecord(
recalledAt: null == recalledAt ? _self.recalledAt : recalledAt // ignore: cast_nullable_to_non_nullable
as DateTime,recalledBy: freezed == recalledBy ? _self.recalledBy : recalledBy // ignore: cast_nullable_to_non_nullable
as String?,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,fromStage: null == fromStage ? _self.fromStage : fromStage // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,staff: freezed == staff ? _self.staff : staff // ignore: cast_nullable_to_non_nullable
as String?,brewCompletedAt: freezed == brewCompletedAt ? _self.brewCompletedAt : brewCompletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,brewCompletedBy: freezed == brewCompletedBy ? _self.brewCompletedBy : brewCompletedBy // ignore: cast_nullable_to_non_nullable
as String?,brewStartedAt: freezed == brewStartedAt ? _self.brewStartedAt : brewStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,brewStartedBy: freezed == brewStartedBy ? _self.brewStartedBy : brewStartedBy // ignore: cast_nullable_to_non_nullable
as String?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
