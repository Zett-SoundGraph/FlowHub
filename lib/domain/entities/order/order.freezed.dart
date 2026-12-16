// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Order {

 String get orderNo; String get rawOrderId; String? get nickname;// From the kiosk order — carried through untouched so it can be
// forwarded to display boards (e.g. Flow Board's status-bar copy) for
// localization, even though nothing in FlowHub itself renders it yet.
 String get language; List<SubItem> get items; int get drinkCount; int get foodCount; int get bottleCount; DateTime? get receivedAt; DateTime? get stateEnteredAt;// POS (Smaregi) orders: the customer-facing number, sales channel and
// amounts, kept as given and sent back through order sync. Empty / null
// for kiosk orders (displayNo then falls back to orderNo).
 String get displayNo;// POS receipt number (the POS receipt's QR): sent to the pickup table
// in ORDER_READY so a customer's receipt scan finds the order. Empty
// for kiosk orders.
 String get receiptNo; String get channel; int? get totalAmount; String? get currency; String? get paymentStatus;// Set when the order was cancelled at the POS; a cancelled order counts
// as finished and syncs with tab CANCELLED.
 DateTime? get cancelledAt; String? get cancelledBy;// Device that recorded the pickup (e.g. `flow-pickup-table`, or this
// Hub for a pickup completed by hand); sent through order sync.
 String? get pickedUpBy;// Dine-in or takeout, from the kiosk / POS order (see OrderTypeMapper).
// Takeout when the order doesn't say, and for a value an older or newer
// Hub doesn't know (leader/update, saved snapshots).
// ignore: invalid_annotation_target
@JsonKey(unknownEnumValue: OrderType.takeout) OrderType get orderType;
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderCopyWith<Order> get copyWith => _$OrderCopyWithImpl<Order>(this as Order, _$identity);

  /// Serializes this Order to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Order&&(identical(other.orderNo, orderNo) || other.orderNo == orderNo)&&(identical(other.rawOrderId, rawOrderId) || other.rawOrderId == rawOrderId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.language, language) || other.language == language)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.drinkCount, drinkCount) || other.drinkCount == drinkCount)&&(identical(other.foodCount, foodCount) || other.foodCount == foodCount)&&(identical(other.bottleCount, bottleCount) || other.bottleCount == bottleCount)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&(identical(other.stateEnteredAt, stateEnteredAt) || other.stateEnteredAt == stateEnteredAt)&&(identical(other.displayNo, displayNo) || other.displayNo == displayNo)&&(identical(other.receiptNo, receiptNo) || other.receiptNo == receiptNo)&&(identical(other.channel, channel) || other.channel == channel)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.cancelledBy, cancelledBy) || other.cancelledBy == cancelledBy)&&(identical(other.pickedUpBy, pickedUpBy) || other.pickedUpBy == pickedUpBy)&&(identical(other.orderType, orderType) || other.orderType == orderType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,orderNo,rawOrderId,nickname,language,const DeepCollectionEquality().hash(items),drinkCount,foodCount,bottleCount,receivedAt,stateEnteredAt,displayNo,receiptNo,channel,totalAmount,currency,paymentStatus,cancelledAt,cancelledBy,pickedUpBy,orderType]);

@override
String toString() {
  return 'Order(orderNo: $orderNo, rawOrderId: $rawOrderId, nickname: $nickname, language: $language, items: $items, drinkCount: $drinkCount, foodCount: $foodCount, bottleCount: $bottleCount, receivedAt: $receivedAt, stateEnteredAt: $stateEnteredAt, displayNo: $displayNo, receiptNo: $receiptNo, channel: $channel, totalAmount: $totalAmount, currency: $currency, paymentStatus: $paymentStatus, cancelledAt: $cancelledAt, cancelledBy: $cancelledBy, pickedUpBy: $pickedUpBy, orderType: $orderType)';
}


}

