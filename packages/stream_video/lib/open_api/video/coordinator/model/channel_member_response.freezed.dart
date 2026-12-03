// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_member_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelMemberResponse {
  /// Create a copy of ChannelMemberResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChannelMemberResponseCopyWith<ChannelMemberResponse> get copyWith =>
      _$ChannelMemberResponseCopyWithImpl<ChannelMemberResponse>(
        this as ChannelMemberResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChannelMemberResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChannelMemberResponse &&
            (identical(other.archivedAt, _this.archivedAt) ||
                other.archivedAt == _this.archivedAt) &&
            (identical(other.banExpires, _this.banExpires) ||
                other.banExpires == _this.banExpires) &&
            (identical(
                  other.banFromFutureChannels,
                  _this.banFromFutureChannels,
                ) ||
                other.banFromFutureChannels == _this.banFromFutureChannels) &&
            (identical(other.banned, _this.banned) ||
                other.banned == _this.banned) &&
            (identical(other.channelRole, _this.channelRole) ||
                other.channelRole == _this.channelRole) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            const DeepCollectionEquality().equals(
              other.deletedMessages,
              _this.deletedMessages,
            ) &&
            (identical(
                  other.futureChannelBanExpires,
                  _this.futureChannelBanExpires,
                ) ||
                other.futureChannelBanExpires ==
                    _this.futureChannelBanExpires) &&
            (identical(other.inviteAcceptedAt, _this.inviteAcceptedAt) ||
                other.inviteAcceptedAt == _this.inviteAcceptedAt) &&
            (identical(other.inviteRejectedAt, _this.inviteRejectedAt) ||
                other.inviteRejectedAt == _this.inviteRejectedAt) &&
            (identical(other.invited, _this.invited) ||
                other.invited == _this.invited) &&
            (identical(other.isModerator, _this.isModerator) ||
                other.isModerator == _this.isModerator) &&
            (identical(other.notificationsMuted, _this.notificationsMuted) ||
                other.notificationsMuted == _this.notificationsMuted) &&
            (identical(other.pinnedAt, _this.pinnedAt) ||
                other.pinnedAt == _this.pinnedAt) &&
            (identical(other.role, _this.role) || other.role == _this.role) &&
            (identical(other.shadowBanned, _this.shadowBanned) ||
                other.shadowBanned == _this.shadowBanned) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as ChannelMemberResponse;
    return Object.hashAll([
      runtimeType,
      _this.archivedAt,
      _this.banExpires,
      _this.banFromFutureChannels,
      _this.banned,
      _this.channelRole,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deletedAt,
      const DeepCollectionEquality().hash(_this.deletedMessages),
      _this.futureChannelBanExpires,
      _this.inviteAcceptedAt,
      _this.inviteRejectedAt,
      _this.invited,
      _this.isModerator,
      _this.notificationsMuted,
      _this.pinnedAt,
      _this.role,
      _this.shadowBanned,
      _this.status,
      _this.updatedAt,
      _this.user,
      _this.userId,
    ]);
  }

  @override
  String toString() {
    final _this = this as ChannelMemberResponse;
    return 'ChannelMemberResponse(archivedAt: ${_this.archivedAt}, banExpires: ${_this.banExpires}, banFromFutureChannels: ${_this.banFromFutureChannels}, banned: ${_this.banned}, channelRole: ${_this.channelRole}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, deletedAt: ${_this.deletedAt}, deletedMessages: ${_this.deletedMessages}, futureChannelBanExpires: ${_this.futureChannelBanExpires}, inviteAcceptedAt: ${_this.inviteAcceptedAt}, inviteRejectedAt: ${_this.inviteRejectedAt}, invited: ${_this.invited}, isModerator: ${_this.isModerator}, notificationsMuted: ${_this.notificationsMuted}, pinnedAt: ${_this.pinnedAt}, role: ${_this.role}, shadowBanned: ${_this.shadowBanned}, status: ${_this.status}, updatedAt: ${_this.updatedAt}, user: ${_this.user}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $ChannelMemberResponseCopyWith<$Res> {
  factory $ChannelMemberResponseCopyWith(
    ChannelMemberResponse value,
    $Res Function(ChannelMemberResponse) _then,
  ) = _$ChannelMemberResponseCopyWithImpl;
  @useResult
  $Res call({
    DateTime? archivedAt,
    DateTime? banExpires,
    bool? banFromFutureChannels,
    bool banned,
    String channelRole,
    DateTime createdAt,
    Map<String, Object?> custom,
    DateTime? deletedAt,
    List<String>? deletedMessages,
    DateTime? futureChannelBanExpires,
    DateTime? inviteAcceptedAt,
    DateTime? inviteRejectedAt,
    bool? invited,
    bool? isModerator,
    bool notificationsMuted,
    DateTime? pinnedAt,
    String? role,
    bool shadowBanned,
    String? status,
    DateTime updatedAt,
    UserResponse? user,
    String userId,
  });
}

