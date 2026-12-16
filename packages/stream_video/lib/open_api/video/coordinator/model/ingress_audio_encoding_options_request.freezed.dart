// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ingress_audio_encoding_options_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IngressAudioEncodingOptionsRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as IngressAudioEncodingOptionsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IngressAudioEncodingOptionsRequest &&
            (identical(other.bitrate, _this.bitrate) ||
                other.bitrate == _this.bitrate) &&
            (identical(other.channels, _this.channels) ||
                other.channels == _this.channels) &&
            (identical(other.enableDtx, _this.enableDtx) ||
                other.enableDtx == _this.enableDtx));
  }

  @override
  int get hashCode {
    final _this = this as IngressAudioEncodingOptionsRequest;
    return Object.hash(
      runtimeType,
      _this.bitrate,
      _this.channels,
      _this.enableDtx,
    );
  }

  @override
  String toString() {
    final _this = this as IngressAudioEncodingOptionsRequest;
    return 'IngressAudioEncodingOptionsRequest(bitrate: ${_this.bitrate}, channels: ${_this.channels}, enableDtx: ${_this.enableDtx})';
  }
}
