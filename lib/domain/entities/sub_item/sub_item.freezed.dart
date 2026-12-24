// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sub_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubItem {

 String get menuName; OrderStatus get status; double get progress; List<String> get logs; bool get isExtracting; bool get isError; String? get errorCode; String get currentStage;// Real per-order customer selections, from a real kiosk order — e.g.
// 'ICED'/'HOT', 'MD'/'LG', and the exact options+quantities picked.
// Empty for orders with no real data yet (e.g. the dev test-order
// button), in which case the UI falls back to the menu's static
// default-recipe resolution instead.
 String get skuNo; String get temp; String get size; List<SelectedOption> get selectedOptions;// Estimated-time gauge phase tracking (see GetRecipeTimingUseCase) — ALL
// production types use this same estimated-duration engine, not real
// hardware telemetry (Caye's own 0x24 packets only carry meaningful
// values for straight espresso, so they're display-text-only now — see
// _applyProgressToSubItem). The leader's periodic tick interpolates
// `progress` between phaseStartProgress and phaseTargetProgress over
// phaseDurationSeconds: the Nudof phase starts at label-DETACH (no real
// signal exists at all for it), the Caye phase starts at Caye's real
// 0x22 status=1 signal, and both hold just below their target until a
// real signal (Caye 0x22 status=3, or the QR complete scan for the
// final 1.0) snaps the value exactly. Null phaseStartedAt means no
// phase is currently active (e.g. still Pending, or already finalized).
 DateTime? get phaseStartedAt; double get phaseStartProgress; double get phaseTargetProgress; int get phaseDurationSeconds;// Bottom-bar-message-worthy production event — see ProductionStage.
 ProductionStage get stage;// WLED guidance-light color for this one drink (e.g. "#FF0000") — assigned
// once, in order, from a fixed 16-color rotation when the order's items
// are first created from a real kiosk order (see FlowHubCubit's kiosk-order
// handling), so two drinks in the SAME order never collide. Null for
// orders that never went through that path (e.g. synthetic test orders).
 String? get ledColorHex;// POS (Smaregi) items: true = made by hand, never sent to a machine
// (Caye or the Nudof dispenser). Also true for an UNMAPPED SKU, which
// has no recipe.
 bool get manual;// POS item type (COFFEE, TEA, FOOD) and this cup's amount, kept for
// order sync; null for kiosk items.
 String? get itemType;// Takeout or dine-in for this cup (POS / kiosk `items[].orderType`, or
// the order's own when it has one value); null when unknown. Shown as
// T / D next to the menu name, a hint for preparing the cup only.
// ignore: invalid_annotation_target
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) OrderType? get orderType; int? get amount;// Order sync times, each set once: brewing started when this cup's
// label was detached (or it was moved into BREW by hand); brewing
// completed at the complete-station scan (or a manual CALL). *By is
// the device that did it (e.g. `flow-qr-reader-call`, or this Hub).
 DateTime? get brewStartedAt; String? get brewStartedBy; DateTime? get brewCompletedAt; String? get brewCompletedBy;// DUMP (a picked-up cup that was thrown away): set when staff mark the
// cup DUMP on its DONE label (also in an order marked DUMP as a whole,
// Order.dumpDueAt). The cup stays DONE (pickedUp); only these fields
// mark it. dumpedBy is the Hub that marked it.
 DateTime? get dumpedAt; String? get dumpedBy;// The reason staff picked in the DUMP popup (DumpReason.code), the
// free text for OTHER, and the staff member (name) who recorded it.
 String? get dumpReason; String? get dumpNote; String? get dumpStaff;// The cup's stage (NEW / BREW / CALL) when its order was DUMPed at EOD:
// a cup still NEW wasted no drink. Null for any other DUMP.
 String? get dumpStage;// RECALL (remake): one record per round, oldest first (see
// RecallRecord). The cup's own brew times above stay the first making.
 List<RecallRecord> get recalls;// RECALL rounds staff cancelled (recalled by mistake), oldest first:
// kept for audit with their cancelledAt, never counted as a RECALL.
 List<RecallRecord> get cancelledRecalls;// RECALL by QR: complete scans of this cup's label while it is CALL or
// DONE, counted within FlowHubCubit's RECALL scan window. FlowHub shows
// the progress (RECALL 1/3); reset when the window passes. Not sent to
// the cloud.
 int get recallScanCount; DateTime? get recallScanAt;
