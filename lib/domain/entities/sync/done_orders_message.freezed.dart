// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'done_orders_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DoneOrdersMessage {

// 'append': orders that just became DONE, added to the follower's list.
// 'resync': one part of the leader's full DONE list (asked for with the
// `done_resync` follower request); the follower replaces its list once
// every part of [batchId] has arrived.
 String get mode; String get batchId; int get part; int get parts; List<Order> get orders;
/// Create a copy of DoneOrdersMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoneOrdersMessageCopyWith<DoneOrdersMessage> get copyWith => _$DoneOrdersMessageCopyWithImpl<DoneOrdersMessage>(this as DoneOrdersMessage, _$identity);

  /// Serializes this DoneOrdersMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoneOrdersMessage&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.part, part) || other.part == part)&&(identical(other.parts, parts) || other.parts == parts)&&const DeepCollectionEquality().equals(other.orders, orders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,batchId,part,parts,const DeepCollectionEquality().hash(orders));

@override
String toString() {
  return 'DoneOrdersMessage(mode: $mode, batchId: $batchId, part: $part, parts: $parts, orders: $orders)';
}


}

/// @nodoc
abstract mixin class $DoneOrdersMessageCopyWith<$Res>  {
  factory $DoneOrdersMessageCopyWith(DoneOrdersMessage value, $Res Function(DoneOrdersMessage) _then) = _$DoneOrdersMessageCopyWithImpl;
@useResult
$Res call({
 String mode, String batchId, int part, int parts, List<Order> orders
});




}
/// @nodoc
class _$DoneOrdersMessageCopyWithImpl<$Res>
    implements $DoneOrdersMessageCopyWith<$Res> {
  _$DoneOrdersMessageCopyWithImpl(this._self, this._then);

  final DoneOrdersMessage _self;
  final $Res Function(DoneOrdersMessage) _then;

/// Create a copy of DoneOrdersMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? batchId = null,Object? part = null,Object? parts = null,Object? orders = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,part: null == part ? _self.part : part // ignore: cast_nullable_to_non_nullable
as int,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as int,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,
  ));
}

}


/// Adds pattern-matching-related methods to [DoneOrdersMessage].
extension DoneOrdersMessagePatterns on DoneOrdersMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoneOrdersMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoneOrdersMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoneOrdersMessage value)  $default,){
final _that = this;
switch (_that) {
case _DoneOrdersMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoneOrdersMessage value)?  $default,){
final _that = this;
switch (_that) {
case _DoneOrdersMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mode,  String batchId,  int part,  int parts,  List<Order> orders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoneOrdersMessage() when $default != null:
return $default(_that.mode,_that.batchId,_that.part,_that.parts,_that.orders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mode,  String batchId,  int part,  int parts,  List<Order> orders)  $default,) {final _that = this;
switch (_that) {
case _DoneOrdersMessage():
return $default(_that.mode,_that.batchId,_that.part,_that.parts,_that.orders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mode,  String batchId,  int part,  int parts,  List<Order> orders)?  $default,) {final _that = this;
switch (_that) {
case _DoneOrdersMessage() when $default != null:
return $default(_that.mode,_that.batchId,_that.part,_that.parts,_that.orders);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoneOrdersMessage implements DoneOrdersMessage {
  const _DoneOrdersMessage({this.mode = DoneOrdersMessage.append, this.batchId = '', this.part = 1, this.parts = 1, final  List<Order> orders = const []}): _orders = orders;
  factory _DoneOrdersMessage.fromJson(Map<String, dynamic> json) => _$DoneOrdersMessageFromJson(json);

// 'append': orders that just became DONE, added to the follower's list.
// 'resync': one part of the leader's full DONE list (asked for with the
// `done_resync` follower request); the follower replaces its list once
// every part of [batchId] has arrived.
@override@JsonKey() final  String mode;
@override@JsonKey() final  String batchId;
@override@JsonKey() final  int part;
@override@JsonKey() final  int parts;
 final  List<Order> _orders;
@override@JsonKey() List<Order> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}


/// Create a copy of DoneOrdersMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoneOrdersMessageCopyWith<_DoneOrdersMessage> get copyWith => __$DoneOrdersMessageCopyWithImpl<_DoneOrdersMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoneOrdersMessageToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoneOrdersMessage&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.part, part) || other.part == part)&&(identical(other.parts, parts) || other.parts == parts)&&const DeepCollectionEquality().equals(other._orders, _orders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,batchId,part,parts,const DeepCollectionEquality().hash(_orders));

@override
String toString() {
  return 'DoneOrdersMessage(mode: $mode, batchId: $batchId, part: $part, parts: $parts, orders: $orders)';
}


}

/// @nodoc
abstract mixin class _$DoneOrdersMessageCopyWith<$Res> implements $DoneOrdersMessageCopyWith<$Res> {
  factory _$DoneOrdersMessageCopyWith(_DoneOrdersMessage value, $Res Function(_DoneOrdersMessage) _then) = __$DoneOrdersMessageCopyWithImpl;
@override @useResult
$Res call({
 String mode, String batchId, int part, int parts, List<Order> orders
});




}
/// @nodoc
class __$DoneOrdersMessageCopyWithImpl<$Res>
    implements _$DoneOrdersMessageCopyWith<$Res> {
  __$DoneOrdersMessageCopyWithImpl(this._self, this._then);

  final _DoneOrdersMessage _self;
  final $Res Function(_DoneOrdersMessage) _then;

/// Create a copy of DoneOrdersMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? batchId = null,Object? part = null,Object? parts = null,Object? orders = null,}) {
  return _then(_DoneOrdersMessage(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as String,part: null == part ? _self.part : part // ignore: cast_nullable_to_non_nullable
as int,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as int,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,
  ));
}


}

// dart format on
