// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallResponse {
  /// Create a copy of CallResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallResponseCopyWith<CallResponse> get copyWith =>
      _$CallResponseCopyWithImpl<CallResponse>(
        this as CallResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallResponse &&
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
            (identical(other.egress, _this.egress) ||
                other.egress == _this.egress) &&
            (identical(other.endedAt, _this.endedAt) ||
                other.endedAt == _this.endedAt) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.ingress, _this.ingress) ||
                other.ingress == _this.ingress) &&
            (identical(
                  other.joinAheadTimeSeconds,
                  _this.joinAheadTimeSeconds,
                ) ||
                other.joinAheadTimeSeconds == _this.joinAheadTimeSeconds) &&
            (identical(other.recording, _this.recording) ||
                other.recording == _this.recording) &&
            (identical(other.routingNumber, _this.routingNumber) ||
                other.routingNumber == _this.routingNumber) &&
            (identical(other.session, _this.session) ||
                other.session == _this.session) &&
            (identical(other.settings, _this.settings) ||
                other.settings == _this.settings) &&
            (identical(other.startsAt, _this.startsAt) ||
                other.startsAt == _this.startsAt) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.thumbnails, _this.thumbnails) ||
                other.thumbnails == _this.thumbnails) &&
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
    final _this = this as CallResponse;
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
      _this.egress,
      _this.endedAt,
      _this.id,
      _this.ingress,
      _this.joinAheadTimeSeconds,
      _this.recording,
      _this.routingNumber,
      _this.session,
      _this.settings,
      _this.startsAt,
      _this.team,
      _this.thumbnails,
      _this.transcribing,
      _this.translating,
      _this.type,
      _this.updatedAt,
    ]);
  }

  @override
  String toString() {
    final _this = this as CallResponse;
    return 'CallResponse(backstage: ${_this.backstage}, blockedUserIds: ${_this.blockedUserIds}, captioning: ${_this.captioning}, channelCid: ${_this.channelCid}, cid: ${_this.cid}, createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, currentSessionId: ${_this.currentSessionId}, custom: ${_this.custom}, egress: ${_this.egress}, endedAt: ${_this.endedAt}, id: ${_this.id}, ingress: ${_this.ingress}, joinAheadTimeSeconds: ${_this.joinAheadTimeSeconds}, recording: ${_this.recording}, routingNumber: ${_this.routingNumber}, session: ${_this.session}, settings: ${_this.settings}, startsAt: ${_this.startsAt}, team: ${_this.team}, thumbnails: ${_this.thumbnails}, transcribing: ${_this.transcribing}, translating: ${_this.translating}, type: ${_this.type}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $CallResponseCopyWith<$Res> {
  factory $CallResponseCopyWith(
    CallResponse value,
    $Res Function(CallResponse) _then,
  ) = _$CallResponseCopyWithImpl;
  @useResult
  $Res call({
    bool backstage,
    List<String> blockedUserIds,
    bool captioning,
    String? channelCid,
    String cid,
    DateTime createdAt,
    UserResponse createdBy,
    String currentSessionId,
    Map<String, Object?> custom,
    EgressResponse egress,
    DateTime? endedAt,
    String id,
    CallIngressResponse ingress,
    int? joinAheadTimeSeconds,
    bool recording,
    String? routingNumber,
    CallSessionResponse? session,
    CallSettingsResponse settings,
    DateTime? startsAt,
    String? team,
    ThumbnailResponse? thumbnails,
    bool transcribing,
    bool translating,
    String type,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$CallResponseCopyWithImpl<$Res> implements $CallResponseCopyWith<$Res> {
  _$CallResponseCopyWithImpl(this._self, this._then);

  final CallResponse _self;
  final $Res Function(CallResponse) _then;

  /// Create a copy of CallResponse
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
    Object? createdBy = null,
    Object? currentSessionId = null,
    Object? custom = null,
    Object? egress = null,
    Object? endedAt = freezed,
    Object? id = null,
    Object? ingress = null,
    Object? joinAheadTimeSeconds = freezed,
    Object? recording = null,
    Object? routingNumber = freezed,
    Object? session = freezed,
    Object? settings = null,
    Object? startsAt = freezed,
    Object? team = freezed,
    Object? thumbnails = freezed,
    Object? transcribing = null,
    Object? translating = null,
    Object? type = null,
    Object? updatedAt = null,
  }) {
    return _then(
      CallResponse(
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
        createdBy: null == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
        currentSessionId: null == currentSessionId
            ? _self.currentSessionId
            : currentSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        egress: null == egress
            ? _self.egress
            : egress // ignore: cast_nullable_to_non_nullable
                  as EgressResponse,
        endedAt: freezed == endedAt
            ? _self.endedAt
            : endedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        ingress: null == ingress
            ? _self.ingress
            : ingress // ignore: cast_nullable_to_non_nullable
                  as CallIngressResponse,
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
        session: freezed == session
            ? _self.session
            : session // ignore: cast_nullable_to_non_nullable
                  as CallSessionResponse?,
        settings: null == settings
            ? _self.settings
            : settings // ignore: cast_nullable_to_non_nullable
                  as CallSettingsResponse,
        startsAt: freezed == startsAt
            ? _self.startsAt
            : startsAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        thumbnails: freezed == thumbnails
            ? _self.thumbnails
            : thumbnails // ignore: cast_nullable_to_non_nullable
                  as ThumbnailResponse?,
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
