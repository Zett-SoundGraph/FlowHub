// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'board_content_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BoardContentState {

/// Boards with a catalog, by name.
 List<BoardCatalog> get boards;/// The content picked per board (deviceId: contentId).
 Map<String, String> get selectedContent;/// How long a switched content stays (0: until switched again).
 int get contentDurationSec; String? get selectedCampaignId;/// Promotion Boards the campaign goes to; empty: every one.
 Set<String> get promoTargets; int get promoPriority; int get promoDurationSec; bool get isSending;/// The last command sent, shown under the buttons.
 String? get lastSent;
/// Create a copy of BoardContentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoardContentStateCopyWith<BoardContentState> get copyWith => _$BoardContentStateCopyWithImpl<BoardContentState>(this as BoardContentState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BoardContentState&&const DeepCollectionEquality().equals(other.boards, boards)&&const DeepCollectionEquality().equals(other.selectedContent, selectedContent)&&(identical(other.contentDurationSec, contentDurationSec) || other.contentDurationSec == contentDurationSec)&&(identical(other.selectedCampaignId, selectedCampaignId) || other.selectedCampaignId == selectedCampaignId)&&const DeepCollectionEquality().equals(other.promoTargets, promoTargets)&&(identical(other.promoPriority, promoPriority) || other.promoPriority == promoPriority)&&(identical(other.promoDurationSec, promoDurationSec) || other.promoDurationSec == promoDurationSec)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&(identical(other.lastSent, lastSent) || other.lastSent == lastSent));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(boards),const DeepCollectionEquality().hash(selectedContent),contentDurationSec,selectedCampaignId,const DeepCollectionEquality().hash(promoTargets),promoPriority,promoDurationSec,isSending,lastSent);

@override
String toString() {
  return 'BoardContentState(boards: $boards, selectedContent: $selectedContent, contentDurationSec: $contentDurationSec, selectedCampaignId: $selectedCampaignId, promoTargets: $promoTargets, promoPriority: $promoPriority, promoDurationSec: $promoDurationSec, isSending: $isSending, lastSent: $lastSent)';
}


}

