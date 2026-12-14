// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_call_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JoinCallResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as JoinCallResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is JoinCallResponse &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.created, _this.created) ||
                other.created == _this.created) &&
            (identical(other.credentials, _this.credentials) ||
                other.credentials == _this.credentials) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.membership, _this.membership) ||
                other.membership == _this.membership) &&
            const DeepCollectionEquality().equals(
              other.ownCapabilities,
              _this.ownCapabilities,
            ) &&
            (identical(other.playback, _this.playback) ||
                other.playback == _this.playback) &&
            (identical(other.ringId, _this.ringId) ||
                other.ringId == _this.ringId) &&
            (identical(other.statsOptions, _this.statsOptions) ||
                other.statsOptions == _this.statsOptions));
  }

  @override
  int get hashCode {
    final _this = this as JoinCallResponse;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.created,
      _this.credentials,
      _this.duration,
      const DeepCollectionEquality().hash(_this.members),
      _this.membership,
      const DeepCollectionEquality().hash(_this.ownCapabilities),
      _this.playback,
      _this.ringId,
      _this.statsOptions,
    );
  }

  @override
  String toString() {
    final _this = this as JoinCallResponse;
    return 'JoinCallResponse(call: ${_this.call}, created: ${_this.created}, credentials: ${_this.credentials}, duration: ${_this.duration}, members: ${_this.members}, membership: ${_this.membership}, ownCapabilities: ${_this.ownCapabilities}, playback: ${_this.playback}, ringId: ${_this.ringId}, statsOptions: ${_this.statsOptions})';
  }
}
