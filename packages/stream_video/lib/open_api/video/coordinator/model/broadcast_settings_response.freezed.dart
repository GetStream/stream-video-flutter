// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'broadcast_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BroadcastSettingsResponse {
  /// Create a copy of BroadcastSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BroadcastSettingsResponseCopyWith<BroadcastSettingsResponse> get copyWith =>
      _$BroadcastSettingsResponseCopyWithImpl<BroadcastSettingsResponse>(
        this as BroadcastSettingsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as BroadcastSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BroadcastSettingsResponse &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            (identical(other.hls, _this.hls) || other.hls == _this.hls) &&
            (identical(other.rtmp, _this.rtmp) || other.rtmp == _this.rtmp));
  }

  @override
  int get hashCode {
    final _this = this as BroadcastSettingsResponse;
    return Object.hash(runtimeType, _this.enabled, _this.hls, _this.rtmp);
  }

  @override
  String toString() {
    final _this = this as BroadcastSettingsResponse;
    return 'BroadcastSettingsResponse(enabled: ${_this.enabled}, hls: ${_this.hls}, rtmp: ${_this.rtmp})';
  }
}

/// @nodoc
abstract mixin class $BroadcastSettingsResponseCopyWith<$Res> {
  factory $BroadcastSettingsResponseCopyWith(
    BroadcastSettingsResponse value,
    $Res Function(BroadcastSettingsResponse) _then,
  ) = _$BroadcastSettingsResponseCopyWithImpl;
  @useResult
  $Res call({bool enabled, HLSSettingsResponse hls, RTMPSettingsResponse rtmp});
}

/// @nodoc
class _$BroadcastSettingsResponseCopyWithImpl<$Res>
    implements $BroadcastSettingsResponseCopyWith<$Res> {
  _$BroadcastSettingsResponseCopyWithImpl(this._self, this._then);

  final BroadcastSettingsResponse _self;
  final $Res Function(BroadcastSettingsResponse) _then;

  /// Create a copy of BroadcastSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? enabled = null, Object? hls = null, Object? rtmp = null}) {
    return _then(
      BroadcastSettingsResponse(
        enabled: null == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        hls: null == hls
            ? _self.hls
            : hls // ignore: cast_nullable_to_non_nullable
                  as HLSSettingsResponse,
        rtmp: null == rtmp
            ? _self.rtmp
            : rtmp // ignore: cast_nullable_to_non_nullable
                  as RTMPSettingsResponse,
      ),
    );
  }
}