/// @nodoc
abstract mixin class $BoardContentStateCopyWith<$Res>  {
  factory $BoardContentStateCopyWith(BoardContentState value, $Res Function(BoardContentState) _then) = _$BoardContentStateCopyWithImpl;
@useResult
$Res call({
 List<BoardCatalog> boards, Map<String, String> selectedContent, int contentDurationSec, String? selectedCampaignId, Set<String> promoTargets, int promoPriority, int promoDurationSec, bool isSending, String? lastSent
});




}
/// @nodoc
class _$BoardContentStateCopyWithImpl<$Res>
    implements $BoardContentStateCopyWith<$Res> {
  _$BoardContentStateCopyWithImpl(this._self, this._then);

  final BoardContentState _self;
  final $Res Function(BoardContentState) _then;

/// Create a copy of BoardContentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? boards = null,Object? selectedContent = null,Object? contentDurationSec = null,Object? selectedCampaignId = freezed,Object? promoTargets = null,Object? promoPriority = null,Object? promoDurationSec = null,Object? isSending = null,Object? lastSent = freezed,}) {
  return _then(_self.copyWith(
boards: null == boards ? _self.boards : boards // ignore: cast_nullable_to_non_nullable
as List<BoardCatalog>,selectedContent: null == selectedContent ? _self.selectedContent : selectedContent // ignore: cast_nullable_to_non_nullable
as Map<String, String>,contentDurationSec: null == contentDurationSec ? _self.contentDurationSec : contentDurationSec // ignore: cast_nullable_to_non_nullable
as int,selectedCampaignId: freezed == selectedCampaignId ? _self.selectedCampaignId : selectedCampaignId // ignore: cast_nullable_to_non_nullable
as String?,promoTargets: null == promoTargets ? _self.promoTargets : promoTargets // ignore: cast_nullable_to_non_nullable
as Set<String>,promoPriority: null == promoPriority ? _self.promoPriority : promoPriority // ignore: cast_nullable_to_non_nullable
as int,promoDurationSec: null == promoDurationSec ? _self.promoDurationSec : promoDurationSec // ignore: cast_nullable_to_non_nullable
as int,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,lastSent: freezed == lastSent ? _self.lastSent : lastSent // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BoardContentState].
extension BoardContentStatePatterns on BoardContentState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BoardContentState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BoardContentState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BoardContentState value)  $default,){
final _that = this;
switch (_that) {
case _BoardContentState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BoardContentState value)?  $default,){
final _that = this;
switch (_that) {
case _BoardContentState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<BoardCatalog> boards,  Map<String, String> selectedContent,  int contentDurationSec,  String? selectedCampaignId,  Set<String> promoTargets,  int promoPriority,  int promoDurationSec,  bool isSending,  String? lastSent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BoardContentState() when $default != null:
return $default(_that.boards,_that.selectedContent,_that.contentDurationSec,_that.selectedCampaignId,_that.promoTargets,_that.promoPriority,_that.promoDurationSec,_that.isSending,_that.lastSent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<BoardCatalog> boards,  Map<String, String> selectedContent,  int contentDurationSec,  String? selectedCampaignId,  Set<String> promoTargets,  int promoPriority,  int promoDurationSec,  bool isSending,  String? lastSent)  $default,) {final _that = this;
switch (_that) {
case _BoardContentState():
return $default(_that.boards,_that.selectedContent,_that.contentDurationSec,_that.selectedCampaignId,_that.promoTargets,_that.promoPriority,_that.promoDurationSec,_that.isSending,_that.lastSent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<BoardCatalog> boards,  Map<String, String> selectedContent,  int contentDurationSec,  String? selectedCampaignId,  Set<String> promoTargets,  int promoPriority,  int promoDurationSec,  bool isSending,  String? lastSent)?  $default,) {final _that = this;
switch (_that) {
case _BoardContentState() when $default != null:
return $default(_that.boards,_that.selectedContent,_that.contentDurationSec,_that.selectedCampaignId,_that.promoTargets,_that.promoPriority,_that.promoDurationSec,_that.isSending,_that.lastSent);case _:
  return null;

}
}

}

/// @nodoc


class _BoardContentState implements BoardContentState {
  const _BoardContentState({final  List<BoardCatalog> boards = const <BoardCatalog>[], final  Map<String, String> selectedContent = const <String, String>{}, this.contentDurationSec = 0, this.selectedCampaignId, final  Set<String> promoTargets = const <String>{}, this.promoPriority = 1, this.promoDurationSec = 0, this.isSending = false, this.lastSent}): _boards = boards,_selectedContent = selectedContent,_promoTargets = promoTargets;
  

/// Boards with a catalog, by name.
 final  List<BoardCatalog> _boards;
/// Boards with a catalog, by name.
@override@JsonKey() List<BoardCatalog> get boards {
  if (_boards is EqualUnmodifiableListView) return _boards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_boards);
}

/// The content picked per board (deviceId: contentId).
 final  Map<String, String> _selectedContent;
/// The content picked per board (deviceId: contentId).
@override@JsonKey() Map<String, String> get selectedContent {
  if (_selectedContent is EqualUnmodifiableMapView) return _selectedContent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_selectedContent);
}

/// How long a switched content stays (0: until switched again).
@override@JsonKey() final  int contentDurationSec;
@override final  String? selectedCampaignId;
/// Promotion Boards the campaign goes to; empty: every one.
 final  Set<String> _promoTargets;
/// Promotion Boards the campaign goes to; empty: every one.
@override@JsonKey() Set<String> get promoTargets {
  if (_promoTargets is EqualUnmodifiableSetView) return _promoTargets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_promoTargets);
}