/// @nodoc
abstract mixin class $OrderCopyWith<$Res>  {
  factory $OrderCopyWith(Order value, $Res Function(Order) _then) = _$OrderCopyWithImpl;
@useResult
$Res call({
 String orderNo, String rawOrderId, String? nickname, String language, List<SubItem> items, int drinkCount, int foodCount, int bottleCount, DateTime? receivedAt, DateTime? stateEnteredAt, String displayNo, String receiptNo, String channel, int? totalAmount, String? currency, String? paymentStatus, DateTime? cancelledAt, String? cancelledBy, String? pickedUpBy,@JsonKey(unknownEnumValue: OrderType.takeout) OrderType orderType
});




}
/// @nodoc
class _$OrderCopyWithImpl<$Res>
    implements $OrderCopyWith<$Res> {
  _$OrderCopyWithImpl(this._self, this._then);

  final Order _self;
  final $Res Function(Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderNo = null,Object? rawOrderId = null,Object? nickname = freezed,Object? language = null,Object? items = null,Object? drinkCount = null,Object? foodCount = null,Object? bottleCount = null,Object? receivedAt = freezed,Object? stateEnteredAt = freezed,Object? displayNo = null,Object? receiptNo = null,Object? channel = null,Object? totalAmount = freezed,Object? currency = freezed,Object? paymentStatus = freezed,Object? cancelledAt = freezed,Object? cancelledBy = freezed,Object? pickedUpBy = freezed,Object? orderType = null,}) {
  return _then(_self.copyWith(
orderNo: null == orderNo ? _self.orderNo : orderNo // ignore: cast_nullable_to_non_nullable
as String,rawOrderId: null == rawOrderId ? _self.rawOrderId : rawOrderId // ignore: cast_nullable_to_non_nullable
as String,nickname: freezed == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String?,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SubItem>,drinkCount: null == drinkCount ? _self.drinkCount : drinkCount // ignore: cast_nullable_to_non_nullable
as int,foodCount: null == foodCount ? _self.foodCount : foodCount // ignore: cast_nullable_to_non_nullable
as int,bottleCount: null == bottleCount ? _self.bottleCount : bottleCount // ignore: cast_nullable_to_non_nullable
as int,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,stateEnteredAt: freezed == stateEnteredAt ? _self.stateEnteredAt : stateEnteredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,displayNo: null == displayNo ? _self.displayNo : displayNo // ignore: cast_nullable_to_non_nullable
as String,receiptNo: null == receiptNo ? _self.receiptNo : receiptNo // ignore: cast_nullable_to_non_nullable
as String,channel: null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as String,totalAmount: freezed == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,paymentStatus: freezed == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledBy: freezed == cancelledBy ? _self.cancelledBy : cancelledBy // ignore: cast_nullable_to_non_nullable
as String?,pickedUpBy: freezed == pickedUpBy ? _self.pickedUpBy : pickedUpBy // ignore: cast_nullable_to_non_nullable
as String?,orderType: null == orderType ? _self.orderType : orderType // ignore: cast_nullable_to_non_nullable
as OrderType,
  ));
}

}


/// Adds pattern-matching-related methods to [Order].
extension OrderPatterns on Order {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Order value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Order value)  $default,){
final _that = this;
switch (_that) {
case _Order():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Order value)?  $default,){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String orderNo,  String rawOrderId,  String? nickname,  String language,  List<SubItem> items,  int drinkCount,  int foodCount,  int bottleCount,  DateTime? receivedAt,  DateTime? stateEnteredAt,  String displayNo,  String receiptNo,  String channel,  int? totalAmount,  String? currency,  String? paymentStatus,  DateTime? cancelledAt,  String? cancelledBy,  String? pickedUpBy, @JsonKey(unknownEnumValue: OrderType.takeout)  OrderType orderType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.orderNo,_that.rawOrderId,_that.nickname,_that.language,_that.items,_that.drinkCount,_that.foodCount,_that.bottleCount,_that.receivedAt,_that.stateEnteredAt,_that.displayNo,_that.receiptNo,_that.channel,_that.totalAmount,_that.currency,_that.paymentStatus,_that.cancelledAt,_that.cancelledBy,_that.pickedUpBy,_that.orderType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String orderNo,  String rawOrderId,  String? nickname,  String language,  List<SubItem> items,  int drinkCount,  int foodCount,  int bottleCount,  DateTime? receivedAt,  DateTime? stateEnteredAt,  String displayNo,  String receiptNo,  String channel,  int? totalAmount,  String? currency,  String? paymentStatus,  DateTime? cancelledAt,  String? cancelledBy,  String? pickedUpBy, @JsonKey(unknownEnumValue: OrderType.takeout)  OrderType orderType)  $default,) {final _that = this;
switch (_that) {
case _Order():
return $default(_that.orderNo,_that.rawOrderId,_that.nickname,_that.language,_that.items,_that.drinkCount,_that.foodCount,_that.bottleCount,_that.receivedAt,_that.stateEnteredAt,_that.displayNo,_that.receiptNo,_that.channel,_that.totalAmount,_that.currency,_that.paymentStatus,_that.cancelledAt,_that.cancelledBy,_that.pickedUpBy,_that.orderType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String orderNo,  String rawOrderId,  String? nickname,  String language,  List<SubItem> items,  int drinkCount,  int foodCount,  int bottleCount,  DateTime? receivedAt,  DateTime? stateEnteredAt,  String displayNo,  String receiptNo,  String channel,  int? totalAmount,  String? currency,  String? paymentStatus,  DateTime? cancelledAt,  String? cancelledBy,  String? pickedUpBy, @JsonKey(unknownEnumValue: OrderType.takeout)  OrderType orderType)?  $default,) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.orderNo,_that.rawOrderId,_that.nickname,_that.language,_that.items,_that.drinkCount,_that.foodCount,_that.bottleCount,_that.receivedAt,_that.stateEnteredAt,_that.displayNo,_that.receiptNo,_that.channel,_that.totalAmount,_that.currency,_that.paymentStatus,_that.cancelledAt,_that.cancelledBy,_that.pickedUpBy,_that.orderType);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Order extends Order {
  const _Order({this.orderNo = '', this.rawOrderId = '', this.nickname, this.language = '', final  List<SubItem> items = const [], this.drinkCount = 0, this.foodCount = 0, this.bottleCount = 0, this.receivedAt, this.stateEnteredAt, this.displayNo = '', this.receiptNo = '', this.channel = '', this.totalAmount, this.currency, this.paymentStatus, this.cancelledAt, this.cancelledBy, this.pickedUpBy, @JsonKey(unknownEnumValue: OrderType.takeout) this.orderType = OrderType.takeout}): _items = items,super._();
  factory _Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);

