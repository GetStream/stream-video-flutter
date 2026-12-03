// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_call_ring_state_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetCallRingStateResponse {
  /// Create a copy of GetCallRingStateResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetCallRingStateResponseCopyWith<GetCallRingStateResponse> get copyWith =>
      _$GetCallRingStateResponseCopyWithImpl<GetCallRingStateResponse>(
        this as GetCallRingStateResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as GetCallRingStateResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetCallRingStateResponse &&
            const DeepCollectionEquality().equals(
              other.acceptedBy,
              _this.acceptedBy,
            ) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.callEndedAt, _this.callEndedAt) ||
                other.callEndedAt == _this.callEndedAt) &&
            (identical(other.createdByUserId, _this.createdByUserId) ||
                other.createdByUserId == _this.createdByUserId) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            const DeepCollectionEquality().equals(
              other.missedBy,
              _this.missedBy,
            ) &&
            const DeepCollectionEquality().equals(
              other.rejectedBy,
              _this.rejectedBy,
            ) &&
            (identical(other.sessionEndedAt, _this.sessionEndedAt) ||
                other.sessionEndedAt == _this.sessionEndedAt) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.sessionStartedAt, _this.sessionStartedAt) ||
                other.sessionStartedAt == _this.sessionStartedAt));
  }

  @override
  int get hashCode {
    final _this = this as GetCallRingStateResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.acceptedBy),
      _this.callCid,
      _this.callEndedAt,
      _this.createdByUserId,
      _this.duration,
      const DeepCollectionEquality().hash(_this.missedBy),
      const DeepCollectionEquality().hash(_this.rejectedBy),
      _this.sessionEndedAt,
      _this.sessionId,
      _this.sessionStartedAt,
    );
  }

  @override
  String toString() {
    final _this = this as GetCallRingStateResponse;
    return 'GetCallRingStateResponse(acceptedBy: ${_this.acceptedBy}, callCid: ${_this.callCid}, callEndedAt: ${_this.callEndedAt}, createdByUserId: ${_this.createdByUserId}, duration: ${_this.duration}, missedBy: ${_this.missedBy}, rejectedBy: ${_this.rejectedBy}, sessionEndedAt: ${_this.sessionEndedAt}, sessionId: ${_this.sessionId}, sessionStartedAt: ${_this.sessionStartedAt})';
  }
}

/// @nodoc
abstract mixin class $GetCallRingStateResponseCopyWith<$Res> {
  factory $GetCallRingStateResponseCopyWith(
    GetCallRingStateResponse value,
    $Res Function(GetCallRingStateResponse) _then,
  ) = _$GetCallRingStateResponseCopyWithImpl;
  @useResult
  $Res call({
    Map<String, DateTime> acceptedBy,
    String callCid,
    DateTime? callEndedAt,
    String createdByUserId,
    String duration,
    Map<String, DateTime> missedBy,
    Map<String, DateTime> rejectedBy,
    DateTime? sessionEndedAt,
    String sessionId,
    DateTime? sessionStartedAt,
  });
}

/// @nodoc
class _$GetCallRingStateResponseCopyWithImpl<$Res>
    implements $GetCallRingStateResponseCopyWith<$Res> {
  _$GetCallRingStateResponseCopyWithImpl(this._self, this._then);

  final GetCallRingStateResponse _self;
  final $Res Function(GetCallRingStateResponse) _then;

  /// Create a copy of GetCallRingStateResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? acceptedBy = null,
    Object? callCid = null,
    Object? callEndedAt = freezed,
    Object? createdByUserId = null,
    Object? duration = null,
    Object? missedBy = null,
    Object? rejectedBy = null,
    Object? sessionEndedAt = freezed,
    Object? sessionId = null,
    Object? sessionStartedAt = freezed,
  }) {
    return _then(
      GetCallRingStateResponse(
        acceptedBy: null == acceptedBy
            ? _self.acceptedBy
            : acceptedBy // ignore: cast_nullable_to_non_nullable
                  as Map<String, DateTime>,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        callEndedAt: freezed == callEndedAt
            ? _self.callEndedAt
            : callEndedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        createdByUserId: null == createdByUserId
            ? _self.createdByUserId
            : createdByUserId // ignore: cast_nullable_to_non_nullable
                  as String,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        missedBy: null == missedBy
            ? _self.missedBy
            : missedBy // ignore: cast_nullable_to_non_nullable
                  as Map<String, DateTime>,
        rejectedBy: null == rejectedBy
            ? _self.rejectedBy
            : rejectedBy // ignore: cast_nullable_to_non_nullable
                  as Map<String, DateTime>,
        sessionEndedAt: freezed == sessionEndedAt
            ? _self.sessionEndedAt
            : sessionEndedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        sessionStartedAt: freezed == sessionStartedAt
            ? _self.sessionStartedAt
            : sessionStartedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}