@override@JsonKey() final  int promoPriority;
@override@JsonKey() final  int promoDurationSec;
@override@JsonKey() final  bool isSending;
/// The last command sent, shown under the buttons.
@override final  String? lastSent;

/// Create a copy of BoardContentState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoardContentStateCopyWith<_BoardContentState> get copyWith => __$BoardContentStateCopyWithImpl<_BoardContentState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BoardContentState&&const DeepCollectionEquality().equals(other._boards, _boards)&&const DeepCollectionEquality().equals(other._selectedContent, _selectedContent)&&(identical(other.contentDurationSec, contentDurationSec) || other.contentDurationSec == contentDurationSec)&&(identical(other.selectedCampaignId, selectedCampaignId) || other.selectedCampaignId == selectedCampaignId)&&const DeepCollectionEquality().equals(other._promoTargets, _promoTargets)&&(identical(other.promoPriority, promoPriority) || other.promoPriority == promoPriority)&&(identical(other.promoDurationSec, promoDurationSec) || other.promoDurationSec == promoDurationSec)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&(identical(other.lastSent, lastSent) || other.lastSent == lastSent));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_boards),const DeepCollectionEquality().hash(_selectedContent),contentDurationSec,selectedCampaignId,const DeepCollectionEquality().hash(_promoTargets),promoPriority,promoDurationSec,isSending,lastSent);

@override
String toString() {
  return 'BoardContentState(boards: $boards, selectedContent: $selectedContent, contentDurationSec: $contentDurationSec, selectedCampaignId: $selectedCampaignId, promoTargets: $promoTargets, promoPriority: $promoPriority, promoDurationSec: $promoDurationSec, isSending: $isSending, lastSent: $lastSent)';
}


}

/// @nodoc
abstract mixin class _$BoardContentStateCopyWith<$Res> implements $BoardContentStateCopyWith<$Res> {
  factory _$BoardContentStateCopyWith(_BoardContentState value, $Res Function(_BoardContentState) _then) = __$BoardContentStateCopyWithImpl;
@override @useResult
$Res call({
 List<BoardCatalog> boards, Map<String, String> selectedContent, int contentDurationSec, String? selectedCampaignId, Set<String> promoTargets, int promoPriority, int promoDurationSec, bool isSending, String? lastSent
});




}
/// @nodoc
class __$BoardContentStateCopyWithImpl<$Res>
    implements _$BoardContentStateCopyWith<$Res> {
  __$BoardContentStateCopyWithImpl(this._self, this._then);

  final _BoardContentState _self;
  final $Res Function(_BoardContentState) _then;

/// Create a copy of BoardContentState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? boards = null,Object? selectedContent = null,Object? contentDurationSec = null,Object? selectedCampaignId = freezed,Object? promoTargets = null,Object? promoPriority = null,Object? promoDurationSec = null,Object? isSending = null,Object? lastSent = freezed,}) {
  return _then(_BoardContentState(
boards: null == boards ? _self._boards : boards // ignore: cast_nullable_to_non_nullable
as List<BoardCatalog>,selectedContent: null == selectedContent ? _self._selectedContent : selectedContent // ignore: cast_nullable_to_non_nullable
as Map<String, String>,contentDurationSec: null == contentDurationSec ? _self.contentDurationSec : contentDurationSec // ignore: cast_nullable_to_non_nullable
as int,selectedCampaignId: freezed == selectedCampaignId ? _self.selectedCampaignId : selectedCampaignId // ignore: cast_nullable_to_non_nullable
as String?,promoTargets: null == promoTargets ? _self._promoTargets : promoTargets // ignore: cast_nullable_to_non_nullable
as Set<String>,promoPriority: null == promoPriority ? _self.promoPriority : promoPriority // ignore: cast_nullable_to_non_nullable
as int,promoDurationSec: null == promoDurationSec ? _self.promoDurationSec : promoDurationSec // ignore: cast_nullable_to_non_nullable
as int,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,lastSent: freezed == lastSent ? _self.lastSent : lastSent // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
