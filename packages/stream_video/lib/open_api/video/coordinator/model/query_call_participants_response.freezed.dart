// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_participants_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallParticipantsResponse {
  /// Create a copy of QueryCallParticipantsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryCallParticipantsResponseCopyWith<QueryCallParticipantsResponse>
  get copyWith =>
      _$QueryCallParticipantsResponseCopyWithImpl<
        QueryCallParticipantsResponse
      >(this as QueryCallParticipantsResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallParticipantsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallParticipantsResponse &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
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
            const DeepCollectionEquality().equals(
              other.participants,
              _this.participants,
            ) &&
            (identical(other.totalParticipants, _this.totalParticipants) ||
                other.totalParticipants == _this.totalParticipants));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallParticipantsResponse;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.duration,
      const DeepCollectionEquality().hash(_this.members),
      _this.membership,
      const DeepCollectionEquality().hash(_this.ownCapabilities),
      const DeepCollectionEquality().hash(_this.participants),
      _this.totalParticipants,
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallParticipantsResponse;
    return 'QueryCallParticipantsResponse(call: ${_this.call}, duration: ${_this.duration}, members: ${_this.members}, membership: ${_this.membership}, ownCapabilities: ${_this.ownCapabilities}, participants: ${_this.participants}, totalParticipants: ${_this.totalParticipants})';
  }
}

/// @nodoc
abstract mixin class $QueryCallParticipantsResponseCopyWith<$Res> {
  factory $QueryCallParticipantsResponseCopyWith(
    QueryCallParticipantsResponse value,
    $Res Function(QueryCallParticipantsResponse) _then,
  ) = _$QueryCallParticipantsResponseCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String duration,
    List<MemberResponse> members,
    MemberResponse? membership,
    List<OwnCapability> ownCapabilities,
    List<CallParticipantResponse> participants,
    int totalParticipants,
  });
}

/// @nodoc
class _$QueryCallParticipantsResponseCopyWithImpl<$Res>
    implements $QueryCallParticipantsResponseCopyWith<$Res> {
  _$QueryCallParticipantsResponseCopyWithImpl(this._self, this._then);

  final QueryCallParticipantsResponse _self;
  final $Res Function(QueryCallParticipantsResponse) _then;

  /// Create a copy of QueryCallParticipantsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? duration = null,
    Object? members = null,
    Object? membership = freezed,
    Object? ownCapabilities = null,
    Object? participants = null,
    Object? totalParticipants = null,
  }) {
    return _then(
      QueryCallParticipantsResponse(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>,
        membership: freezed == membership
            ? _self.membership
            : membership // ignore: cast_nullable_to_non_nullable
                  as MemberResponse?,
        ownCapabilities: null == ownCapabilities
            ? _self.ownCapabilities
            : ownCapabilities // ignore: cast_nullable_to_non_nullable
                  as List<OwnCapability>,
        participants: null == participants
            ? _self.participants
            : participants // ignore: cast_nullable_to_non_nullable
                  as List<CallParticipantResponse>,
        totalParticipants: null == totalParticipants
            ? _self.totalParticipants
            : totalParticipants // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
