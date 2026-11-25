// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_manager_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UpdateManagerState {

 UpdateManagerStatus get status;// FlowManager store ID from the device record; empty until loaded.
 String get storeId; List<StoreDevice> get devices;// Latest progress report per deviceId (highest seq).
 Map<String, FlowAppUpdateProgress> get progress;// Devices whose update request is being sent right now.
 Set<String> get requesting;// When the device list was last read successfully.
 DateTime? get loadedAt;// Whether this tablet is connected to Flow Cloud.
 bool get tabletOnline;// Devices whose card is open.
 Set<String> get expanded;// Builds per device, read when its card opens.
 Map<String, List<DeviceBuild>> get builds;// The build picked per device (update target or rollback target).
 Map<String, int> get selected; UpdateBanner? get banner;// Device to scroll to ("View"); [focusSeq] changes on every request.
 String? get focusDeviceId; int get focusSeq;
/// Create a copy of UpdateManagerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateManagerStateCopyWith<UpdateManagerState> get copyWith => _$UpdateManagerStateCopyWithImpl<UpdateManagerState>(this as UpdateManagerState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateManagerState&&(identical(other.status, status) || other.status == status)&&(identical(other.storeId, storeId) || other.storeId == storeId)&&const DeepCollectionEquality().equals(other.devices, devices)&&const DeepCollectionEquality().equals(other.progress, progress)&&const DeepCollectionEquality().equals(other.requesting, requesting)&&(identical(other.loadedAt, loadedAt) || other.loadedAt == loadedAt)&&(identical(other.tabletOnline, tabletOnline) || other.tabletOnline == tabletOnline)&&const DeepCollectionEquality().equals(other.expanded, expanded)&&const DeepCollectionEquality().equals(other.builds, builds)&&const DeepCollectionEquality().equals(other.selected, selected)&&(identical(other.banner, banner) || other.banner == banner)&&(identical(other.focusDeviceId, focusDeviceId) || other.focusDeviceId == focusDeviceId)&&(identical(other.focusSeq, focusSeq) || other.focusSeq == focusSeq));
}


@override
int get hashCode => Object.hash(runtimeType,status,storeId,const DeepCollectionEquality().hash(devices),const DeepCollectionEquality().hash(progress),const DeepCollectionEquality().hash(requesting),loadedAt,tabletOnline,const DeepCollectionEquality().hash(expanded),const DeepCollectionEquality().hash(builds),const DeepCollectionEquality().hash(selected),banner,focusDeviceId,focusSeq);

@override
String toString() {
  return 'UpdateManagerState(status: $status, storeId: $storeId, devices: $devices, progress: $progress, requesting: $requesting, loadedAt: $loadedAt, tabletOnline: $tabletOnline, expanded: $expanded, builds: $builds, selected: $selected, banner: $banner, focusDeviceId: $focusDeviceId, focusSeq: $focusSeq)';
}


}