/// @nodoc
class _$ChannelMemberResponseCopyWithImpl<$Res>
    implements $ChannelMemberResponseCopyWith<$Res> {
  _$ChannelMemberResponseCopyWithImpl(this._self, this._then);

  final ChannelMemberResponse _self;
  final $Res Function(ChannelMemberResponse) _then;

  /// Create a copy of ChannelMemberResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? archivedAt = freezed,
    Object? banExpires = freezed,
    Object? banFromFutureChannels = freezed,
    Object? banned = null,
    Object? channelRole = null,
    Object? createdAt = null,
    Object? custom = null,
    Object? deletedAt = freezed,
    Object? deletedMessages = freezed,
    Object? futureChannelBanExpires = freezed,
    Object? inviteAcceptedAt = freezed,
    Object? inviteRejectedAt = freezed,
    Object? invited = freezed,
    Object? isModerator = freezed,
    Object? notificationsMuted = null,
    Object? pinnedAt = freezed,
    Object? role = freezed,
    Object? shadowBanned = null,
    Object? status = freezed,
    Object? updatedAt = null,
    Object? user = freezed,
    Object? userId = null,
  }) {
    return _then(
      ChannelMemberResponse(
        archivedAt: freezed == archivedAt
            ? _self.archivedAt
            : archivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        banExpires: freezed == banExpires
            ? _self.banExpires
            : banExpires // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        banFromFutureChannels: freezed == banFromFutureChannels
            ? _self.banFromFutureChannels
            : banFromFutureChannels // ignore: cast_nullable_to_non_nullable
                  as bool?,
        banned: null == banned
            ? _self.banned
            : banned // ignore: cast_nullable_to_non_nullable
                  as bool,
        channelRole: null == channelRole
            ? _self.channelRole
            : channelRole // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        deletedAt: freezed == deletedAt
            ? _self.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        deletedMessages: freezed == deletedMessages
            ? _self.deletedMessages
            : deletedMessages // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        futureChannelBanExpires: freezed == futureChannelBanExpires
            ? _self.futureChannelBanExpires
            : futureChannelBanExpires // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        inviteAcceptedAt: freezed == inviteAcceptedAt
            ? _self.inviteAcceptedAt
            : inviteAcceptedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        inviteRejectedAt: freezed == inviteRejectedAt
            ? _self.inviteRejectedAt
            : inviteRejectedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        invited: freezed == invited
            ? _self.invited
            : invited // ignore: cast_nullable_to_non_nullable
                  as bool?,
        isModerator: freezed == isModerator
            ? _self.isModerator
            : isModerator // ignore: cast_nullable_to_non_nullable
                  as bool?,
        notificationsMuted: null == notificationsMuted
            ? _self.notificationsMuted
            : notificationsMuted // ignore: cast_nullable_to_non_nullable
                  as bool,
        pinnedAt: freezed == pinnedAt
            ? _self.pinnedAt
            : pinnedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        role: freezed == role
            ? _self.role
            : role // ignore: cast_nullable_to_non_nullable
                  as String?,
        shadowBanned: null == shadowBanned
            ? _self.shadowBanned
            : shadowBanned // ignore: cast_nullable_to_non_nullable
                  as bool,
        status: freezed == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String?,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        user: freezed == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