@override@JsonKey() final  String orderNo;
@override@JsonKey() final  String rawOrderId;
@override final  String? nickname;
// From the kiosk order — carried through untouched so it can be
// forwarded to display boards (e.g. Flow Board's status-bar copy) for
// localization, even though nothing in FlowHub itself renders it yet.
@override@JsonKey() final  String language;
 final  List<SubItem> _items;
@override@JsonKey() List<SubItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  int drinkCount;
@override@JsonKey() final  int foodCount;
@override@JsonKey() final  int bottleCount;
@override final  DateTime? receivedAt;
@override final  DateTime? stateEnteredAt;
// POS (Smaregi) orders: the customer-facing number, sales channel and
// amounts, kept as given and sent back through order sync. Empty / null
// for kiosk orders (displayNo then falls back to orderNo).
@override@JsonKey() final  String displayNo;
// POS receipt number (the POS receipt's QR): sent to the pickup table
// in ORDER_READY so a customer's receipt scan finds the order. Empty
// for kiosk orders.
@override@JsonKey() final  String receiptNo;
@override@JsonKey() final  String channel;
@override final  int? totalAmount;
@override final  String? currency;
@override final  String? paymentStatus;
// Set when the order was cancelled at the POS; a cancelled order counts
// as finished and syncs with tab CANCELLED.
@override final  DateTime? cancelledAt;
@override final  String? cancelledBy;
// Device that recorded the pickup (e.g. `flow-pickup-table`, or this
// Hub for a pickup completed by hand); sent through order sync.
@override final  String? pickedUpBy;
// Dine-in or takeout, from the kiosk / POS order (see OrderTypeMapper).
// Takeout when the order doesn't say, and for a value an older or newer
// Hub doesn't know (leader/update, saved snapshots).
// ignore: invalid_annotation_target
@override@JsonKey(unknownEnumValue: OrderType.takeout) final  OrderType orderType;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderCopyWith<_Order> get copyWith => __$OrderCopyWithImpl<_Order>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Order&&(identical(other.orderNo, orderNo) || other.orderNo == orderNo)&&(identical(other.rawOrderId, rawOrderId) || other.rawOrderId == rawOrderId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.language, language) || other.language == language)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.drinkCount, drinkCount) || other.drinkCount == drinkCount)&&(identical(other.foodCount, foodCount) || other.foodCount == foodCount)&&(identical(other.bottleCount, bottleCount) || other.bottleCount == bottleCount)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&(identical(other.stateEnteredAt, stateEnteredAt) || other.stateEnteredAt == stateEnteredAt)&&(identical(other.displayNo, displayNo) || other.displayNo == displayNo)&&(identical(other.receiptNo, receiptNo) || other.receiptNo == receiptNo)&&(identical(other.channel, channel) || other.channel == channel)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.cancelledBy, cancelledBy) || other.cancelledBy == cancelledBy)&&(identical(other.pickedUpBy, pickedUpBy) || other.pickedUpBy == pickedUpBy)&&(identical(other.orderType, orderType) || other.orderType == orderType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,orderNo,rawOrderId,nickname,language,const DeepCollectionEquality().hash(_items),drinkCount,foodCount,bottleCount,receivedAt,stateEnteredAt,displayNo,receiptNo,channel,totalAmount,currency,paymentStatus,cancelledAt,cancelledBy,pickedUpBy,orderType]);

