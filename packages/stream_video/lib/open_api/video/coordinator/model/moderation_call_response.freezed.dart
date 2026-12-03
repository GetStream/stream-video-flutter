// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moderation_call_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ModerationCallResponse {
  /// Create a copy of ModerationCallResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ModerationCallResponseCopyWith<ModerationCallResponse> get copyWith =>
      _$ModerationCallResponseCopyWithImpl<ModerationCallResponse>(
        this as ModerationCallResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ModerationCallResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ModerationCallResponse &&
            (identical(other.backstage, _this.backstage) ||
                other.backstage == _this.backstage) &&
            const DeepCollectionEquality().equals(
              other.blockedUserIds,
              _this.blockedUserIds,
            ) &&
            (identical(other.captioning, _this.captioning) ||
                other.captioning == _this.captioning) &&
            (identical(other.channelCid, _this.channelCid) ||
                other.channelCid == _this.channelCid) &&
            (identical(other.cid, _this.cid) || other.cid == _this.cid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.createdBy, _this.createdBy) ||
                other.createdBy == _this.createdBy) &&
            (identical(other.currentSessionId, _this.currentSessionId) ||
                other.currentSessionId == _this.currentSessionId) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.endedAt, _this.endedAt) ||
                other.endedAt == _this.endedAt) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(
                  other.joinAheadTimeSeconds,
                  _this.joinAheadTimeSeconds,
                ) ||
                other.joinAheadTimeSeconds == _this.joinAheadTimeSeconds) &&
            (identical(other.recording, _this.recording) ||
                other.recording == _this.recording) &&
            (identical(other.routingNumber, _this.routingNumber) ||
                other.routingNumber == _this.routingNumber) &&
            (identical(other.startsAt, _this.startsAt) ||
                other.startsAt == _this.startsAt) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.transcribing, _this.transcribing) ||
                other.transcribing == _this.transcribing) &&
            (identical(other.translating, _this.translating) ||
                other.translating == _this.translating) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @override
  int get hashCode {
    final _this = this as ModerationCallResponse;
    return Object.hashAll([
      runtimeType,
      _this.backstage,
      const DeepCollectionEquality().hash(_this.blockedUserIds),
      _this.captioning,
      _this.channelCid,
      _this.cid,
      _this.createdAt,
      _this.createdBy,
      _this.currentSessionId,
      const DeepCollectionEquality().hash(_this.custom),
      _this.endedAt,
      _this.id,
      _this.joinAheadTimeSeconds,
      _this.recording,
      _this.routingNumber,
      _this.startsAt,
      _this.team,
      _this.transcribing,
      _this.translating,
      _this.type,
      _this.updatedAt,
    ]);
  }

  @override
  String toString() {
    final _this = this as ModerationCallResponse;
    return 'ModerationCallResponse(backstage: ${_this.backstage}, blockedUserIds: ${_this.blockedUserIds}, captioning: ${_this.captioning}, channelCid: ${_this.channelCid}, cid: ${_this.cid}, createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, currentSessionId: ${_this.currentSessionId}, custom: ${_this.custom}, endedAt: ${_this.endedAt}, id: ${_this.id}, joinAheadTimeSeconds: ${_this.joinAheadTimeSeconds}, recording: ${_this.recording}, routingNumber: ${_this.routingNumber}, startsAt: ${_this.startsAt}, team: ${_this.team}, transcribing: ${_this.transcribing}, translating: ${_this.translating}, type: ${_this.type}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $ModerationCallResponseCopyWith<$Res> {
  factory $ModerationCallResponseCopyWith(
    ModerationCallResponse value,
    $Res Function(ModerationCallResponse) _then,
  ) = _$ModerationCallResponseCopyWithImpl;
  @useResult
  $Res call({
    bool backstage,
    List<String> blockedUserIds,
    bool captioning,
    String? channelCid,
    String cid,
    DateTime createdAt,
    UserResponse? createdBy,
    String currentSessionId,
    Map<String, Object?> custom,
    DateTime? endedAt,
    String id,
    int? joinAheadTimeSeconds,
    bool recording,
    String? routingNumber,
    DateTime? startsAt,
    String? team,
    bool transcribing,
    bool translating,
    String type,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$ModerationCallResponseCopyWithImpl<$Res>
    implements $ModerationCallResponseCopyWith<$Res> {
  _$ModerationCallResponseCopyWithImpl(this._self, this._then);

  final ModerationCallResponse _self;
  final $Res Function(ModerationCallResponse) _then;

  /// Create a copy of ModerationCallResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? backstage = null,
    Object? blockedUserIds = null,
    Object? captioning = null,
    Object? channelCid = freezed,
    Object? cid = null,
    Object? createdAt = null,
    Object? createdBy = freezed,
    Object? currentSessionId = null,
    Object? custom = null,
    Object? endedAt = freezed,
    Object? id = null,
    Object? joinAheadTimeSeconds = freezed,
    Object? recording = null,
    Object? routingNumber = freezed,
    Object? startsAt = freezed,
    Object? team = freezed,
    Object? transcribing = null,
    Object? translating = null,
    Object? type = null,
    Object? updatedAt = null,
  }) {
    return _then(
      ModerationCallResponse(
        backstage: null == backstage
            ? _self.backstage
            : backstage // ignore: cast_nullable_to_non_nullable
                  as bool,
        blockedUserIds: null == blockedUserIds
            ? _self.blockedUserIds
            : blockedUserIds // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        captioning: null == captioning
            ? _self.captioning
            : captioning // ignore: cast_nullable_to_non_nullable
                  as bool,
        channelCid: freezed == channelCid
            ? _self.channelCid
            : channelCid // ignore: cast_nullable_to_non_nullable
                  as String?,
        cid: null == cid
            ? _self.cid
            : cid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdBy: freezed == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        currentSessionId: null == currentSessionId
            ? _self.currentSessionId
            : currentSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        endedAt: freezed == endedAt
            ? _self.endedAt
            : endedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        joinAheadTimeSeconds: freezed == joinAheadTimeSeconds
            ? _self.joinAheadTimeSeconds
            : joinAheadTimeSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        recording: null == recording
            ? _self.recording
            : recording // ignore: cast_nullable_to_non_nullable
                  as bool,
        routingNumber: freezed == routingNumber
            ? _self.routingNumber
            : routingNumber // ignore: cast_nullable_to_non_nullable
                  as String?,
        startsAt: freezed == startsAt
            ? _self.startsAt
            : startsAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        transcribing: null == transcribing
            ? _self.transcribing
            : transcribing // ignore: cast_nullable_to_non_nullable
                  as bool,
        translating: null == translating
            ? _self.translating
            : translating // ignore: cast_nullable_to_non_nullable
                  as bool,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}