/// @nodoc
abstract mixin class $UpdateManagerStateCopyWith<$Res>  {
  factory $UpdateManagerStateCopyWith(UpdateManagerState value, $Res Function(UpdateManagerState) _then) = _$UpdateManagerStateCopyWithImpl;
@useResult
$Res call({
 UpdateManagerStatus status, String storeId, List<StoreDevice> devices, Map<String, FlowAppUpdateProgress> progress, Set<String> requesting, DateTime? loadedAt, bool tabletOnline, Set<String> expanded, Map<String, List<DeviceBuild>> builds, Map<String, int> selected, UpdateBanner? banner, String? focusDeviceId, int focusSeq
});




}
/// @nodoc
class _$UpdateManagerStateCopyWithImpl<$Res>
    implements $UpdateManagerStateCopyWith<$Res> {
  _$UpdateManagerStateCopyWithImpl(this._self, this._then);

  final UpdateManagerState _self;
  final $Res Function(UpdateManagerState) _then;

/// Create a copy of UpdateManagerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? storeId = null,Object? devices = null,Object? progress = null,Object? requesting = null,Object? loadedAt = freezed,Object? tabletOnline = null,Object? expanded = null,Object? builds = null,Object? selected = null,Object? banner = freezed,Object? focusDeviceId = freezed,Object? focusSeq = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UpdateManagerStatus,storeId: null == storeId ? _self.storeId : storeId // ignore: cast_nullable_to_non_nullable
as String,devices: null == devices ? _self.devices : devices // ignore: cast_nullable_to_non_nullable
as List<StoreDevice>,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as Map<String, FlowAppUpdateProgress>,requesting: null == requesting ? _self.requesting : requesting // ignore: cast_nullable_to_non_nullable
as Set<String>,loadedAt: freezed == loadedAt ? _self.loadedAt : loadedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,tabletOnline: null == tabletOnline ? _self.tabletOnline : tabletOnline // ignore: cast_nullable_to_non_nullable
as bool,expanded: null == expanded ? _self.expanded : expanded // ignore: cast_nullable_to_non_nullable
as Set<String>,builds: null == builds ? _self.builds : builds // ignore: cast_nullable_to_non_nullable
as Map<String, List<DeviceBuild>>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as Map<String, int>,banner: freezed == banner ? _self.banner : banner // ignore: cast_nullable_to_non_nullable
as UpdateBanner?,focusDeviceId: freezed == focusDeviceId ? _self.focusDeviceId : focusDeviceId // ignore: cast_nullable_to_non_nullable
as String?,focusSeq: null == focusSeq ? _self.focusSeq : focusSeq // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateManagerState].
extension UpdateManagerStatePatterns on UpdateManagerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateManagerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateManagerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateManagerState value)  $default,){
final _that = this;
switch (_that) {
case _UpdateManagerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateManagerState value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateManagerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UpdateManagerStatus status,  String storeId,  List<StoreDevice> devices,  Map<String, FlowAppUpdateProgress> progress,  Set<String> requesting,  DateTime? loadedAt,  bool tabletOnline,  Set<String> expanded,  Map<String, List<DeviceBuild>> builds,  Map<String, int> selected,  UpdateBanner? banner,  String? focusDeviceId,  int focusSeq)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateManagerState() when $default != null:
return $default(_that.status,_that.storeId,_that.devices,_that.progress,_that.requesting,_that.loadedAt,_that.tabletOnline,_that.expanded,_that.builds,_that.selected,_that.banner,_that.focusDeviceId,_that.focusSeq);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UpdateManagerStatus status,  String storeId,  List<StoreDevice> devices,  Map<String, FlowAppUpdateProgress> progress,  Set<String> requesting,  DateTime? loadedAt,  bool tabletOnline,  Set<String> expanded,  Map<String, List<DeviceBuild>> builds,  Map<String, int> selected,  UpdateBanner? banner,  String? focusDeviceId,  int focusSeq)  $default,) {final _that = this;
switch (_that) {
case _UpdateManagerState():
return $default(_that.status,_that.storeId,_that.devices,_that.progress,_that.requesting,_that.loadedAt,_that.tabletOnline,_that.expanded,_that.builds,_that.selected,_that.banner,_that.focusDeviceId,_that.focusSeq);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UpdateManagerStatus status,  String storeId,  List<StoreDevice> devices,  Map<String, FlowAppUpdateProgress> progress,  Set<String> requesting,  DateTime? loadedAt,  bool tabletOnline,  Set<String> expanded,  Map<String, List<DeviceBuild>> builds,  Map<String, int> selected,  UpdateBanner? banner,  String? focusDeviceId,  int focusSeq)?  $default,) {final _that = this;
switch (_that) {
case _UpdateManagerState() when $default != null:
return $default(_that.status,_that.storeId,_that.devices,_that.progress,_that.requesting,_that.loadedAt,_that.tabletOnline,_that.expanded,_that.builds,_that.selected,_that.banner,_that.focusDeviceId,_that.focusSeq);case _:
  return null;

}
}

}

