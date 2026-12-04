// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'push_preference_input.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PushPreferenceInput {
  /// Create a copy of PushPreferenceInput
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PushPreferenceInputCopyWith<PushPreferenceInput> get copyWith =>
      _$PushPreferenceInputCopyWithImpl<PushPreferenceInput>(
        this as PushPreferenceInput,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PushPreferenceInput;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PushPreferenceInput &&
            (identical(other.callLevel, _this.callLevel) ||
                other.callLevel == _this.callLevel) &&
            (identical(other.channelCid, _this.channelCid) ||
                other.channelCid == _this.channelCid) &&
            (identical(other.chatLevel, _this.chatLevel) ||
                other.chatLevel == _this.chatLevel) &&
            (identical(other.chatPreferences, _this.chatPreferences) ||
                other.chatPreferences == _this.chatPreferences) &&
            (identical(other.disabledUntil, _this.disabledUntil) ||
                other.disabledUntil == _this.disabledUntil) &&
            (identical(other.removeDisable, _this.removeDisable) ||
                other.removeDisable == _this.removeDisable) &&
            (identical(other.removeSchedule, _this.removeSchedule) ||
                other.removeSchedule == _this.removeSchedule) &&
            (identical(other.schedule, _this.schedule) ||
                other.schedule == _this.schedule) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as PushPreferenceInput;
    return Object.hash(
      runtimeType,
      _this.callLevel,
      _this.channelCid,
      _this.chatLevel,
      _this.chatPreferences,
      _this.disabledUntil,
      _this.removeDisable,
      _this.removeSchedule,
      _this.schedule,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as PushPreferenceInput;
    return 'PushPreferenceInput(callLevel: ${_this.callLevel}, channelCid: ${_this.channelCid}, chatLevel: ${_this.chatLevel}, chatPreferences: ${_this.chatPreferences}, disabledUntil: ${_this.disabledUntil}, removeDisable: ${_this.removeDisable}, removeSchedule: ${_this.removeSchedule}, schedule: ${_this.schedule}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $PushPreferenceInputCopyWith<$Res> {
  factory $PushPreferenceInputCopyWith(
    PushPreferenceInput value,
    $Res Function(PushPreferenceInput) _then,
  ) = _$PushPreferenceInputCopyWithImpl;
  @useResult
  $Res call({
    PushPreferenceInputCallLevel? callLevel,
    String? channelCid,
    PushPreferenceInputChatLevel? chatLevel,
    ChatPreferencesInput? chatPreferences,
    DateTime? disabledUntil,
    bool? removeDisable,
    bool? removeSchedule,
    PushScheduleInput? schedule,
    String? userId,
  });
}

/// @nodoc
class _$PushPreferenceInputCopyWithImpl<$Res>
    implements $PushPreferenceInputCopyWith<$Res> {
  _$PushPreferenceInputCopyWithImpl(this._self, this._then);

  final PushPreferenceInput _self;
  final $Res Function(PushPreferenceInput) _then;

  /// Create a copy of PushPreferenceInput
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callLevel = freezed,
    Object? channelCid = freezed,
    Object? chatLevel = freezed,
    Object? chatPreferences = freezed,
    Object? disabledUntil = freezed,
    Object? removeDisable = freezed,
    Object? removeSchedule = freezed,
    Object? schedule = freezed,
    Object? userId = freezed,
  }) {
    return _then(
      PushPreferenceInput(
        callLevel: freezed == callLevel
            ? _self.callLevel
            : callLevel // ignore: cast_nullable_to_non_nullable
                  as PushPreferenceInputCallLevel?,
        channelCid: freezed == channelCid
            ? _self.channelCid
            : channelCid // ignore: cast_nullable_to_non_nullable
                  as String?,
        chatLevel: freezed == chatLevel
            ? _self.chatLevel
            : chatLevel // ignore: cast_nullable_to_non_nullable
                  as PushPreferenceInputChatLevel?,
        chatPreferences: freezed == chatPreferences
            ? _self.chatPreferences
            : chatPreferences // ignore: cast_nullable_to_non_nullable
                  as ChatPreferencesInput?,
        disabledUntil: freezed == disabledUntil
            ? _self.disabledUntil
            : disabledUntil // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        removeDisable: freezed == removeDisable
            ? _self.removeDisable
            : removeDisable // ignore: cast_nullable_to_non_nullable
                  as bool?,
        removeSchedule: freezed == removeSchedule
            ? _self.removeSchedule
            : removeSchedule // ignore: cast_nullable_to_non_nullable
                  as bool?,
        schedule: freezed == schedule
            ? _self.schedule
            : schedule // ignore: cast_nullable_to_non_nullable
                  as PushScheduleInput?,
        userId: freezed == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
