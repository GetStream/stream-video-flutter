// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participant_session_details.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipantSessionDetails {
  /// Create a copy of ParticipantSessionDetails
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ParticipantSessionDetailsCopyWith<ParticipantSessionDetails> get copyWith =>
      _$ParticipantSessionDetailsCopyWithImpl<ParticipantSessionDetails>(
        this as ParticipantSessionDetails,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ParticipantSessionDetails;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ParticipantSessionDetails &&
            (identical(other.durationInSeconds, _this.durationInSeconds) ||
                other.durationInSeconds == _this.durationInSeconds) &&
            (identical(other.joinedAt, _this.joinedAt) ||
                other.joinedAt == _this.joinedAt) &&
            (identical(other.leftAt, _this.leftAt) ||
                other.leftAt == _this.leftAt) &&
            (identical(other.publisherType, _this.publisherType) ||
                other.publisherType == _this.publisherType) &&
            const DeepCollectionEquality().equals(other.roles, _this.roles) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as ParticipantSessionDetails;
    return Object.hash(
      runtimeType,
      _this.durationInSeconds,
      _this.joinedAt,
      _this.leftAt,
      _this.publisherType,
      const DeepCollectionEquality().hash(_this.roles),
      _this.userId,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as ParticipantSessionDetails;
    return 'ParticipantSessionDetails(durationInSeconds: ${_this.durationInSeconds}, joinedAt: ${_this.joinedAt}, leftAt: ${_this.leftAt}, publisherType: ${_this.publisherType}, roles: ${_this.roles}, userId: ${_this.userId}, userSessionId: ${_this.userSessionId})';
  }
}

/// @nodoc
abstract mixin class $ParticipantSessionDetailsCopyWith<$Res> {
  factory $ParticipantSessionDetailsCopyWith(
    ParticipantSessionDetails value,
    $Res Function(ParticipantSessionDetails) _then,
  ) = _$ParticipantSessionDetailsCopyWithImpl;
  @useResult
  $Res call({
    int? durationInSeconds,
    DateTime? joinedAt,
    DateTime? leftAt,
    String publisherType,
    List<String> roles,
    String userId,
    String userSessionId,
  });
}

/// @nodoc
class _$ParticipantSessionDetailsCopyWithImpl<$Res>
    implements $ParticipantSessionDetailsCopyWith<$Res> {
  _$ParticipantSessionDetailsCopyWithImpl(this._self, this._then);

  final ParticipantSessionDetails _self;
  final $Res Function(ParticipantSessionDetails) _then;

  /// Create a copy of ParticipantSessionDetails
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? durationInSeconds = freezed,
    Object? joinedAt = freezed,
    Object? leftAt = freezed,
    Object? publisherType = null,
    Object? roles = null,
    Object? userId = null,
    Object? userSessionId = null,
  }) {
    return _then(
      ParticipantSessionDetails(
        durationInSeconds: freezed == durationInSeconds
            ? _self.durationInSeconds
            : durationInSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        joinedAt: freezed == joinedAt
            ? _self.joinedAt
            : joinedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        leftAt: freezed == leftAt
            ? _self.leftAt
            : leftAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        publisherType: null == publisherType
            ? _self.publisherType
            : publisherType // ignore: cast_nullable_to_non_nullable
                  as String,
        roles: null == roles
            ? _self.roles
            : roles // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
        userSessionId: null == userSessionId
            ? _self.userSessionId
            : userSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