/// @nodoc


class _UpdateManagerState implements UpdateManagerState {
  const _UpdateManagerState({this.status = UpdateManagerStatus.loading, this.storeId = '', final  List<StoreDevice> devices = const <StoreDevice>[], final  Map<String, FlowAppUpdateProgress> progress = const <String, FlowAppUpdateProgress>{}, final  Set<String> requesting = const <String>{}, this.loadedAt, this.tabletOnline = true, final  Set<String> expanded = const <String>{}, final  Map<String, List<DeviceBuild>> builds = const <String, List<DeviceBuild>>{}, final  Map<String, int> selected = const <String, int>{}, this.banner, this.focusDeviceId, this.focusSeq = 0}): _devices = devices,_progress = progress,_requesting = requesting,_expanded = expanded,_builds = builds,_selected = selected;
  

@override@JsonKey() final  UpdateManagerStatus status;
// FlowManager store ID from the device record; empty until loaded.
@override@JsonKey() final  String storeId;
 final  List<StoreDevice> _devices;
@override@JsonKey() List<StoreDevice> get devices {
  if (_devices is EqualUnmodifiableListView) return _devices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_devices);
}

// Latest progress report per deviceId (highest seq).
 final  Map<String, FlowAppUpdateProgress> _progress;
// Latest progress report per deviceId (highest seq).
@override@JsonKey() Map<String, FlowAppUpdateProgress> get progress {
  if (_progress is EqualUnmodifiableMapView) return _progress;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_progress);
}

// Devices whose update request is being sent right now.
 final  Set<String> _requesting;
// Devices whose update request is being sent right now.
@override@JsonKey() Set<String> get requesting {
  if (_requesting is EqualUnmodifiableSetView) return _requesting;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_requesting);
}

// When the device list was last read successfully.
@override final  DateTime? loadedAt;
// Whether this tablet is connected to Flow Cloud.
@override@JsonKey() final  bool tabletOnline;
// Devices whose card is open.
 final  Set<String> _expanded;
// Devices whose card is open.
@override@JsonKey() Set<String> get expanded {
  if (_expanded is EqualUnmodifiableSetView) return _expanded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_expanded);
}

// Builds per device, read when its card opens.
 final  Map<String, List<DeviceBuild>> _builds;
// Builds per device, read when its card opens.
@override@JsonKey() Map<String, List<DeviceBuild>> get builds {
  if (_builds is EqualUnmodifiableMapView) return _builds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_builds);
}

// The build picked per device (update target or rollback target).
 final  Map<String, int> _selected;
// The build picked per device (update target or rollback target).
@override@JsonKey() Map<String, int> get selected {
  if (_selected is EqualUnmodifiableMapView) return _selected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_selected);
}

@override final  UpdateBanner? banner;
// Device to scroll to ("View"); [focusSeq] changes on every request.
@override final  String? focusDeviceId;
@override@JsonKey() final  int focusSeq;

/// Create a copy of UpdateManagerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateManagerStateCopyWith<_UpdateManagerState> get copyWith => __$UpdateManagerStateCopyWithImpl<_UpdateManagerState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateManagerState&&(identical(other.status, status) || other.status == status)&&(identical(other.storeId, storeId) || other.storeId == storeId)&&const DeepCollectionEquality().equals(other._devices, _devices)&&const DeepCollectionEquality().equals(other._progress, _progress)&&const DeepCollectionEquality().equals(other._requesting, _requesting)&&(identical(other.loadedAt, loadedAt) || other.loadedAt == loadedAt)&&(identical(other.tabletOnline, tabletOnline) || other.tabletOnline == tabletOnline)&&const DeepCollectionEquality().equals(other._expanded, _expanded)&&const DeepCollectionEquality().equals(other._builds, _builds)&&const DeepCollectionEquality().equals(other._selected, _selected)&&(identical(other.banner, banner) || other.banner == banner)&&(identical(other.focusDeviceId, focusDeviceId) || other.focusDeviceId == focusDeviceId)&&(identical(other.focusSeq, focusSeq) || other.focusSeq == focusSeq));
}


