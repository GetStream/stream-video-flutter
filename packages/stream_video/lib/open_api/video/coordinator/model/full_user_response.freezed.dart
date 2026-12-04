// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'full_user_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FullUserResponse {
  /// Create a copy of FullUserResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FullUserResponseCopyWith<FullUserResponse> get copyWith =>
      _$FullUserResponseCopyWithImpl<FullUserResponse>(
        this as FullUserResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FullUserResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FullUserResponse &&
            (identical(other.avgResponseTime, _this.avgResponseTime) ||
                other.avgResponseTime == _this.avgResponseTime) &&
            (identical(other.banExpires, _this.banExpires) ||
                other.banExpires == _this.banExpires) &&
            (identical(other.banned, _this.banned) ||
                other.banned == _this.banned) &&
            const DeepCollectionEquality().equals(
              other.blockedUserIds,
              _this.blockedUserIds,
            ) &&
            const DeepCollectionEquality().equals(
              other.channelMutes,
              _this.channelMutes,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deactivatedAt, _this.deactivatedAt) ||
                other.deactivatedAt == _this.deactivatedAt) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            const DeepCollectionEquality().equals(
              other.devices,
              _this.devices,
            ) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.image, _this.image) ||
                other.image == _this.image) &&
            (identical(other.invisible, _this.invisible) ||
                other.invisible == _this.invisible) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.lastActive, _this.lastActive) ||
                other.lastActive == _this.lastActive) &&
            const DeepCollectionEquality().equals(
              other.latestHiddenChannels,
              _this.latestHiddenChannels,
            ) &&
            const DeepCollectionEquality().equals(other.mutes, _this.mutes) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.online, _this.online) ||
                other.online == _this.online) &&
            (identical(other.privacySettings, _this.privacySettings) ||
                other.privacySettings == _this.privacySettings) &&
            (identical(other.role, _this.role) || other.role == _this.role) &&
            (identical(other.shadowBanned, _this.shadowBanned) ||
                other.shadowBanned == _this.shadowBanned) &&
            const DeepCollectionEquality().equals(other.teams, _this.teams) &&
            const DeepCollectionEquality().equals(
              other.teamsRole,
              _this.teamsRole,
            ) &&
            (identical(other.totalUnreadCount, _this.totalUnreadCount) ||
                other.totalUnreadCount == _this.totalUnreadCount) &&
            (identical(other.unreadChannels, _this.unreadChannels) ||
                other.unreadChannels == _this.unreadChannels) &&
            (identical(other.unreadCount, _this.unreadCount) ||
                other.unreadCount == _this.unreadCount) &&
            (identical(other.unreadThreads, _this.unreadThreads) ||
                other.unreadThreads == _this.unreadThreads) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @override
  int get hashCode {
    final _this = this as FullUserResponse;
    return Object.hashAll([
      runtimeType,
      _this.avgResponseTime,
      _this.banExpires,
      _this.banned,
      const DeepCollectionEquality().hash(_this.blockedUserIds),
      const DeepCollectionEquality().hash(_this.channelMutes),
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deactivatedAt,
      _this.deletedAt,
      const DeepCollectionEquality().hash(_this.devices),
      _this.id,
      _this.image,
      _this.invisible,
      _this.language,
      _this.lastActive,
      const DeepCollectionEquality().hash(_this.latestHiddenChannels),
      const DeepCollectionEquality().hash(_this.mutes),
      _this.name,
      _this.online,
      _this.privacySettings,
      _this.role,
      _this.shadowBanned,
      const DeepCollectionEquality().hash(_this.teams),
      const DeepCollectionEquality().hash(_this.teamsRole),
      _this.totalUnreadCount,
      _this.unreadChannels,
      _this.unreadCount,
      _this.unreadThreads,
      _this.updatedAt,
    ]);
  }

  @override
  String toString() {
    final _this = this as FullUserResponse;
    return 'FullUserResponse(avgResponseTime: ${_this.avgResponseTime}, banExpires: ${_this.banExpires}, banned: ${_this.banned}, blockedUserIds: ${_this.blockedUserIds}, channelMutes: ${_this.channelMutes}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, deactivatedAt: ${_this.deactivatedAt}, deletedAt: ${_this.deletedAt}, devices: ${_this.devices}, id: ${_this.id}, image: ${_this.image}, invisible: ${_this.invisible}, language: ${_this.language}, lastActive: ${_this.lastActive}, latestHiddenChannels: ${_this.latestHiddenChannels}, mutes: ${_this.mutes}, name: ${_this.name}, online: ${_this.online}, privacySettings: ${_this.privacySettings}, role: ${_this.role}, shadowBanned: ${_this.shadowBanned}, teams: ${_this.teams}, teamsRole: ${_this.teamsRole}, totalUnreadCount: ${_this.totalUnreadCount}, unreadChannels: ${_this.unreadChannels}, unreadCount: ${_this.unreadCount}, unreadThreads: ${_this.unreadThreads}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $FullUserResponseCopyWith<$Res> {
  factory $FullUserResponseCopyWith(
    FullUserResponse value,
    $Res Function(FullUserResponse) _then,
  ) = _$FullUserResponseCopyWithImpl;
  @useResult
  $Res call({
    int? avgResponseTime,
    DateTime? banExpires,
    bool banned,
    List<String> blockedUserIds,
    List<ChannelMute> channelMutes,
    DateTime createdAt,
    Map<String, Object?> custom,
    DateTime? deactivatedAt,
    DateTime? deletedAt,
    List<DeviceResponse> devices,
    String id,
    String? image,
    bool invisible,
    String language,
    DateTime? lastActive,
    List<String>? latestHiddenChannels,
    List<UserMuteResponse> mutes,
    String? name,
    bool online,
    PrivacySettingsResponse? privacySettings,
    String role,
    bool shadowBanned,
    List<String> teams,
    Map<String, String>? teamsRole,
    int totalUnreadCount,
    int unreadChannels,
    int unreadCount,
    int unreadThreads,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$FullUserResponseCopyWithImpl<$Res>
    implements $FullUserResponseCopyWith<$Res> {
  _$FullUserResponseCopyWithImpl(this._self, this._then);

  final FullUserResponse _self;
  final $Res Function(FullUserResponse) _then;

  /// Create a copy of FullUserResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? avgResponseTime = freezed,
    Object? banExpires = freezed,
    Object? banned = null,
    Object? blockedUserIds = null,
    Object? channelMutes = null,
    Object? createdAt = null,
    Object? custom = null,
    Object? deactivatedAt = freezed,
    Object? deletedAt = freezed,
    Object? devices = null,
    Object? id = null,
    Object? image = freezed,
    Object? invisible = null,
    Object? language = null,
    Object? lastActive = freezed,
    Object? latestHiddenChannels = freezed,
    Object? mutes = null,
    Object? name = freezed,
    Object? online = null,
    Object? privacySettings = freezed,
    Object? role = null,
    Object? shadowBanned = null,
    Object? teams = null,
    Object? teamsRole = freezed,
    Object? totalUnreadCount = null,
    Object? unreadChannels = null,
    Object? unreadCount = null,
    Object? unreadThreads = null,
    Object? updatedAt = null,
  }) {
    return _then(
      FullUserResponse(
        avgResponseTime: freezed == avgResponseTime
            ? _self.avgResponseTime
            : avgResponseTime // ignore: cast_nullable_to_non_nullable
                  as int?,
        banExpires: freezed == banExpires
            ? _self.banExpires
            : banExpires // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        banned: null == banned
            ? _self.banned
            : banned // ignore: cast_nullable_to_non_nullable
                  as bool,
        blockedUserIds: null == blockedUserIds
            ? _self.blockedUserIds
            : blockedUserIds // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        channelMutes: null == channelMutes
            ? _self.channelMutes
            : channelMutes // ignore: cast_nullable_to_non_nullable
                  as List<ChannelMute>,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        deactivatedAt: freezed == deactivatedAt
            ? _self.deactivatedAt
            : deactivatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        deletedAt: freezed == deletedAt
            ? _self.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        devices: null == devices
            ? _self.devices
            : devices // ignore: cast_nullable_to_non_nullable
                  as List<DeviceResponse>,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        image: freezed == image
            ? _self.image
            : image // ignore: cast_nullable_to_non_nullable
                  as String?,
        invisible: null == invisible
            ? _self.invisible
            : invisible // ignore: cast_nullable_to_non_nullable
                  as bool,
        language: null == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String,
        lastActive: freezed == lastActive
            ? _self.lastActive
            : lastActive // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        latestHiddenChannels: freezed == latestHiddenChannels
            ? _self.latestHiddenChannels
            : latestHiddenChannels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        mutes: null == mutes
            ? _self.mutes
            : mutes // ignore: cast_nullable_to_non_nullable
                  as List<UserMuteResponse>,
        name: freezed == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String?,
        online: null == online
            ? _self.online
            : online // ignore: cast_nullable_to_non_nullable
                  as bool,
        privacySettings: freezed == privacySettings
            ? _self.privacySettings
            : privacySettings // ignore: cast_nullable_to_non_nullable
                  as PrivacySettingsResponse?,
        role: null == role
            ? _self.role
            : role // ignore: cast_nullable_to_non_nullable
                  as String,
        shadowBanned: null == shadowBanned
            ? _self.shadowBanned
            : shadowBanned // ignore: cast_nullable_to_non_nullable
                  as bool,
        teams: null == teams
            ? _self.teams
            : teams // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        teamsRole: freezed == teamsRole
            ? _self.teamsRole
            : teamsRole // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        totalUnreadCount: null == totalUnreadCount
            ? _self.totalUnreadCount
            : totalUnreadCount // ignore: cast_nullable_to_non_nullable
                  as int,
        unreadChannels: null == unreadChannels
            ? _self.unreadChannels
            : unreadChannels // ignore: cast_nullable_to_non_nullable
                  as int,
        unreadCount: null == unreadCount
            ? _self.unreadCount
            : unreadCount // ignore: cast_nullable_to_non_nullable
                  as int,
        unreadThreads: null == unreadThreads
            ? _self.unreadThreads
            : unreadThreads // ignore: cast_nullable_to_non_nullable
                  as int,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}