/// Create a copy of SubItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubItemCopyWith<SubItem> get copyWith => _$SubItemCopyWithImpl<SubItem>(this as SubItem, _$identity);

  /// Serializes this SubItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubItem&&(identical(other.menuName, menuName) || other.menuName == menuName)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&const DeepCollectionEquality().equals(other.logs, logs)&&(identical(other.isExtracting, isExtracting) || other.isExtracting == isExtracting)&&(identical(other.isError, isError) || other.isError == isError)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.currentStage, currentStage) || other.currentStage == currentStage)&&(identical(other.skuNo, skuNo) || other.skuNo == skuNo)&&(identical(other.temp, temp) || other.temp == temp)&&(identical(other.size, size) || other.size == size)&&const DeepCollectionEquality().equals(other.selectedOptions, selectedOptions)&&(identical(other.phaseStartedAt, phaseStartedAt) || other.phaseStartedAt == phaseStartedAt)&&(identical(other.phaseStartProgress, phaseStartProgress) || other.phaseStartProgress == phaseStartProgress)&&(identical(other.phaseTargetProgress, phaseTargetProgress) || other.phaseTargetProgress == phaseTargetProgress)&&(identical(other.phaseDurationSeconds, phaseDurationSeconds) || other.phaseDurationSeconds == phaseDurationSeconds)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.ledColorHex, ledColorHex) || other.ledColorHex == ledColorHex)&&(identical(other.manual, manual) || other.manual == manual)&&(identical(other.itemType, itemType) || other.itemType == itemType)&&(identical(other.orderType, orderType) || other.orderType == orderType)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.brewStartedAt, brewStartedAt) || other.brewStartedAt == brewStartedAt)&&(identical(other.brewStartedBy, brewStartedBy) || other.brewStartedBy == brewStartedBy)&&(identical(other.brewCompletedAt, brewCompletedAt) || other.brewCompletedAt == brewCompletedAt)&&(identical(other.brewCompletedBy, brewCompletedBy) || other.brewCompletedBy == brewCompletedBy)&&(identical(other.dumpedAt, dumpedAt) || other.dumpedAt == dumpedAt)&&(identical(other.dumpedBy, dumpedBy) || other.dumpedBy == dumpedBy)&&(identical(other.dumpReason, dumpReason) || other.dumpReason == dumpReason)&&(identical(other.dumpNote, dumpNote) || other.dumpNote == dumpNote)&&(identical(other.dumpStaff, dumpStaff) || other.dumpStaff == dumpStaff)&&(identical(other.dumpStage, dumpStage) || other.dumpStage == dumpStage)&&const DeepCollectionEquality().equals(other.recalls, recalls)&&const DeepCollectionEquality().equals(other.cancelledRecalls, cancelledRecalls)&&(identical(other.recallScanCount, recallScanCount) || other.recallScanCount == recallScanCount)&&(identical(other.recallScanAt, recallScanAt) || other.recallScanAt == recallScanAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,menuName,status,progress,const DeepCollectionEquality().hash(logs),isExtracting,isError,errorCode,currentStage,skuNo,temp,size,const DeepCollectionEquality().hash(selectedOptions),phaseStartedAt,phaseStartProgress,phaseTargetProgress,phaseDurationSeconds,stage,ledColorHex,manual,itemType,orderType,amount,brewStartedAt,brewStartedBy,brewCompletedAt,brewCompletedBy,dumpedAt,dumpedBy,dumpReason,dumpNote,dumpStaff,dumpStage,const DeepCollectionEquality().hash(recalls),const DeepCollectionEquality().hash(cancelledRecalls),recallScanCount,recallScanAt]);

@override
String toString() {
  return 'SubItem(menuName: $menuName, status: $status, progress: $progress, logs: $logs, isExtracting: $isExtracting, isError: $isError, errorCode: $errorCode, currentStage: $currentStage, skuNo: $skuNo, temp: $temp, size: $size, selectedOptions: $selectedOptions, phaseStartedAt: $phaseStartedAt, phaseStartProgress: $phaseStartProgress, phaseTargetProgress: $phaseTargetProgress, phaseDurationSeconds: $phaseDurationSeconds, stage: $stage, ledColorHex: $ledColorHex, manual: $manual, itemType: $itemType, orderType: $orderType, amount: $amount, brewStartedAt: $brewStartedAt, brewStartedBy: $brewStartedBy, brewCompletedAt: $brewCompletedAt, brewCompletedBy: $brewCompletedBy, dumpedAt: $dumpedAt, dumpedBy: $dumpedBy, dumpReason: $dumpReason, dumpNote: $dumpNote, dumpStaff: $dumpStaff, dumpStage: $dumpStage, recalls: $recalls, cancelledRecalls: $cancelledRecalls, recallScanCount: $recallScanCount, recallScanAt: $recallScanAt)';
}


}

