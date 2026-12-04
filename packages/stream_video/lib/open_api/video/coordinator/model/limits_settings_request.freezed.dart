// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'limits_settings_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LimitsSettingsRequest {
  /// Create a copy of LimitsSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LimitsSettingsRequestCopyWith<LimitsSettingsRequest> get copyWith =>
      _$LimitsSettingsRequestCopyWithImpl<LimitsSettingsRequest>(
        this as LimitsSettingsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as LimitsSettingsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LimitsSettingsRequest &&
            (identical(other.maxDurationSeconds, _this.maxDurationSeconds) ||
                other.maxDurationSeconds == _this.maxDurationSeconds) &&
            (identical(other.maxParticipants, _this.maxParticipants) ||
                other.maxParticipants == _this.maxParticipants) &&
            (identical(
                  other.maxParticipantsExcludeOwner,
                  _this.maxParticipantsExcludeOwner,
                ) ||
                other.maxParticipantsExcludeOwner ==
                    _this.maxParticipantsExcludeOwner) &&
            const DeepCollectionEquality().equals(
              other.maxParticipantsExcludeRoles,
              _this.maxParticipantsExcludeRoles,
            ));
  }

  @override
  int get hashCode {
    final _this = this as LimitsSettingsRequest;
    return Object.hash(
      runtimeType,
      _this.maxDurationSeconds,
      _this.maxParticipants,
      _this.maxParticipantsExcludeOwner,
      const DeepCollectionEquality().hash(_this.maxParticipantsExcludeRoles),
    );
  }

  @override
  String toString() {
    final _this = this as LimitsSettingsRequest;
    return 'LimitsSettingsRequest(maxDurationSeconds: ${_this.maxDurationSeconds}, maxParticipants: ${_this.maxParticipants}, maxParticipantsExcludeOwner: ${_this.maxParticipantsExcludeOwner}, maxParticipantsExcludeRoles: ${_this.maxParticipantsExcludeRoles})';
  }
}

/// @nodoc
abstract mixin class $LimitsSettingsRequestCopyWith<$Res> {
  factory $LimitsSettingsRequestCopyWith(
    LimitsSettingsRequest value,
    $Res Function(LimitsSettingsRequest) _then,
  ) = _$LimitsSettingsRequestCopyWithImpl;
  @useResult
  $Res call({
    int? maxDurationSeconds,
    int? maxParticipants,
    bool? maxParticipantsExcludeOwner,
    List<String>? maxParticipantsExcludeRoles,
  });
}

/// @nodoc
class _$LimitsSettingsRequestCopyWithImpl<$Res>
    implements $LimitsSettingsRequestCopyWith<$Res> {
  _$LimitsSettingsRequestCopyWithImpl(this._self, this._then);

  final LimitsSettingsRequest _self;
  final $Res Function(LimitsSettingsRequest) _then;

  /// Create a copy of LimitsSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? maxDurationSeconds = freezed,
    Object? maxParticipants = freezed,
    Object? maxParticipantsExcludeOwner = freezed,
    Object? maxParticipantsExcludeRoles = freezed,
  }) {
    return _then(
      LimitsSettingsRequest(
        maxDurationSeconds: freezed == maxDurationSeconds
            ? _self.maxDurationSeconds
            : maxDurationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        maxParticipants: freezed == maxParticipants
            ? _self.maxParticipants
            : maxParticipants // ignore: cast_nullable_to_non_nullable
                  as int?,
        maxParticipantsExcludeOwner: freezed == maxParticipantsExcludeOwner
            ? _self.maxParticipantsExcludeOwner
            : maxParticipantsExcludeOwner // ignore: cast_nullable_to_non_nullable
                  as bool?,
        maxParticipantsExcludeRoles: freezed == maxParticipantsExcludeRoles
            ? _self.maxParticipantsExcludeRoles
            : maxParticipantsExcludeRoles // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
      ),
    );
  }
}
