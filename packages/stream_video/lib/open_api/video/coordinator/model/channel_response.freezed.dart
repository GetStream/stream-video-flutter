// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelResponse {
  /// Create a copy of ChannelResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChannelResponseCopyWith<ChannelResponse> get copyWith =>
      _$ChannelResponseCopyWithImpl<ChannelResponse>(
        this as ChannelResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChannelResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChannelResponse &&
            (identical(other.activeMemberCount, _this.activeMemberCount) ||
                other.activeMemberCount == _this.activeMemberCount) &&
            (identical(
                  other.autoTranslationEnabled,
                  _this.autoTranslationEnabled,
                ) ||
                other.autoTranslationEnabled == _this.autoTranslationEnabled) &&
            (identical(
                  other.autoTranslationLanguage,
                  _this.autoTranslationLanguage,
                ) ||
                other.autoTranslationLanguage ==
                    _this.autoTranslationLanguage) &&
            (identical(other.blocked, _this.blocked) ||
                other.blocked == _this.blocked) &&
            (identical(other.cid, _this.cid) || other.cid == _this.cid) &&
            (identical(other.config, _this.config) ||
                other.config == _this.config) &&
            (identical(other.cooldown, _this.cooldown) ||
                other.cooldown == _this.cooldown) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.createdBy, _this.createdBy) ||
                other.createdBy == _this.createdBy) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            (identical(other.disabled, _this.disabled) ||
                other.disabled == _this.disabled) &&
            const DeepCollectionEquality().equals(
              other.filterTags,
              _this.filterTags,
            ) &&
            (identical(other.fork, _this.fork) || other.fork == _this.fork) &&
            (identical(other.frozen, _this.frozen) ||
                other.frozen == _this.frozen) &&
            (identical(other.hidden, _this.hidden) ||
                other.hidden == _this.hidden) &&
            (identical(other.hideMessagesBefore, _this.hideMessagesBefore) ||
                other.hideMessagesBefore == _this.hideMessagesBefore) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.lastMessageAt, _this.lastMessageAt) ||
                other.lastMessageAt == _this.lastMessageAt) &&
            (identical(other.memberCount, _this.memberCount) ||
                other.memberCount == _this.memberCount) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.messageCount, _this.messageCount) ||
                other.messageCount == _this.messageCount) &&
            (identical(other.muteExpiresAt, _this.muteExpiresAt) ||
                other.muteExpiresAt == _this.muteExpiresAt) &&
            (identical(other.muted, _this.muted) ||
                other.muted == _this.muted) &&
            const DeepCollectionEquality().equals(
              other.ownCapabilities,
              _this.ownCapabilities,
            ) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.truncatedAt, _this.truncatedAt) ||
                other.truncatedAt == _this.truncatedAt) &&
            (identical(other.truncatedBy, _this.truncatedBy) ||
                other.truncatedBy == _this.truncatedBy) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @override
  int get hashCode {
    final _this = this as ChannelResponse;
    return Object.hashAll([
      runtimeType,
      _this.activeMemberCount,
      _this.autoTranslationEnabled,
      _this.autoTranslationLanguage,
      _this.blocked,
      _this.cid,
      _this.config,
      _this.cooldown,
      _this.createdAt,
      _this.createdBy,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deletedAt,
      _this.disabled,
      const DeepCollectionEquality().hash(_this.filterTags),
      _this.fork,
      _this.frozen,
      _this.hidden,
      _this.hideMessagesBefore,
      _this.id,
      _this.lastMessageAt,
      _this.memberCount,
      const DeepCollectionEquality().hash(_this.members),
      _this.messageCount,
      _this.muteExpiresAt,
      _this.muted,
      const DeepCollectionEquality().hash(_this.ownCapabilities),
      _this.team,
      _this.truncatedAt,
      _this.truncatedBy,
      _this.type,
      _this.updatedAt,
    ]);
  }

  @override
  String toString() {
    final _this = this as ChannelResponse;
    return 'ChannelResponse(activeMemberCount: ${_this.activeMemberCount}, autoTranslationEnabled: ${_this.autoTranslationEnabled}, autoTranslationLanguage: ${_this.autoTranslationLanguage}, blocked: ${_this.blocked}, cid: ${_this.cid}, config: ${_this.config}, cooldown: ${_this.cooldown}, createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, custom: ${_this.custom}, deletedAt: ${_this.deletedAt}, disabled: ${_this.disabled}, filterTags: ${_this.filterTags}, fork: ${_this.fork}, frozen: ${_this.frozen}, hidden: ${_this.hidden}, hideMessagesBefore: ${_this.hideMessagesBefore}, id: ${_this.id}, lastMessageAt: ${_this.lastMessageAt}, memberCount: ${_this.memberCount}, members: ${_this.members}, messageCount: ${_this.messageCount}, muteExpiresAt: ${_this.muteExpiresAt}, muted: ${_this.muted}, ownCapabilities: ${_this.ownCapabilities}, team: ${_this.team}, truncatedAt: ${_this.truncatedAt}, truncatedBy: ${_this.truncatedBy}, type: ${_this.type}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $ChannelResponseCopyWith<$Res> {
  factory $ChannelResponseCopyWith(
    ChannelResponse value,
    $Res Function(ChannelResponse) _then,
  ) = _$ChannelResponseCopyWithImpl;
  @useResult
  $Res call({
    int? activeMemberCount,
    bool? autoTranslationEnabled,
    String? autoTranslationLanguage,
    bool? blocked,
    String cid,
    ChannelConfigWithInfo? config,
    int? cooldown,
    DateTime createdAt,
    UserResponse? createdBy,
    Map<String, Object?> custom,
    DateTime? deletedAt,
    bool disabled,
    List<String>? filterTags,
    ChannelForkSummary? fork,
    bool frozen,
    bool? hidden,
    DateTime? hideMessagesBefore,
    String id,
    DateTime? lastMessageAt,
    int? memberCount,
    List<ChannelMemberResponse>? members,
    int? messageCount,
    DateTime? muteExpiresAt,
    bool? muted,
    List<ChannelOwnCapability>? ownCapabilities,
    String? team,
    DateTime? truncatedAt,
    UserResponse? truncatedBy,
    String type,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$ChannelResponseCopyWithImpl<$Res>
    implements $ChannelResponseCopyWith<$Res> {
  _$ChannelResponseCopyWithImpl(this._self, this._then);

  final ChannelResponse _self;
  final $Res Function(ChannelResponse) _then;

  /// Create a copy of ChannelResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? activeMemberCount = freezed,
    Object? autoTranslationEnabled = freezed,
    Object? autoTranslationLanguage = freezed,
    Object? blocked = freezed,
    Object? cid = null,
    Object? config = freezed,
    Object? cooldown = freezed,
    Object? createdAt = null,
    Object? createdBy = freezed,
    Object? custom = null,
    Object? deletedAt = freezed,
    Object? disabled = null,
    Object? filterTags = freezed,
    Object? fork = freezed,
    Object? frozen = null,
    Object? hidden = freezed,
    Object? hideMessagesBefore = freezed,
    Object? id = null,
    Object? lastMessageAt = freezed,
    Object? memberCount = freezed,
    Object? members = freezed,
    Object? messageCount = freezed,
    Object? muteExpiresAt = freezed,
    Object? muted = freezed,
    Object? ownCapabilities = freezed,
    Object? team = freezed,
    Object? truncatedAt = freezed,
    Object? truncatedBy = freezed,
    Object? type = null,
    Object? updatedAt = null,
  }) {
    return _then(
      ChannelResponse(
        activeMemberCount: freezed == activeMemberCount
            ? _self.activeMemberCount
            : activeMemberCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        autoTranslationEnabled: freezed == autoTranslationEnabled
            ? _self.autoTranslationEnabled
            : autoTranslationEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        autoTranslationLanguage: freezed == autoTranslationLanguage
            ? _self.autoTranslationLanguage
            : autoTranslationLanguage // ignore: cast_nullable_to_non_nullable
                  as String?,
        blocked: freezed == blocked
            ? _self.blocked
            : blocked // ignore: cast_nullable_to_non_nullable
                  as bool?,
        cid: null == cid
            ? _self.cid
            : cid // ignore: cast_nullable_to_non_nullable
                  as String,
        config: freezed == config
            ? _self.config
            : config // ignore: cast_nullable_to_non_nullable
                  as ChannelConfigWithInfo?,
        cooldown: freezed == cooldown
            ? _self.cooldown
            : cooldown // ignore: cast_nullable_to_non_nullable
                  as int?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdBy: freezed == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        deletedAt: freezed == deletedAt
            ? _self.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        disabled: null == disabled
            ? _self.disabled
            : disabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        filterTags: freezed == filterTags
            ? _self.filterTags
            : filterTags // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        fork: freezed == fork
            ? _self.fork
            : fork // ignore: cast_nullable_to_non_nullable
                  as ChannelForkSummary?,
        frozen: null == frozen
            ? _self.frozen
            : frozen // ignore: cast_nullable_to_non_nullable
                  as bool,
        hidden: freezed == hidden
            ? _self.hidden
            : hidden // ignore: cast_nullable_to_non_nullable
                  as bool?,
        hideMessagesBefore: freezed == hideMessagesBefore
            ? _self.hideMessagesBefore
            : hideMessagesBefore // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        lastMessageAt: freezed == lastMessageAt
            ? _self.lastMessageAt
            : lastMessageAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        memberCount: freezed == memberCount
            ? _self.memberCount
            : memberCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        members: freezed == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<ChannelMemberResponse>?,
        messageCount: freezed == messageCount
            ? _self.messageCount
            : messageCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        muteExpiresAt: freezed == muteExpiresAt
            ? _self.muteExpiresAt
            : muteExpiresAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        muted: freezed == muted
            ? _self.muted
            : muted // ignore: cast_nullable_to_non_nullable
                  as bool?,
        ownCapabilities: freezed == ownCapabilities
            ? _self.ownCapabilities
            : ownCapabilities // ignore: cast_nullable_to_non_nullable
                  as List<ChannelOwnCapability>?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        truncatedAt: freezed == truncatedAt
            ? _self.truncatedAt
            : truncatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        truncatedBy: freezed == truncatedBy
            ? _self.truncatedBy
            : truncatedBy // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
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
