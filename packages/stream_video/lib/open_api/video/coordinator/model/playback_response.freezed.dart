// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlaybackResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackResponse &&
            (identical(other.playlistUrl, _this.playlistUrl) ||
                other.playlistUrl == _this.playlistUrl) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.statsToken, _this.statsToken) ||
                other.statsToken == _this.statsToken) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as PlaybackResponse;
    return Object.hash(
      runtimeType,
      _this.playlistUrl,
      _this.reason,
      _this.statsToken,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as PlaybackResponse;
    return 'PlaybackResponse(playlistUrl: ${_this.playlistUrl}, reason: ${_this.reason}, statsToken: ${_this.statsToken}, type: ${_this.type})';
  }
}
