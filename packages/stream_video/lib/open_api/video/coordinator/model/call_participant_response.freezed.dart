// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_participant_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallParticipantResponse {
  /// Create a copy of CallParticipantResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallParticipantResponseCopyWith<CallParticipantResponse> get copyWith =>
      _$CallParticipantResponseCopyWithImpl<CallParticipantResponse>(
        this as CallParticipantResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallParticipantResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallParticipantResponse &&
            (identical(other.joinedAt, _this.joinedAt) ||
                other.joinedAt == _this.joinedAt) &&
            (identical(other.role, _this.role) || other.role == _this.role) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as CallParticipantResponse;
    return Object.hash(
      runtimeType,
      _this.joinedAt,
      _this.role,
      _this.user,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as CallParticipantResponse;
    return 'CallParticipantResponse(joinedAt: ${_this.joinedAt}, role: ${_this.role}, user: ${_this.user}, userSessionId: ${_this.userSessionId})';
  }
}

/// @nodoc
abstract mixin class $CallParticipantResponseCopyWith<$Res> {
  factory $CallParticipantResponseCopyWith(
    CallParticipantResponse value,
    $Res Function(CallParticipantResponse) _then,
  ) = _$CallParticipantResponseCopyWithImpl;
  @useResult
  $Res call({
    DateTime joinedAt,
    String role,
    UserResponse user,
    String userSessionId,
  });
}

/// @nodoc
class _$CallParticipantResponseCopyWithImpl<$Res>
    implements $CallParticipantResponseCopyWith<$Res> {
  _$CallParticipantResponseCopyWithImpl(this._self, this._then);

  final CallParticipantResponse _self;
  final $Res Function(CallParticipantResponse) _then;

  /// Create a copy of CallParticipantResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? joinedAt = null,
    Object? role = null,
    Object? user = null,
    Object? userSessionId = null,
  }) {
    return _then(
      CallParticipantResponse(
        joinedAt: null == joinedAt
            ? _self.joinedAt
            : joinedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        role: null == role
            ? _self.role
            : role // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
        userSessionId: null == userSessionId
            ? _self.userSessionId
            : userSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