@override
String toString() {
  return 'Order(orderNo: $orderNo, rawOrderId: $rawOrderId, nickname: $nickname, language: $language, items: $items, drinkCount: $drinkCount, foodCount: $foodCount, bottleCount: $bottleCount, receivedAt: $receivedAt, stateEnteredAt: $stateEnteredAt, displayNo: $displayNo, receiptNo: $receiptNo, channel: $channel, totalAmount: $totalAmount, currency: $currency, paymentStatus: $paymentStatus, cancelledAt: $cancelledAt, cancelledBy: $cancelledBy, pickedUpBy: $pickedUpBy, orderType: $orderType)';
}


}

/// @nodoc
abstract mixin class _$OrderCopyWith<$Res> implements $OrderCopyWith<$Res> {
  factory _$OrderCopyWith(_Order value, $Res Function(_Order) _then) = __$OrderCopyWithImpl;
@override @useResult
$Res call({
 String orderNo, String rawOrderId, String? nickname, String language, List<SubItem> items, int drinkCount, int foodCount, int bottleCount, DateTime? receivedAt, DateTime? stateEnteredAt, String displayNo, String receiptNo, String channel, int? totalAmount, String? currency, String? paymentStatus, DateTime? cancelledAt, String? cancelledBy, String? pickedUpBy,@JsonKey(unknownEnumValue: OrderType.takeout) OrderType orderType
});




}
/// @nodoc
class __$OrderCopyWithImpl<$Res>
    implements _$OrderCopyWith<$Res> {
  __$OrderCopyWithImpl(this._self, this._then);

  final _Order _self;
  final $Res Function(_Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderNo = null,Object? rawOrderId = null,Object? nickname = freezed,Object? language = null,Object? items = null,Object? drinkCount = null,Object? foodCount = null,Object? bottleCount = null,Object? receivedAt = freezed,Object? stateEnteredAt = freezed,Object? displayNo = null,Object? receiptNo = null,Object? channel = null,Object? totalAmount = freezed,Object? currency = freezed,Object? paymentStatus = freezed,Object? cancelledAt = freezed,Object? cancelledBy = freezed,Object? pickedUpBy = freezed,Object? orderType = null,}) {
  return _then(_Order(
orderNo: null == orderNo ? _self.orderNo : orderNo // ignore: cast_nullable_to_non_nullable
as String,rawOrderId: null == rawOrderId ? _self.rawOrderId : rawOrderId // ignore: cast_nullable_to_non_nullable
as String,nickname: freezed == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String?,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SubItem>,drinkCount: null == drinkCount ? _self.drinkCount : drinkCount // ignore: cast_nullable_to_non_nullable
as int,foodCount: null == foodCount ? _self.foodCount : foodCount // ignore: cast_nullable_to_non_nullable
as int,bottleCount: null == bottleCount ? _self.bottleCount : bottleCount // ignore: cast_nullable_to_non_nullable
as int,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,stateEnteredAt: freezed == stateEnteredAt ? _self.stateEnteredAt : stateEnteredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,displayNo: null == displayNo ? _self.displayNo : displayNo // ignore: cast_nullable_to_non_nullable
as String,receiptNo: null == receiptNo ? _self.receiptNo : receiptNo // ignore: cast_nullable_to_non_nullable
as String,channel: null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as String,totalAmount: freezed == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as int?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,paymentStatus: freezed == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledBy: freezed == cancelledBy ? _self.cancelledBy : cancelledBy // ignore: cast_nullable_to_non_nullable
as String?,pickedUpBy: freezed == pickedUpBy ? _self.pickedUpBy : pickedUpBy // ignore: cast_nullable_to_non_nullable
as String?,orderType: null == orderType ? _self.orderType : orderType // ignore: cast_nullable_to_non_nullable
as OrderType,
  ));
}


}

// dart format on
