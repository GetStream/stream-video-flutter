// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audio_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AudioSettingsResponse {
  /// Create a copy of AudioSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AudioSettingsResponseCopyWith<AudioSettingsResponse> get copyWith =>
      _$AudioSettingsResponseCopyWithImpl<AudioSettingsResponse>(
        this as AudioSettingsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AudioSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AudioSettingsResponse &&
            (identical(
                  other.accessRequestEnabled,
                  _this.accessRequestEnabled,
                ) ||
                other.accessRequestEnabled == _this.accessRequestEnabled) &&
            (identical(other.defaultDevice, _this.defaultDevice) ||
                other.defaultDevice == _this.defaultDevice) &&
            (identical(other.hifiAudioEnabled, _this.hifiAudioEnabled) ||
                other.hifiAudioEnabled == _this.hifiAudioEnabled) &&
            (identical(other.micDefaultOn, _this.micDefaultOn) ||
                other.micDefaultOn == _this.micDefaultOn) &&
            (identical(other.noiseCancellation, _this.noiseCancellation) ||
                other.noiseCancellation == _this.noiseCancellation) &&
            (identical(other.opusDtxEnabled, _this.opusDtxEnabled) ||
                other.opusDtxEnabled == _this.opusDtxEnabled) &&
            (identical(
                  other.redundantCodingEnabled,
                  _this.redundantCodingEnabled,
                ) ||
                other.redundantCodingEnabled == _this.redundantCodingEnabled) &&
            (identical(other.speakerDefaultOn, _this.speakerDefaultOn) ||
                other.speakerDefaultOn == _this.speakerDefaultOn));
  }

  @override
  int get hashCode {
    final _this = this as AudioSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.accessRequestEnabled,
      _this.defaultDevice,
      _this.hifiAudioEnabled,
      _this.micDefaultOn,
      _this.noiseCancellation,
      _this.opusDtxEnabled,
      _this.redundantCodingEnabled,
      _this.speakerDefaultOn,
    );
  }

  @override
  String toString() {
    final _this = this as AudioSettingsResponse;
    return 'AudioSettingsResponse(accessRequestEnabled: ${_this.accessRequestEnabled}, defaultDevice: ${_this.defaultDevice}, hifiAudioEnabled: ${_this.hifiAudioEnabled}, micDefaultOn: ${_this.micDefaultOn}, noiseCancellation: ${_this.noiseCancellation}, opusDtxEnabled: ${_this.opusDtxEnabled}, redundantCodingEnabled: ${_this.redundantCodingEnabled}, speakerDefaultOn: ${_this.speakerDefaultOn})';
  }
}

/// @nodoc
abstract mixin class $AudioSettingsResponseCopyWith<$Res> {
  factory $AudioSettingsResponseCopyWith(
    AudioSettingsResponse value,
    $Res Function(AudioSettingsResponse) _then,
  ) = _$AudioSettingsResponseCopyWithImpl;
  @useResult
  $Res call({
    bool accessRequestEnabled,
    AudioDefaultDevice defaultDevice,
    bool hifiAudioEnabled,
    bool micDefaultOn,
    NoiseCancellationSettings? noiseCancellation,
    bool opusDtxEnabled,
    bool redundantCodingEnabled,
    bool speakerDefaultOn,
  });
}

/// @nodoc
class _$AudioSettingsResponseCopyWithImpl<$Res>
    implements $AudioSettingsResponseCopyWith<$Res> {
  _$AudioSettingsResponseCopyWithImpl(this._self, this._then);

  final AudioSettingsResponse _self;
  final $Res Function(AudioSettingsResponse) _then;

  /// Create a copy of AudioSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessRequestEnabled = null,
    Object? defaultDevice = null,
    Object? hifiAudioEnabled = null,
    Object? micDefaultOn = null,
    Object? noiseCancellation = freezed,
    Object? opusDtxEnabled = null,
    Object? redundantCodingEnabled = null,
    Object? speakerDefaultOn = null,
  }) {
    return _then(
      AudioSettingsResponse(
        accessRequestEnabled: null == accessRequestEnabled
            ? _self.accessRequestEnabled
            : accessRequestEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        defaultDevice: null == defaultDevice
            ? _self.defaultDevice
            : defaultDevice // ignore: cast_nullable_to_non_nullable
                  as AudioDefaultDevice,
        hifiAudioEnabled: null == hifiAudioEnabled
            ? _self.hifiAudioEnabled
            : hifiAudioEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        micDefaultOn: null == micDefaultOn
            ? _self.micDefaultOn
            : micDefaultOn // ignore: cast_nullable_to_non_nullable
                  as bool,
        noiseCancellation: freezed == noiseCancellation
            ? _self.noiseCancellation
            : noiseCancellation // ignore: cast_nullable_to_non_nullable
                  as NoiseCancellationSettings?,
        opusDtxEnabled: null == opusDtxEnabled
            ? _self.opusDtxEnabled
            : opusDtxEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        redundantCodingEnabled: null == redundantCodingEnabled
            ? _self.redundantCodingEnabled
            : redundantCodingEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        speakerDefaultOn: null == speakerDefaultOn
            ? _self.speakerDefaultOn
            : speakerDefaultOn // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}
