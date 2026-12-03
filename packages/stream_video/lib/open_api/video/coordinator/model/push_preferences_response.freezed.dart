// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'push_preferences_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PushPreferencesResponse {
  /// Create a copy of PushPreferencesResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PushPreferencesResponseCopyWith<PushPreferencesResponse> get copyWith =>
      _$PushPreferencesResponseCopyWithImpl<PushPreferencesResponse>(
        this as PushPreferencesResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PushPreferencesResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PushPreferencesResponse &&
            (identical(other.callLevel, _this.callLevel) ||
                other.callLevel == _this.callLevel) &&
            (identical(other.chatLevel, _this.chatLevel) ||
                other.chatLevel == _this.chatLevel) &&
            (identical(other.chatPreferences, _this.chatPreferences) ||
                other.chatPreferences == _this.chatPreferences) &&
            (identical(other.disabledUntil, _this.disabledUntil) ||
                other.disabledUntil == _this.disabledUntil) &&
            (identical(other.schedule, _this.schedule) ||
                other.schedule == _this.schedule));
  }

  @override
  int get hashCode {
    final _this = this as PushPreferencesResponse;
    return Object.hash(
      runtimeType,
      _this.callLevel,
      _this.chatLevel,
      _this.chatPreferences,
      _this.disabledUntil,
      _this.schedule,
    );
  }

  @override
  String toString() {
    final _this = this as PushPreferencesResponse;
    return 'PushPreferencesResponse(callLevel: ${_this.callLevel}, chatLevel: ${_this.chatLevel}, chatPreferences: ${_this.chatPreferences}, disabledUntil: ${_this.disabledUntil}, schedule: ${_this.schedule})';
  }
}

/// @nodoc
abstract mixin class $PushPreferencesResponseCopyWith<$Res> {
  factory $PushPreferencesResponseCopyWith(
    PushPreferencesResponse value,
    $Res Function(PushPreferencesResponse) _then,
  ) = _$PushPreferencesResponseCopyWithImpl;
  @useResult
  $Res call({
    String? callLevel,
    String? chatLevel,
    ChatPreferencesResponse? chatPreferences,
    DateTime? disabledUntil,
    PushScheduleResponse? schedule,
  });
}

/// @nodoc
class _$PushPreferencesResponseCopyWithImpl<$Res>
    implements $PushPreferencesResponseCopyWith<$Res> {
  _$PushPreferencesResponseCopyWithImpl(this._self, this._then);

  final PushPreferencesResponse _self;
  final $Res Function(PushPreferencesResponse) _then;

  /// Create a copy of PushPreferencesResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callLevel = freezed,
    Object? chatLevel = freezed,
    Object? chatPreferences = freezed,
    Object? disabledUntil = freezed,
    Object? schedule = freezed,
  }) {
    return _then(
      PushPreferencesResponse(
        callLevel: freezed == callLevel
            ? _self.callLevel
            : callLevel // ignore: cast_nullable_to_non_nullable
                  as String?,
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
        schedule: freezed == schedule
            ? _self.schedule
            : schedule // ignore: cast_nullable_to_non_nullable
                  as PushScheduleResponse?,
      ),
    );
  }
}
