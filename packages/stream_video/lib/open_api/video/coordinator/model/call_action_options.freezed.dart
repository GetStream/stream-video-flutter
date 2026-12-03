// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_action_options.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallActionOptions {
  /// Create a copy of CallActionOptions
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallActionOptionsCopyWith<CallActionOptions> get copyWith =>
      _$CallActionOptionsCopyWithImpl<CallActionOptions>(
        this as CallActionOptions,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallActionOptions;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallActionOptions &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.flagReason, _this.flagReason) ||
                other.flagReason == _this.flagReason) &&
            (identical(other.kickReason, _this.kickReason) ||
                other.kickReason == _this.kickReason) &&
            (identical(other.muteAudio, _this.muteAudio) ||
                other.muteAudio == _this.muteAudio) &&
            (identical(other.muteVideo, _this.muteVideo) ||
                other.muteVideo == _this.muteVideo) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.warningText, _this.warningText) ||
                other.warningText == _this.warningText));
  }

  @override
  int get hashCode {
    final _this = this as CallActionOptions;
    return Object.hash(
      runtimeType,
      _this.duration,
      _this.flagReason,
      _this.kickReason,
      _this.muteAudio,
      _this.muteVideo,
      _this.reason,
      _this.warningText,
    );
  }

  @override
  String toString() {
    final _this = this as CallActionOptions;
    return 'CallActionOptions(duration: ${_this.duration}, flagReason: ${_this.flagReason}, kickReason: ${_this.kickReason}, muteAudio: ${_this.muteAudio}, muteVideo: ${_this.muteVideo}, reason: ${_this.reason}, warningText: ${_this.warningText})';
  }
}

/// @nodoc
abstract mixin class $CallActionOptionsCopyWith<$Res> {
  factory $CallActionOptionsCopyWith(
    CallActionOptions value,
    $Res Function(CallActionOptions) _then,
  ) = _$CallActionOptionsCopyWithImpl;
  @useResult
  $Res call({
    int? duration,
    String? flagReason,
    String? kickReason,
    bool? muteAudio,
    bool? muteVideo,
    String? reason,
    String? warningText,
  });
}

/// @nodoc
class _$CallActionOptionsCopyWithImpl<$Res>
    implements $CallActionOptionsCopyWith<$Res> {
  _$CallActionOptionsCopyWithImpl(this._self, this._then);

  final CallActionOptions _self;
  final $Res Function(CallActionOptions) _then;

  /// Create a copy of CallActionOptions
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? duration = freezed,
    Object? flagReason = freezed,
    Object? kickReason = freezed,
    Object? muteAudio = freezed,
    Object? muteVideo = freezed,
    Object? reason = freezed,
    Object? warningText = freezed,
  }) {
    return _then(
      CallActionOptions(
        duration: freezed == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as int?,
        flagReason: freezed == flagReason
            ? _self.flagReason
            : flagReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        kickReason: freezed == kickReason
            ? _self.kickReason
            : kickReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        muteAudio: freezed == muteAudio
            ? _self.muteAudio
            : muteAudio // ignore: cast_nullable_to_non_nullable
                  as bool?,
        muteVideo: freezed == muteVideo
            ? _self.muteVideo
            : muteVideo // ignore: cast_nullable_to_non_nullable
                  as bool?,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        warningText: freezed == warningText
            ? _self.warningText
            : warningText // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
