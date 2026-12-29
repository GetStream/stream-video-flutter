// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as CallRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRequest &&
            (identical(other.channelCid, _this.channelCid) ||
                other.channelCid == _this.channelCid) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.settingsOverride, _this.settingsOverride) ||
                other.settingsOverride == _this.settingsOverride) &&
            (identical(other.startsAt, _this.startsAt) ||
                other.startsAt == _this.startsAt) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.video, _this.video) ||
                other.video == _this.video));
  }

  @override
  int get hashCode {
    final _this = this as CallRequest;
    return Object.hash(
      runtimeType,
      _this.channelCid,
      const DeepCollectionEquality().hash(_this.custom),
      const DeepCollectionEquality().hash(_this.members),
      _this.settingsOverride,
      _this.startsAt,
      _this.team,
      _this.video,
    );
  }

  @override
  String toString() {
    final _this = this as CallRequest;
    return 'CallRequest(channelCid: ${_this.channelCid}, custom: ${_this.custom}, members: ${_this.members}, settingsOverride: ${_this.settingsOverride}, startsAt: ${_this.startsAt}, team: ${_this.team}, video: ${_this.video})';
  }
}
