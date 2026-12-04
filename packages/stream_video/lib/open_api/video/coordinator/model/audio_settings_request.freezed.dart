// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audio_settings_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AudioSettingsRequest {
  /// Create a copy of AudioSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AudioSettingsRequestCopyWith<AudioSettingsRequest> get copyWith =>
      _$AudioSettingsRequestCopyWithImpl<AudioSettingsRequest>(
        this as AudioSettingsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AudioSettingsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AudioSettingsRequest &&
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
    final _this = this as AudioSettingsRequest;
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
    final _this = this as AudioSettingsRequest;
    return 'AudioSettingsRequest(accessRequestEnabled: ${_this.accessRequestEnabled}, defaultDevice: ${_this.defaultDevice}, hifiAudioEnabled: ${_this.hifiAudioEnabled}, micDefaultOn: ${_this.micDefaultOn}, noiseCancellation: ${_this.noiseCancellation}, opusDtxEnabled: ${_this.opusDtxEnabled}, redundantCodingEnabled: ${_this.redundantCodingEnabled}, speakerDefaultOn: ${_this.speakerDefaultOn})';
  }
}

/// @nodoc
abstract mixin class $AudioSettingsRequestCopyWith<$Res> {
  factory $AudioSettingsRequestCopyWith(
    AudioSettingsRequest value,
    $Res Function(AudioSettingsRequest) _then,
  ) = _$AudioSettingsRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? accessRequestEnabled,
    AudioDefaultDevice defaultDevice,
    bool? hifiAudioEnabled,
    bool? micDefaultOn,
    NoiseCancellationSettings? noiseCancellation,
    bool? opusDtxEnabled,
    bool? redundantCodingEnabled,
    bool? speakerDefaultOn,
  });
}

/// @nodoc
class _$AudioSettingsRequestCopyWithImpl<$Res>
    implements $AudioSettingsRequestCopyWith<$Res> {
  _$AudioSettingsRequestCopyWithImpl(this._self, this._then);

  final AudioSettingsRequest _self;
  final $Res Function(AudioSettingsRequest) _then;

  /// Create a copy of AudioSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessRequestEnabled = freezed,
    Object? defaultDevice = null,
    Object? hifiAudioEnabled = freezed,
    Object? micDefaultOn = freezed,
    Object? noiseCancellation = freezed,
    Object? opusDtxEnabled = freezed,
    Object? redundantCodingEnabled = freezed,
    Object? speakerDefaultOn = freezed,
  }) {
    return _then(
      AudioSettingsRequest(
        accessRequestEnabled: freezed == accessRequestEnabled
            ? _self.accessRequestEnabled
            : accessRequestEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        defaultDevice: null == defaultDevice
            ? _self.defaultDevice
            : defaultDevice // ignore: cast_nullable_to_non_nullable
                  as AudioDefaultDevice,
        hifiAudioEnabled: freezed == hifiAudioEnabled
            ? _self.hifiAudioEnabled
            : hifiAudioEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        micDefaultOn: freezed == micDefaultOn
            ? _self.micDefaultOn
            : micDefaultOn // ignore: cast_nullable_to_non_nullable
                  as bool?,
        noiseCancellation: freezed == noiseCancellation
            ? _self.noiseCancellation
            : noiseCancellation // ignore: cast_nullable_to_non_nullable
                  as NoiseCancellationSettings?,
        opusDtxEnabled: freezed == opusDtxEnabled
            ? _self.opusDtxEnabled
            : opusDtxEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        redundantCodingEnabled: freezed == redundantCodingEnabled
            ? _self.redundantCodingEnabled
            : redundantCodingEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        speakerDefaultOn: freezed == speakerDefaultOn
            ? _self.speakerDefaultOn
            : speakerDefaultOn // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
