// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ingress_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IngressSettingsResponse {
  /// Create a copy of IngressSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IngressSettingsResponseCopyWith<IngressSettingsResponse> get copyWith =>
      _$IngressSettingsResponseCopyWithImpl<IngressSettingsResponse>(
        this as IngressSettingsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as IngressSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IngressSettingsResponse &&
            (identical(
                  other.audioEncodingOptions,
                  _this.audioEncodingOptions,
                ) ||
                other.audioEncodingOptions == _this.audioEncodingOptions) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            const DeepCollectionEquality().equals(
              other.videoEncodingOptions,
              _this.videoEncodingOptions,
            ));
  }

  @override
  int get hashCode {
    final _this = this as IngressSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.audioEncodingOptions,
      _this.enabled,
      const DeepCollectionEquality().hash(_this.videoEncodingOptions),
    );
  }

  @override
  String toString() {
    final _this = this as IngressSettingsResponse;
    return 'IngressSettingsResponse(audioEncodingOptions: ${_this.audioEncodingOptions}, enabled: ${_this.enabled}, videoEncodingOptions: ${_this.videoEncodingOptions})';
  }
}

/// @nodoc
abstract mixin class $IngressSettingsResponseCopyWith<$Res> {
  factory $IngressSettingsResponseCopyWith(
    IngressSettingsResponse value,
    $Res Function(IngressSettingsResponse) _then,
  ) = _$IngressSettingsResponseCopyWithImpl;
  @useResult
  $Res call({
    IngressAudioEncodingResponse? audioEncodingOptions,
    bool enabled,
    Map<String, IngressVideoEncodingResponse>? videoEncodingOptions,
  });
}

/// @nodoc
class _$IngressSettingsResponseCopyWithImpl<$Res>
    implements $IngressSettingsResponseCopyWith<$Res> {
  _$IngressSettingsResponseCopyWithImpl(this._self, this._then);

  final IngressSettingsResponse _self;
  final $Res Function(IngressSettingsResponse) _then;

  /// Create a copy of IngressSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? audioEncodingOptions = freezed,
    Object? enabled = null,
    Object? videoEncodingOptions = freezed,
  }) {
    return _then(
      IngressSettingsResponse(
        audioEncodingOptions: freezed == audioEncodingOptions
            ? _self.audioEncodingOptions
            : audioEncodingOptions // ignore: cast_nullable_to_non_nullable
                  as IngressAudioEncodingResponse?,
        enabled: null == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        videoEncodingOptions: freezed == videoEncodingOptions
            ? _self.videoEncodingOptions
            : videoEncodingOptions // ignore: cast_nullable_to_non_nullable
                  as Map<String, IngressVideoEncodingResponse>?,
      ),
    );
  }
}