@override
int get hashCode => Object.hash(runtimeType,status,storeId,const DeepCollectionEquality().hash(_devices),const DeepCollectionEquality().hash(_progress),const DeepCollectionEquality().hash(_requesting),loadedAt,tabletOnline,const DeepCollectionEquality().hash(_expanded),const DeepCollectionEquality().hash(_builds),const DeepCollectionEquality().hash(_selected),banner,focusDeviceId,focusSeq);

@override
String toString() {
  return 'UpdateManagerState(status: $status, storeId: $storeId, devices: $devices, progress: $progress, requesting: $requesting, loadedAt: $loadedAt, tabletOnline: $tabletOnline, expanded: $expanded, builds: $builds, selected: $selected, banner: $banner, focusDeviceId: $focusDeviceId, focusSeq: $focusSeq)';
}


}

/// @nodoc
abstract mixin class _$UpdateManagerStateCopyWith<$Res> implements $UpdateManagerStateCopyWith<$Res> {
  factory _$UpdateManagerStateCopyWith(_UpdateManagerState value, $Res Function(_UpdateManagerState) _then) = __$UpdateManagerStateCopyWithImpl;
@override @useResult
$Res call({
 UpdateManagerStatus status, String storeId, List<StoreDevice> devices, Map<String, FlowAppUpdateProgress> progress, Set<String> requesting, DateTime? loadedAt, bool tabletOnline, Set<String> expanded, Map<String, List<DeviceBuild>> builds, Map<String, int> selected, UpdateBanner? banner, String? focusDeviceId, int focusSeq
});




}
/// @nodoc
class __$UpdateManagerStateCopyWithImpl<$Res>
    implements _$UpdateManagerStateCopyWith<$Res> {
  __$UpdateManagerStateCopyWithImpl(this._self, this._then);

  final _UpdateManagerState _self;
  final $Res Function(_UpdateManagerState) _then;

/// Create a copy of UpdateManagerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? storeId = null,Object? devices = null,Object? progress = null,Object? requesting = null,Object? loadedAt = freezed,Object? tabletOnline = null,Object? expanded = null,Object? builds = null,Object? selected = null,Object? banner = freezed,Object? focusDeviceId = freezed,Object? focusSeq = null,}) {
  return _then(_UpdateManagerState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UpdateManagerStatus,storeId: null == storeId ? _self.storeId : storeId // ignore: cast_nullable_to_non_nullable
as String,devices: null == devices ? _self._devices : devices // ignore: cast_nullable_to_non_nullable
as List<StoreDevice>,progress: null == progress ? _self._progress : progress // ignore: cast_nullable_to_non_nullable
as Map<String, FlowAppUpdateProgress>,requesting: null == requesting ? _self._requesting : requesting // ignore: cast_nullable_to_non_nullable
as Set<String>,loadedAt: freezed == loadedAt ? _self.loadedAt : loadedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,tabletOnline: null == tabletOnline ? _self.tabletOnline : tabletOnline // ignore: cast_nullable_to_non_nullable
as bool,expanded: null == expanded ? _self._expanded : expanded // ignore: cast_nullable_to_non_nullable
as Set<String>,builds: null == builds ? _self._builds : builds // ignore: cast_nullable_to_non_nullable
as Map<String, List<DeviceBuild>>,selected: null == selected ? _self._selected : selected // ignore: cast_nullable_to_non_nullable
as Map<String, int>,banner: freezed == banner ? _self.banner : banner // ignore: cast_nullable_to_non_nullable
as UpdateBanner?,focusDeviceId: freezed == focusDeviceId ? _self.focusDeviceId : focusDeviceId // ignore: cast_nullable_to_non_nullable
as String?,focusSeq: null == focusSeq ? _self.focusSeq : focusSeq // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
