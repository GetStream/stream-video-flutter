// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_push_preferences_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelPushPreferencesResponse {
  /// Create a copy of ChannelPushPreferencesResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChannelPushPreferencesResponseCopyWith<ChannelPushPreferencesResponse>
  get copyWith =>
      _$ChannelPushPreferencesResponseCopyWithImpl<
        ChannelPushPreferencesResponse
      >(this as ChannelPushPreferencesResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ChannelPushPreferencesResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChannelPushPreferencesResponse &&
            (identical(other.chatLevel, _this.chatLevel) ||
                other.chatLevel == _this.chatLevel) &&
            (identical(other.chatPreferences, _this.chatPreferences) ||
                other.chatPreferences == _this.chatPreferences) &&
            (identical(other.disabledUntil, _this.disabledUntil) ||
                other.disabledUntil == _this.disabledUntil));
  }

  @override
  int get hashCode {
    final _this = this as ChannelPushPreferencesResponse;
    return Object.hash(
      runtimeType,
      _this.chatLevel,
      _this.chatPreferences,
      _this.disabledUntil,
    );
  }

  @override
  String toString() {
    final _this = this as ChannelPushPreferencesResponse;
    return 'ChannelPushPreferencesResponse(chatLevel: ${_this.chatLevel}, chatPreferences: ${_this.chatPreferences}, disabledUntil: ${_this.disabledUntil})';
  }
}

/// @nodoc
abstract mixin class $ChannelPushPreferencesResponseCopyWith<$Res> {
  factory $ChannelPushPreferencesResponseCopyWith(
    ChannelPushPreferencesResponse value,
    $Res Function(ChannelPushPreferencesResponse) _then,
  ) = _$ChannelPushPreferencesResponseCopyWithImpl;
  @useResult
  $Res call({
    String? chatLevel,
    ChatPreferencesResponse? chatPreferences,
    DateTime? disabledUntil,
  });
}

/// @nodoc
class _$ChannelPushPreferencesResponseCopyWithImpl<$Res>
    implements $ChannelPushPreferencesResponseCopyWith<$Res> {
  _$ChannelPushPreferencesResponseCopyWithImpl(this._self, this._then);

  final ChannelPushPreferencesResponse _self;
  final $Res Function(ChannelPushPreferencesResponse) _then;

  /// Create a copy of ChannelPushPreferencesResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatLevel = freezed,
    Object? chatPreferences = freezed,
    Object? disabledUntil = freezed,
  }) {
    return _then(
      ChannelPushPreferencesResponse(
        chatLevel: freezed == chatLevel
            ? _self.chatLevel
            : chatLevel // ignore: cast_nullable_to_non_nullable
                  as String?,
        chatPreferences: freezed == chatPreferences
            ? _self.chatPreferences
            : chatPreferences // ignore: cast_nullable_to_non_nullable
                  as ChatPreferencesResponse?,
        disabledUntil: freezed == disabledUntil
            ? _self.disabledUntil
            : disabledUntil // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}
