// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'broadcast_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BroadcastInfo {
  /// Create a copy of BroadcastInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BroadcastInfoCopyWith<BroadcastInfo> get copyWith =>
      _$BroadcastInfoCopyWithImpl<BroadcastInfo>(
        this as BroadcastInfo,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as BroadcastInfo;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BroadcastInfo &&
            (identical(other.appId, _this.appId) ||
                other.appId == _this.appId) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.callSessionId, _this.callSessionId) ||
                other.callSessionId == _this.callSessionId) &&
            (identical(other.callType, _this.callType) ||
                other.callType == _this.callType) &&
            const DeepCollectionEquality().equals(
              other.creators,
              _this.creators,
            ) &&
            (identical(other.durationMin, _this.durationMin) ||
                other.durationMin == _this.durationMin) &&
            (identical(other.endedAt, _this.endedAt) ||
                other.endedAt == _this.endedAt) &&
            (identical(other.sourceMode, _this.sourceMode) ||
                other.sourceMode == _this.sourceMode) &&
            (identical(other.startedAt, _this.startedAt) ||
                other.startedAt == _this.startedAt));
  }

  @override
  int get hashCode {
    final _this = this as BroadcastInfo;
    return Object.hash(
      runtimeType,
      _this.appId,
      _this.callCid,
      _this.callSessionId,
      _this.callType,
      const DeepCollectionEquality().hash(_this.creators),
      _this.durationMin,
      _this.endedAt,
      _this.sourceMode,
      _this.startedAt,
    );
  }

  @override
  String toString() {
    final _this = this as BroadcastInfo;
    return 'BroadcastInfo(appId: ${_this.appId}, callCid: ${_this.callCid}, callSessionId: ${_this.callSessionId}, callType: ${_this.callType}, creators: ${_this.creators}, durationMin: ${_this.durationMin}, endedAt: ${_this.endedAt}, sourceMode: ${_this.sourceMode}, startedAt: ${_this.startedAt})';
  }
}

/// @nodoc
abstract mixin class $BroadcastInfoCopyWith<$Res> {
  factory $BroadcastInfoCopyWith(
    BroadcastInfo value,
    $Res Function(BroadcastInfo) _then,
  ) = _$BroadcastInfoCopyWithImpl;
  @useResult
  $Res call({
    int appId,
    String callCid,
    String callSessionId,
    String callType,
    List<String> creators,
    double durationMin,
    String endedAt,
    String? sourceMode,
    String startedAt,
  });
}

/// @nodoc
class _$BroadcastInfoCopyWithImpl<$Res>
    implements $BroadcastInfoCopyWith<$Res> {
  _$BroadcastInfoCopyWithImpl(this._self, this._then);

  final BroadcastInfo _self;
  final $Res Function(BroadcastInfo) _then;

  /// Create a copy of BroadcastInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? appId = null,
    Object? callCid = null,
    Object? callSessionId = null,
    Object? callType = null,
    Object? creators = null,
    Object? durationMin = null,
    Object? endedAt = null,
    Object? sourceMode = freezed,
    Object? startedAt = null,
  }) {
    return _then(
      BroadcastInfo(
        appId: null == appId
            ? _self.appId
            : appId // ignore: cast_nullable_to_non_nullable
                  as int,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        callSessionId: null == callSessionId
            ? _self.callSessionId
            : callSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        callType: null == callType
            ? _self.callType
            : callType // ignore: cast_nullable_to_non_nullable
                  as String,
        creators: null == creators
            ? _self.creators
            : creators // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        durationMin: null == durationMin
            ? _self.durationMin
            : durationMin // ignore: cast_nullable_to_non_nullable
                  as double,
        endedAt: null == endedAt
            ? _self.endedAt
            : endedAt // ignore: cast_nullable_to_non_nullable
                  as String,
        sourceMode: freezed == sourceMode
            ? _self.sourceMode
            : sourceMode // ignore: cast_nullable_to_non_nullable
                  as String?,
        startedAt: null == startedAt
            ? _self.startedAt
            : startedAt // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
