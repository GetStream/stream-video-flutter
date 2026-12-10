// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mute_users_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MuteUsersRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as MuteUsersRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MuteUsersRequest &&
            (identical(other.audio, _this.audio) ||
                other.audio == _this.audio) &&
            (identical(other.muteAllUsers, _this.muteAllUsers) ||
                other.muteAllUsers == _this.muteAllUsers) &&
            (identical(other.screenshare, _this.screenshare) ||
                other.screenshare == _this.screenshare) &&
            (identical(other.screenshareAudio, _this.screenshareAudio) ||
                other.screenshareAudio == _this.screenshareAudio) &&
            const DeepCollectionEquality().equals(
              other.userIds,
              _this.userIds,
            ) &&
            (identical(other.video, _this.video) ||
                other.video == _this.video));
  }

  @override
  int get hashCode {
    final _this = this as MuteUsersRequest;
    return Object.hash(
      runtimeType,
      _this.audio,
      _this.muteAllUsers,
      _this.screenshare,
      _this.screenshareAudio,
      const DeepCollectionEquality().hash(_this.userIds),
      _this.video,
    );
  }

  @override
  String toString() {
    final _this = this as MuteUsersRequest;
    return 'MuteUsersRequest(audio: ${_this.audio}, muteAllUsers: ${_this.muteAllUsers}, screenshare: ${_this.screenshare}, screenshareAudio: ${_this.screenshareAudio}, userIds: ${_this.userIds}, video: ${_this.video})';
  }
}