/// @nodoc
abstract mixin class $SubItemCopyWith<$Res>  {
  factory $SubItemCopyWith(SubItem value, $Res Function(SubItem) _then) = _$SubItemCopyWithImpl;
@useResult
$Res call({
 String menuName, OrderStatus status, double progress, List<String> logs, bool isExtracting, bool isError, String? errorCode, String currentStage, String skuNo, String temp, String size, List<SelectedOption> selectedOptions, DateTime? phaseStartedAt, double phaseStartProgress, double phaseTargetProgress, int phaseDurationSeconds, ProductionStage stage, String? ledColorHex, bool manual, String? itemType,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) OrderType? orderType, int? amount, DateTime? brewStartedAt, String? brewStartedBy, DateTime? brewCompletedAt, String? brewCompletedBy, DateTime? dumpedAt, String? dumpedBy, String? dumpReason, String? dumpNote, String? dumpStaff, String? dumpStage, List<RecallRecord> recalls, List<RecallRecord> cancelledRecalls, int recallScanCount, DateTime? recallScanAt
});




}
/// @nodoc
class _$SubItemCopyWithImpl<$Res>
    implements $SubItemCopyWith<$Res> {
  _$SubItemCopyWithImpl(this._self, this._then);

  final SubItem _self;
  final $Res Function(SubItem) _then;

/// Create a copy of SubItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? menuName = null,Object? status = null,Object? progress = null,Object? logs = null,Object? isExtracting = null,Object? isError = null,Object? errorCode = freezed,Object? currentStage = null,Object? skuNo = null,Object? temp = null,Object? size = null,Object? selectedOptions = null,Object? phaseStartedAt = freezed,Object? phaseStartProgress = null,Object? phaseTargetProgress = null,Object? phaseDurationSeconds = null,Object? stage = null,Object? ledColorHex = freezed,Object? manual = null,Object? itemType = freezed,Object? orderType = freezed,Object? amount = freezed,Object? brewStartedAt = freezed,Object? brewStartedBy = freezed,Object? brewCompletedAt = freezed,Object? brewCompletedBy = freezed,Object? dumpedAt = freezed,Object? dumpedBy = freezed,Object? dumpReason = freezed,Object? dumpNote = freezed,Object? dumpStaff = freezed,Object? dumpStage = freezed,Object? recalls = null,Object? cancelledRecalls = null,Object? recallScanCount = null,Object? recallScanAt = freezed,}) {
  return _then(_self.copyWith(
menuName: null == menuName ? _self.menuName : menuName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,logs: null == logs ? _self.logs : logs // ignore: cast_nullable_to_non_nullable
as List<String>,isExtracting: null == isExtracting ? _self.isExtracting : isExtracting // ignore: cast_nullable_to_non_nullable
as bool,isError: null == isError ? _self.isError : isError // ignore: cast_nullable_to_non_nullable
as bool,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,currentStage: null == currentStage ? _self.currentStage : currentStage // ignore: cast_nullable_to_non_nullable
as String,skuNo: null == skuNo ? _self.skuNo : skuNo // ignore: cast_nullable_to_non_nullable
as String,temp: null == temp ? _self.temp : temp // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String,selectedOptions: null == selectedOptions ? _self.selectedOptions : selectedOptions // ignore: cast_nullable_to_non_nullable
as List<SelectedOption>,phaseStartedAt: freezed == phaseStartedAt ? _self.phaseStartedAt : phaseStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,phaseStartProgress: null == phaseStartProgress ? _self.phaseStartProgress : phaseStartProgress // ignore: cast_nullable_to_non_nullable
as double,phaseTargetProgress: null == phaseTargetProgress ? _self.phaseTargetProgress : phaseTargetProgress // ignore: cast_nullable_to_non_nullable
as double,phaseDurationSeconds: null == phaseDurationSeconds ? _self.phaseDurationSeconds : phaseDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as ProductionStage,ledColorHex: freezed == ledColorHex ? _self.ledColorHex : ledColorHex // ignore: cast_nullable_to_non_nullable
as String?,manual: null == manual ? _self.manual : manual // ignore: cast_nullable_to_non_nullable
as bool,itemType: freezed == itemType ? _self.itemType : itemType // ignore: cast_nullable_to_non_nullable
as String?,orderType: freezed == orderType ? _self.orderType : orderType // ignore: cast_nullable_to_non_nullable
as OrderType?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,brewStartedAt: freezed == brewStartedAt ? _self.brewStartedAt : brewStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,brewStartedBy: freezed == brewStartedBy ? _self.brewStartedBy : brewStartedBy // ignore: cast_nullable_to_non_nullable
as String?,brewCompletedAt: freezed == brewCompletedAt ? _self.brewCompletedAt : brewCompletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,brewCompletedBy: freezed == brewCompletedBy ? _self.brewCompletedBy : brewCompletedBy // ignore: cast_nullable_to_non_nullable
as String?,dumpedAt: freezed == dumpedAt ? _self.dumpedAt : dumpedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,dumpedBy: freezed == dumpedBy ? _self.dumpedBy : dumpedBy // ignore: cast_nullable_to_non_nullable
as String?,dumpReason: freezed == dumpReason ? _self.dumpReason : dumpReason // ignore: cast_nullable_to_non_nullable
as String?,dumpNote: freezed == dumpNote ? _self.dumpNote : dumpNote // ignore: cast_nullable_to_non_nullable
as String?,dumpStaff: freezed == dumpStaff ? _self.dumpStaff : dumpStaff // ignore: cast_nullable_to_non_nullable
as String?,dumpStage: freezed == dumpStage ? _self.dumpStage : dumpStage // ignore: cast_nullable_to_non_nullable
as String?,recalls: null == recalls ? _self.recalls : recalls // ignore: cast_nullable_to_non_nullable
as List<RecallRecord>,cancelledRecalls: null == cancelledRecalls ? _self.cancelledRecalls : cancelledRecalls // ignore: cast_nullable_to_non_nullable
as List<RecallRecord>,recallScanCount: null == recallScanCount ? _self.recallScanCount : recallScanCount // ignore: cast_nullable_to_non_nullable
as int,recallScanAt: freezed == recallScanAt ? _self.recallScanAt : recallScanAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SubItem].
extension SubItemPatterns on SubItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubItem value)  $default,){
final _that = this;
switch (_that) {
case _SubItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubItem value)?  $default,){
final _that = this;
switch (_that) {
case _SubItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String menuName,  OrderStatus status,  double progress,  List<String> logs,  bool isExtracting,  bool isError,  String? errorCode,  String currentStage,  String skuNo,  String temp,  String size,  List<SelectedOption> selectedOptions,  DateTime? phaseStartedAt,  double phaseStartProgress,  double phaseTargetProgress,  int phaseDurationSeconds,  ProductionStage stage,  String? ledColorHex,  bool manual,  String? itemType, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  OrderType? orderType,  int? amount,  DateTime? brewStartedAt,  String? brewStartedBy,  DateTime? brewCompletedAt,  String? brewCompletedBy,  DateTime? dumpedAt,  String? dumpedBy,  String? dumpReason,  String? dumpNote,  String? dumpStaff,  String? dumpStage,  List<RecallRecord> recalls,  List<RecallRecord> cancelledRecalls,  int recallScanCount,  DateTime? recallScanAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubItem() when $default != null:
return $default(_that.menuName,_that.status,_that.progress,_that.logs,_that.isExtracting,_that.isError,_that.errorCode,_that.currentStage,_that.skuNo,_that.temp,_that.size,_that.selectedOptions,_that.phaseStartedAt,_that.phaseStartProgress,_that.phaseTargetProgress,_that.phaseDurationSeconds,_that.stage,_that.ledColorHex,_that.manual,_that.itemType,_that.orderType,_that.amount,_that.brewStartedAt,_that.brewStartedBy,_that.brewCompletedAt,_that.brewCompletedBy,_that.dumpedAt,_that.dumpedBy,_that.dumpReason,_that.dumpNote,_that.dumpStaff,_that.dumpStage,_that.recalls,_that.cancelledRecalls,_that.recallScanCount,_that.recallScanAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String menuName,  OrderStatus status,  double progress,  List<String> logs,  bool isExtracting,  bool isError,  String? errorCode,  String currentStage,  String skuNo,  String temp,  String size,  List<SelectedOption> selectedOptions,  DateTime? phaseStartedAt,  double phaseStartProgress,  double phaseTargetProgress,  int phaseDurationSeconds,  ProductionStage stage,  String? ledColorHex,  bool manual,  String? itemType, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  OrderType? orderType,  int? amount,  DateTime? brewStartedAt,  String? brewStartedBy,  DateTime? brewCompletedAt,  String? brewCompletedBy,  DateTime? dumpedAt,  String? dumpedBy,  String? dumpReason,  String? dumpNote,  String? dumpStaff,  String? dumpStage,  List<RecallRecord> recalls,  List<RecallRecord> cancelledRecalls,  int recallScanCount,  DateTime? recallScanAt)  $default,) {final _that = this;
switch (_that) {
case _SubItem():
return $default(_that.menuName,_that.status,_that.progress,_that.logs,_that.isExtracting,_that.isError,_that.errorCode,_that.currentStage,_that.skuNo,_that.temp,_that.size,_that.selectedOptions,_that.phaseStartedAt,_that.phaseStartProgress,_that.phaseTargetProgress,_that.phaseDurationSeconds,_that.stage,_that.ledColorHex,_that.manual,_that.itemType,_that.orderType,_that.amount,_that.brewStartedAt,_that.brewStartedBy,_that.brewCompletedAt,_that.brewCompletedBy,_that.dumpedAt,_that.dumpedBy,_that.dumpReason,_that.dumpNote,_that.dumpStaff,_that.dumpStage,_that.recalls,_that.cancelledRecalls,_that.recallScanCount,_that.recallScanAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String menuName,  OrderStatus status,  double progress,  List<String> logs,  bool isExtracting,  bool isError,  String? errorCode,  String currentStage,  String skuNo,  String temp,  String size,  List<SelectedOption> selectedOptions,  DateTime? phaseStartedAt,  double phaseStartProgress,  double phaseTargetProgress,  int phaseDurationSeconds,  ProductionStage stage,  String? ledColorHex,  bool manual,  String? itemType, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  OrderType? orderType,  int? amount,  DateTime? brewStartedAt,  String? brewStartedBy,  DateTime? brewCompletedAt,  String? brewCompletedBy,  DateTime? dumpedAt,  String? dumpedBy,  String? dumpReason,  String? dumpNote,  String? dumpStaff,  String? dumpStage,  List<RecallRecord> recalls,  List<RecallRecord> cancelledRecalls,  int recallScanCount,  DateTime? recallScanAt)?  $default,) {final _that = this;
switch (_that) {
case _SubItem() when $default != null:
return $default(_that.menuName,_that.status,_that.progress,_that.logs,_that.isExtracting,_that.isError,_that.errorCode,_that.currentStage,_that.skuNo,_that.temp,_that.size,_that.selectedOptions,_that.phaseStartedAt,_that.phaseStartProgress,_that.phaseTargetProgress,_that.phaseDurationSeconds,_that.stage,_that.ledColorHex,_that.manual,_that.itemType,_that.orderType,_that.amount,_that.brewStartedAt,_that.brewStartedBy,_that.brewCompletedAt,_that.brewCompletedBy,_that.dumpedAt,_that.dumpedBy,_that.dumpReason,_that.dumpNote,_that.dumpStaff,_that.dumpStage,_that.recalls,_that.cancelledRecalls,_that.recallScanCount,_that.recallScanAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubItem extends SubItem {
  const _SubItem({this.menuName = '', this.status = OrderStatus.pending, this.progress = 0.0, final  List<String> logs = const [], this.isExtracting = false, this.isError = false, this.errorCode, this.currentStage = 'Pending', this.skuNo = '', this.temp = '', this.size = '', final  List<SelectedOption> selectedOptions = const [], this.phaseStartedAt, this.phaseStartProgress = 0.0, this.phaseTargetProgress = 0.0, this.phaseDurationSeconds = 0, this.stage = ProductionStage.none, this.ledColorHex, this.manual = false, this.itemType, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.orderType, this.amount, this.brewStartedAt, this.brewStartedBy, this.brewCompletedAt, this.brewCompletedBy, this.dumpedAt, this.dumpedBy, this.dumpReason, this.dumpNote, this.dumpStaff, this.dumpStage, final  List<RecallRecord> recalls = const [], final  List<RecallRecord> cancelledRecalls = const [], this.recallScanCount = 0, this.recallScanAt}): _logs = logs,_selectedOptions = selectedOptions,_recalls = recalls,_cancelledRecalls = cancelledRecalls,super._();
  factory _SubItem.fromJson(Map<String, dynamic> json) => _$SubItemFromJson(json);

@override@JsonKey() final  String menuName;
@override@JsonKey() final  OrderStatus status;
@override@JsonKey() final  double progress;
 final  List<String> _logs;
@override@JsonKey() List<String> get logs {
  if (_logs is EqualUnmodifiableListView) return _logs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_logs);
}

@override@JsonKey() final  bool isExtracting;
@override@JsonKey() final  bool isError;
@override final  String? errorCode;
@override@JsonKey() final  String currentStage;
// Real per-order customer selections, from a real kiosk order — e.g.
// 'ICED'/'HOT', 'MD'/'LG', and the exact options+quantities picked.
// Empty for orders with no real data yet (e.g. the dev test-order
// button), in which case the UI falls back to the menu's static
// default-recipe resolution instead.
@override@JsonKey() final  String skuNo;
@override@JsonKey() final  String temp;
@override@JsonKey() final  String size;
 final  List<SelectedOption> _selectedOptions;
@override@JsonKey() List<SelectedOption> get selectedOptions {
  if (_selectedOptions is EqualUnmodifiableListView) return _selectedOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_selectedOptions);
}

// Estimated-time gauge phase tracking (see GetRecipeTimingUseCase) — ALL
// production types use this same estimated-duration engine, not real
// hardware telemetry (Caye's own 0x24 packets only carry meaningful
// values for straight espresso, so they're display-text-only now — see
// _applyProgressToSubItem). The leader's periodic tick interpolates
// `progress` between phaseStartProgress and phaseTargetProgress over
// phaseDurationSeconds: the Nudof phase starts at label-DETACH (no real
// signal exists at all for it), the Caye phase starts at Caye's real
// 0x22 status=1 signal, and both hold just below their target until a
// real signal (Caye 0x22 status=3, or the QR complete scan for the
// final 1.0) snaps the value exactly. Null phaseStartedAt means no
// phase is currently active (e.g. still Pending, or already finalized).
@override final  DateTime? phaseStartedAt;
@override@JsonKey() final  double phaseStartProgress;
@override@JsonKey() final  double phaseTargetProgress;
@override@JsonKey() final  int phaseDurationSeconds;
// Bottom-bar-message-worthy production event — see ProductionStage.
@override@JsonKey() final  ProductionStage stage;
// WLED guidance-light color for this one drink (e.g. "#FF0000") — assigned
// once, in order, from a fixed 16-color rotation when the order's items
// are first created from a real kiosk order (see FlowHubCubit's kiosk-order
// handling), so two drinks in the SAME order never collide. Null for
// orders that never went through that path (e.g. synthetic test orders).
@override final  String? ledColorHex;
// POS (Smaregi) items: true = made by hand, never sent to a machine
// (Caye or the Nudof dispenser). Also true for an UNMAPPED SKU, which
// has no recipe.
@override@JsonKey() final  bool manual;
// POS item type (COFFEE, TEA, FOOD) and this cup's amount, kept for
// order sync; null for kiosk items.
@override final  String? itemType;
// Takeout or dine-in for this cup (POS / kiosk `items[].orderType`, or
// the order's own when it has one value); null when unknown. Shown as
// T / D next to the menu name, a hint for preparing the cup only.
// ignore: invalid_annotation_target
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  OrderType? orderType;
@override final  int? amount;
// Order sync times, each set once: brewing started when this cup's
// label was detached (or it was moved into BREW by hand); brewing
// completed at the complete-station scan (or a manual CALL). *By is
// the device that did it (e.g. `flow-qr-reader-call`, or this Hub).
@override final  DateTime? brewStartedAt;
@override final  String? brewStartedBy;
@override final  DateTime? brewCompletedAt;
@override final  String? brewCompletedBy;
// DUMP (a picked-up cup that was thrown away): set when staff mark the
// cup DUMP on its DONE label (also in an order marked DUMP as a whole,
// Order.dumpDueAt). The cup stays DONE (pickedUp); only these fields
// mark it. dumpedBy is the Hub that marked it.
@override final  DateTime? dumpedAt;
@override final  String? dumpedBy;
// The reason staff picked in the DUMP popup (DumpReason.code), the
// free text for OTHER, and the staff member (name) who recorded it.
@override final  String? dumpReason;
@override final  String? dumpNote;
@override final  String? dumpStaff;
// The cup's stage (NEW / BREW / CALL) when its order was DUMPed at EOD:
// a cup still NEW wasted no drink. Null for any other DUMP.
@override final  String? dumpStage;
// RECALL (remake): one record per round, oldest first (see
// RecallRecord). The cup's own brew times above stay the first making.
 final  List<RecallRecord> _recalls;
// RECALL (remake): one record per round, oldest first (see
// RecallRecord). The cup's own brew times above stay the first making.
@override@JsonKey() List<RecallRecord> get recalls {
  if (_recalls is EqualUnmodifiableListView) return _recalls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recalls);
}

// RECALL rounds staff cancelled (recalled by mistake), oldest first:
// kept for audit with their cancelledAt, never counted as a RECALL.
 final  List<RecallRecord> _cancelledRecalls;
// RECALL rounds staff cancelled (recalled by mistake), oldest first:
// kept for audit with their cancelledAt, never counted as a RECALL.
@override@JsonKey() List<RecallRecord> get cancelledRecalls {
  if (_cancelledRecalls is EqualUnmodifiableListView) return _cancelledRecalls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cancelledRecalls);
}

// RECALL by QR: complete scans of this cup's label while it is CALL or
// DONE, counted within FlowHubCubit's RECALL scan window. FlowHub shows
// the progress (RECALL 1/3); reset when the window passes. Not sent to
// the cloud.
@override@JsonKey() final  int recallScanCount;
@override final  DateTime? recallScanAt;

/// Create a copy of SubItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubItemCopyWith<_SubItem> get copyWith => __$SubItemCopyWithImpl<_SubItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubItem&&(identical(other.menuName, menuName) || other.menuName == menuName)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&const DeepCollectionEquality().equals(other._logs, _logs)&&(identical(other.isExtracting, isExtracting) || other.isExtracting == isExtracting)&&(identical(other.isError, isError) || other.isError == isError)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.currentStage, currentStage) || other.currentStage == currentStage)&&(identical(other.skuNo, skuNo) || other.skuNo == skuNo)&&(identical(other.temp, temp) || other.temp == temp)&&(identical(other.size, size) || other.size == size)&&const DeepCollectionEquality().equals(other._selectedOptions, _selectedOptions)&&(identical(other.phaseStartedAt, phaseStartedAt) || other.phaseStartedAt == phaseStartedAt)&&(identical(other.phaseStartProgress, phaseStartProgress) || other.phaseStartProgress == phaseStartProgress)&&(identical(other.phaseTargetProgress, phaseTargetProgress) || other.phaseTargetProgress == phaseTargetProgress)&&(identical(other.phaseDurationSeconds, phaseDurationSeconds) || other.phaseDurationSeconds == phaseDurationSeconds)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.ledColorHex, ledColorHex) || other.ledColorHex == ledColorHex)&&(identical(other.manual, manual) || other.manual == manual)&&(identical(other.itemType, itemType) || other.itemType == itemType)&&(identical(other.orderType, orderType) || other.orderType == orderType)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.brewStartedAt, brewStartedAt) || other.brewStartedAt == brewStartedAt)&&(identical(other.brewStartedBy, brewStartedBy) || other.brewStartedBy == brewStartedBy)&&(identical(other.brewCompletedAt, brewCompletedAt) || other.brewCompletedAt == brewCompletedAt)&&(identical(other.brewCompletedBy, brewCompletedBy) || other.brewCompletedBy == brewCompletedBy)&&(identical(other.dumpedAt, dumpedAt) || other.dumpedAt == dumpedAt)&&(identical(other.dumpedBy, dumpedBy) || other.dumpedBy == dumpedBy)&&(identical(other.dumpReason, dumpReason) || other.dumpReason == dumpReason)&&(identical(other.dumpNote, dumpNote) || other.dumpNote == dumpNote)&&(identical(other.dumpStaff, dumpStaff) || other.dumpStaff == dumpStaff)&&(identical(other.dumpStage, dumpStage) || other.dumpStage == dumpStage)&&const DeepCollectionEquality().equals(other._recalls, _recalls)&&const DeepCollectionEquality().equals(other._cancelledRecalls, _cancelledRecalls)&&(identical(other.recallScanCount, recallScanCount) || other.recallScanCount == recallScanCount)&&(identical(other.recallScanAt, recallScanAt) || other.recallScanAt == recallScanAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,menuName,status,progress,const DeepCollectionEquality().hash(_logs),isExtracting,isError,errorCode,currentStage,skuNo,temp,size,const DeepCollectionEquality().hash(_selectedOptions),phaseStartedAt,phaseStartProgress,phaseTargetProgress,phaseDurationSeconds,stage,ledColorHex,manual,itemType,orderType,amount,brewStartedAt,brewStartedBy,brewCompletedAt,brewCompletedBy,dumpedAt,dumpedBy,dumpReason,dumpNote,dumpStaff,dumpStage,const DeepCollectionEquality().hash(_recalls),const DeepCollectionEquality().hash(_cancelledRecalls),recallScanCount,recallScanAt]);

@override
String toString() {
  return 'SubItem(menuName: $menuName, status: $status, progress: $progress, logs: $logs, isExtracting: $isExtracting, isError: $isError, errorCode: $errorCode, currentStage: $currentStage, skuNo: $skuNo, temp: $temp, size: $size, selectedOptions: $selectedOptions, phaseStartedAt: $phaseStartedAt, phaseStartProgress: $phaseStartProgress, phaseTargetProgress: $phaseTargetProgress, phaseDurationSeconds: $phaseDurationSeconds, stage: $stage, ledColorHex: $ledColorHex, manual: $manual, itemType: $itemType, orderType: $orderType, amount: $amount, brewStartedAt: $brewStartedAt, brewStartedBy: $brewStartedBy, brewCompletedAt: $brewCompletedAt, brewCompletedBy: $brewCompletedBy, dumpedAt: $dumpedAt, dumpedBy: $dumpedBy, dumpReason: $dumpReason, dumpNote: $dumpNote, dumpStaff: $dumpStaff, dumpStage: $dumpStage, recalls: $recalls, cancelledRecalls: $cancelledRecalls, recallScanCount: $recallScanCount, recallScanAt: $recallScanAt)';
}


}

/// @nodoc
abstract mixin class _$SubItemCopyWith<$Res> implements $SubItemCopyWith<$Res> {
  factory _$SubItemCopyWith(_SubItem value, $Res Function(_SubItem) _then) = __$SubItemCopyWithImpl;
@override @useResult
$Res call({
 String menuName, OrderStatus status, double progress, List<String> logs, bool isExtracting, bool isError, String? errorCode, String currentStage, String skuNo, String temp, String size, List<SelectedOption> selectedOptions, DateTime? phaseStartedAt, double phaseStartProgress, double phaseTargetProgress, int phaseDurationSeconds, ProductionStage stage, String? ledColorHex, bool manual, String? itemType,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) OrderType? orderType, int? amount, DateTime? brewStartedAt, String? brewStartedBy, DateTime? brewCompletedAt, String? brewCompletedBy, DateTime? dumpedAt, String? dumpedBy, String? dumpReason, String? dumpNote, String? dumpStaff, String? dumpStage, List<RecallRecord> recalls, List<RecallRecord> cancelledRecalls, int recallScanCount, DateTime? recallScanAt
});




}
/// @nodoc
class __$SubItemCopyWithImpl<$Res>
    implements _$SubItemCopyWith<$Res> {
  __$SubItemCopyWithImpl(this._self, this._then);

  final _SubItem _self;
  final $Res Function(_SubItem) _then;

/// Create a copy of SubItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? menuName = null,Object? status = null,Object? progress = null,Object? logs = null,Object? isExtracting = null,Object? isError = null,Object? errorCode = freezed,Object? currentStage = null,Object? skuNo = null,Object? temp = null,Object? size = null,Object? selectedOptions = null,Object? phaseStartedAt = freezed,Object? phaseStartProgress = null,Object? phaseTargetProgress = null,Object? phaseDurationSeconds = null,Object? stage = null,Object? ledColorHex = freezed,Object? manual = null,Object? itemType = freezed,Object? orderType = freezed,Object? amount = freezed,Object? brewStartedAt = freezed,Object? brewStartedBy = freezed,Object? brewCompletedAt = freezed,Object? brewCompletedBy = freezed,Object? dumpedAt = freezed,Object? dumpedBy = freezed,Object? dumpReason = freezed,Object? dumpNote = freezed,Object? dumpStaff = freezed,Object? dumpStage = freezed,Object? recalls = null,Object? cancelledRecalls = null,Object? recallScanCount = null,Object? recallScanAt = freezed,}) {
  return _then(_SubItem(
menuName: null == menuName ? _self.menuName : menuName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,logs: null == logs ? _self._logs : logs // ignore: cast_nullable_to_non_nullable
as List<String>,isExtracting: null == isExtracting ? _self.isExtracting : isExtracting // ignore: cast_nullable_to_non_nullable
as bool,isError: null == isError ? _self.isError : isError // ignore: cast_nullable_to_non_nullable
as bool,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,currentStage: null == currentStage ? _self.currentStage : currentStage // ignore: cast_nullable_to_non_nullable
as String,skuNo: null == skuNo ? _self.skuNo : skuNo // ignore: cast_nullable_to_non_nullable
as String,temp: null == temp ? _self.temp : temp // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String,selectedOptions: null == selectedOptions ? _self._selectedOptions : selectedOptions // ignore: cast_nullable_to_non_nullable
as List<SelectedOption>,phaseStartedAt: freezed == phaseStartedAt ? _self.phaseStartedAt : phaseStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,phaseStartProgress: null == phaseStartProgress ? _self.phaseStartProgress : phaseStartProgress // ignore: cast_nullable_to_non_nullable
as double,phaseTargetProgress: null == phaseTargetProgress ? _self.phaseTargetProgress : phaseTargetProgress // ignore: cast_nullable_to_non_nullable
as double,phaseDurationSeconds: null == phaseDurationSeconds ? _self.phaseDurationSeconds : phaseDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as ProductionStage,ledColorHex: freezed == ledColorHex ? _self.ledColorHex : ledColorHex // ignore: cast_nullable_to_non_nullable
as String?,manual: null == manual ? _self.manual : manual // ignore: cast_nullable_to_non_nullable
as bool,itemType: freezed == itemType ? _self.itemType : itemType // ignore: cast_nullable_to_non_nullable
as String?,orderType: freezed == orderType ? _self.orderType : orderType // ignore: cast_nullable_to_non_nullable
as OrderType?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,brewStartedAt: freezed == brewStartedAt ? _self.brewStartedAt : brewStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,brewStartedBy: freezed == brewStartedBy ? _self.brewStartedBy : brewStartedBy // ignore: cast_nullable_to_non_nullable
as String?,brewCompletedAt: freezed == brewCompletedAt ? _self.brewCompletedAt : brewCompletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,brewCompletedBy: freezed == brewCompletedBy ? _self.brewCompletedBy : brewCompletedBy // ignore: cast_nullable_to_non_nullable
as String?,dumpedAt: freezed == dumpedAt ? _self.dumpedAt : dumpedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,dumpedBy: freezed == dumpedBy ? _self.dumpedBy : dumpedBy // ignore: cast_nullable_to_non_nullable
as String?,dumpReason: freezed == dumpReason ? _self.dumpReason : dumpReason // ignore: cast_nullable_to_non_nullable
as String?,dumpNote: freezed == dumpNote ? _self.dumpNote : dumpNote // ignore: cast_nullable_to_non_nullable
as String?,dumpStaff: freezed == dumpStaff ? _self.dumpStaff : dumpStaff // ignore: cast_nullable_to_non_nullable
as String?,dumpStage: freezed == dumpStage ? _self.dumpStage : dumpStage // ignore: cast_nullable_to_non_nullable
as String?,recalls: null == recalls ? _self._recalls : recalls // ignore: cast_nullable_to_non_nullable
as List<RecallRecord>,cancelledRecalls: null == cancelledRecalls ? _self._cancelledRecalls : cancelledRecalls // ignore: cast_nullable_to_non_nullable
as List<RecallRecord>,recallScanCount: null == recallScanCount ? _self.recallScanCount : recallScanCount // ignore: cast_nullable_to_non_nullable
as int,recallScanAt: freezed == recallScanAt ? _self.recallScanAt : recallScanAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
