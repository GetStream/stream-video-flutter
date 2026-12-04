// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_config_with_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelConfigWithInfo {
  /// Create a copy of ChannelConfigWithInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChannelConfigWithInfoCopyWith<ChannelConfigWithInfo> get copyWith =>
      _$ChannelConfigWithInfoCopyWithImpl<ChannelConfigWithInfo>(
        this as ChannelConfigWithInfo,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChannelConfigWithInfo;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChannelConfigWithInfo &&
            const DeepCollectionEquality().equals(
              other.allowedFlagReasons,
              _this.allowedFlagReasons,
            ) &&
            (identical(other.autoTranslation, _this.autoTranslation) ||
                other.autoTranslation == _this.autoTranslation) &&
            (identical(other.automod, _this.automod) ||
                other.automod == _this.automod) &&
            (identical(other.automodBehavior, _this.automodBehavior) ||
                other.automodBehavior == _this.automodBehavior) &&
            (identical(other.automodThresholds, _this.automodThresholds) ||
                other.automodThresholds == _this.automodThresholds) &&
            (identical(other.blocklist, _this.blocklist) ||
                other.blocklist == _this.blocklist) &&
            (identical(other.blocklistBehavior, _this.blocklistBehavior) ||
                other.blocklistBehavior == _this.blocklistBehavior) &&
            const DeepCollectionEquality().equals(
              other.blocklists,
              _this.blocklists,
            ) &&
            (identical(other.chatPreferences, _this.chatPreferences) ||
                other.chatPreferences == _this.chatPreferences) &&
            const DeepCollectionEquality().equals(
              other.commands,
              _this.commands,
            ) &&
            (identical(other.connectEvents, _this.connectEvents) ||
                other.connectEvents == _this.connectEvents) &&
            (identical(other.countMessages, _this.countMessages) ||
                other.countMessages == _this.countMessages) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.customEvents, _this.customEvents) ||
                other.customEvents == _this.customEvents) &&
            (identical(other.deliveryEvents, _this.deliveryEvents) ||
                other.deliveryEvents == _this.deliveryEvents) &&
            const DeepCollectionEquality().equals(other.grants, _this.grants) &&
            (identical(other.markMessagesPending, _this.markMessagesPending) ||
                other.markMessagesPending == _this.markMessagesPending) &&
            const DeepCollectionEquality().equals(
              other.markTypes,
              _this.markTypes,
            ) &&
            (identical(other.maxMessageLength, _this.maxMessageLength) ||
                other.maxMessageLength == _this.maxMessageLength) &&
            (identical(other.messageRetention, _this.messageRetention) ||
                other.messageRetention == _this.messageRetention) &&
            (identical(other.mutes, _this.mutes) ||
                other.mutes == _this.mutes) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.partitionSize, _this.partitionSize) ||
                other.partitionSize == _this.partitionSize) &&
            (identical(other.partitionTtl, _this.partitionTtl) ||
                other.partitionTtl == _this.partitionTtl) &&
            (identical(other.polls, _this.polls) ||
                other.polls == _this.polls) &&
            (identical(other.pushLevel, _this.pushLevel) ||
                other.pushLevel == _this.pushLevel) &&
            (identical(other.pushNotifications, _this.pushNotifications) ||
                other.pushNotifications == _this.pushNotifications) &&
            (identical(other.quotes, _this.quotes) ||
                other.quotes == _this.quotes) &&
            (identical(other.reactions, _this.reactions) ||
                other.reactions == _this.reactions) &&
            (identical(other.readEvents, _this.readEvents) ||
                other.readEvents == _this.readEvents) &&
            (identical(other.reminders, _this.reminders) ||
                other.reminders == _this.reminders) &&
            (identical(other.replies, _this.replies) ||
                other.replies == _this.replies) &&
            (identical(
                  other.scheduledMessagesMaxLeadTimeSeconds,
                  _this.scheduledMessagesMaxLeadTimeSeconds,
                ) ||
                other.scheduledMessagesMaxLeadTimeSeconds ==
                    _this.scheduledMessagesMaxLeadTimeSeconds) &&
            (identical(
                  other.scheduledMessagesMaxPerChannel,
                  _this.scheduledMessagesMaxPerChannel,
                ) ||
                other.scheduledMessagesMaxPerChannel ==
                    _this.scheduledMessagesMaxPerChannel) &&
            (identical(
                  other.scheduledMessagesMaxPerUser,
                  _this.scheduledMessagesMaxPerUser,
                ) ||
                other.scheduledMessagesMaxPerUser ==
                    _this.scheduledMessagesMaxPerUser) &&
            (identical(
                  other.scheduledMessagesMinLeadTimeSeconds,
                  _this.scheduledMessagesMinLeadTimeSeconds,
                ) ||
                other.scheduledMessagesMinLeadTimeSeconds ==
                    _this.scheduledMessagesMinLeadTimeSeconds) &&
            (identical(other.search, _this.search) ||
                other.search == _this.search) &&
            (identical(other.sharedLocations, _this.sharedLocations) ||
                other.sharedLocations == _this.sharedLocations) &&
            (identical(
                  other.skipLastMsgUpdateForSystemMsgs,
                  _this.skipLastMsgUpdateForSystemMsgs,
                ) ||
                other.skipLastMsgUpdateForSystemMsgs ==
                    _this.skipLastMsgUpdateForSystemMsgs) &&
            (identical(other.typingEvents, _this.typingEvents) ||
                other.typingEvents == _this.typingEvents) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.uploads, _this.uploads) ||
                other.uploads == _this.uploads) &&
            (identical(other.urlEnrichment, _this.urlEnrichment) ||
                other.urlEnrichment == _this.urlEnrichment) &&
            (identical(
                  other.userMessageReminders,
                  _this.userMessageReminders,
                ) ||
                other.userMessageReminders == _this.userMessageReminders) &&
            (identical(other.voiceTranscription, _this.voiceTranscription) ||
                other.voiceTranscription == _this.voiceTranscription));
  }

  @override
  int get hashCode {
    final _this = this as ChannelConfigWithInfo;
    return Object.hashAll([
      runtimeType,
      const DeepCollectionEquality().hash(_this.allowedFlagReasons),
      _this.autoTranslation,
      _this.automod,
      _this.automodBehavior,
      _this.automodThresholds,
      _this.blocklist,
      _this.blocklistBehavior,
      const DeepCollectionEquality().hash(_this.blocklists),
      _this.chatPreferences,
      const DeepCollectionEquality().hash(_this.commands),
      _this.connectEvents,
      _this.countMessages,
      _this.createdAt,
      _this.customEvents,
      _this.deliveryEvents,
      const DeepCollectionEquality().hash(_this.grants),
      _this.markMessagesPending,
      const DeepCollectionEquality().hash(_this.markTypes),
      _this.maxMessageLength,
      _this.messageRetention,
      _this.mutes,
      _this.name,
      _this.partitionSize,
      _this.partitionTtl,
      _this.polls,
      _this.pushLevel,
      _this.pushNotifications,
      _this.quotes,
      _this.reactions,
      _this.readEvents,
      _this.reminders,
      _this.replies,
      _this.scheduledMessagesMaxLeadTimeSeconds,
      _this.scheduledMessagesMaxPerChannel,
      _this.scheduledMessagesMaxPerUser,
      _this.scheduledMessagesMinLeadTimeSeconds,
      _this.search,
      _this.sharedLocations,
      _this.skipLastMsgUpdateForSystemMsgs,
      _this.typingEvents,
      _this.updatedAt,
      _this.uploads,
      _this.urlEnrichment,
      _this.userMessageReminders,
      _this.voiceTranscription,
    ]);
  }

  @override
  String toString() {
    final _this = this as ChannelConfigWithInfo;
    return 'ChannelConfigWithInfo(allowedFlagReasons: ${_this.allowedFlagReasons}, autoTranslation: ${_this.autoTranslation}, automod: ${_this.automod}, automodBehavior: ${_this.automodBehavior}, automodThresholds: ${_this.automodThresholds}, blocklist: ${_this.blocklist}, blocklistBehavior: ${_this.blocklistBehavior}, blocklists: ${_this.blocklists}, chatPreferences: ${_this.chatPreferences}, commands: ${_this.commands}, connectEvents: ${_this.connectEvents}, countMessages: ${_this.countMessages}, createdAt: ${_this.createdAt}, customEvents: ${_this.customEvents}, deliveryEvents: ${_this.deliveryEvents}, grants: ${_this.grants}, markMessagesPending: ${_this.markMessagesPending}, markTypes: ${_this.markTypes}, maxMessageLength: ${_this.maxMessageLength}, messageRetention: ${_this.messageRetention}, mutes: ${_this.mutes}, name: ${_this.name}, partitionSize: ${_this.partitionSize}, partitionTtl: ${_this.partitionTtl}, polls: ${_this.polls}, pushLevel: ${_this.pushLevel}, pushNotifications: ${_this.pushNotifications}, quotes: ${_this.quotes}, reactions: ${_this.reactions}, readEvents: ${_this.readEvents}, reminders: ${_this.reminders}, replies: ${_this.replies}, scheduledMessagesMaxLeadTimeSeconds: ${_this.scheduledMessagesMaxLeadTimeSeconds}, scheduledMessagesMaxPerChannel: ${_this.scheduledMessagesMaxPerChannel}, scheduledMessagesMaxPerUser: ${_this.scheduledMessagesMaxPerUser}, scheduledMessagesMinLeadTimeSeconds: ${_this.scheduledMessagesMinLeadTimeSeconds}, search: ${_this.search}, sharedLocations: ${_this.sharedLocations}, skipLastMsgUpdateForSystemMsgs: ${_this.skipLastMsgUpdateForSystemMsgs}, typingEvents: ${_this.typingEvents}, updatedAt: ${_this.updatedAt}, uploads: ${_this.uploads}, urlEnrichment: ${_this.urlEnrichment}, userMessageReminders: ${_this.userMessageReminders}, voiceTranscription: ${_this.voiceTranscription})';
  }
}

/// @nodoc
abstract mixin class $ChannelConfigWithInfoCopyWith<$Res> {
  factory $ChannelConfigWithInfoCopyWith(
    ChannelConfigWithInfo value,
    $Res Function(ChannelConfigWithInfo) _then,
  ) = _$ChannelConfigWithInfoCopyWithImpl;
  @useResult
  $Res call({
    List<String>? allowedFlagReasons,
    AutoTranslationConfig? autoTranslation,
    AutomodMode automod,
    ChannelModerationBehavior automodBehavior,
    Thresholds? automodThresholds,
    String? blocklist,
    ChannelModerationBehavior? blocklistBehavior,
    List<BlockListOptions>? blocklists,
    ChatPreferences? chatPreferences,
    List<Command> commands,
    bool connectEvents,
    bool countMessages,
    DateTime createdAt,
    bool customEvents,
    bool deliveryEvents,
    Map<String, List<String>>? grants,
    bool markMessagesPending,
    List<String>? markTypes,
    int maxMessageLength,
    String messageRetention,
    bool mutes,
    String name,
    int? partitionSize,
    String? partitionTtl,
    bool polls,
    PushLevel? pushLevel,
    bool pushNotifications,
    bool quotes,
    bool reactions,
    bool readEvents,
    bool reminders,
    bool replies,
    int? scheduledMessagesMaxLeadTimeSeconds,
    int? scheduledMessagesMaxPerChannel,
    int? scheduledMessagesMaxPerUser,
    int? scheduledMessagesMinLeadTimeSeconds,
    bool search,
    bool sharedLocations,
    bool skipLastMsgUpdateForSystemMsgs,
    bool typingEvents,
    DateTime updatedAt,
    bool uploads,
    bool urlEnrichment,
    bool userMessageReminders,
    bool voiceTranscription,
  });
}

/// @nodoc
class _$ChannelConfigWithInfoCopyWithImpl<$Res>
    implements $ChannelConfigWithInfoCopyWith<$Res> {
  _$ChannelConfigWithInfoCopyWithImpl(this._self, this._then);

  final ChannelConfigWithInfo _self;
  final $Res Function(ChannelConfigWithInfo) _then;

  /// Create a copy of ChannelConfigWithInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? allowedFlagReasons = freezed,
    Object? autoTranslation = freezed,
    Object? automod = null,
    Object? automodBehavior = null,
    Object? automodThresholds = freezed,
    Object? blocklist = freezed,
    Object? blocklistBehavior = freezed,
    Object? blocklists = freezed,
    Object? chatPreferences = freezed,
    Object? commands = null,
    Object? connectEvents = null,
    Object? countMessages = null,
    Object? createdAt = null,
    Object? customEvents = null,
    Object? deliveryEvents = null,
    Object? grants = freezed,
    Object? markMessagesPending = null,
    Object? markTypes = freezed,
    Object? maxMessageLength = null,
    Object? messageRetention = null,
    Object? mutes = null,
    Object? name = null,
    Object? partitionSize = freezed,
    Object? partitionTtl = freezed,
    Object? polls = null,
    Object? pushLevel = freezed,
    Object? pushNotifications = null,
    Object? quotes = null,
    Object? reactions = null,
    Object? readEvents = null,
    Object? reminders = null,
    Object? replies = null,
    Object? scheduledMessagesMaxLeadTimeSeconds = freezed,
    Object? scheduledMessagesMaxPerChannel = freezed,
    Object? scheduledMessagesMaxPerUser = freezed,
    Object? scheduledMessagesMinLeadTimeSeconds = freezed,
    Object? search = null,
    Object? sharedLocations = null,
    Object? skipLastMsgUpdateForSystemMsgs = null,
    Object? typingEvents = null,
    Object? updatedAt = null,
    Object? uploads = null,
    Object? urlEnrichment = null,
    Object? userMessageReminders = null,
    Object? voiceTranscription = null,
  }) {
    return _then(
      ChannelConfigWithInfo(
        allowedFlagReasons: freezed == allowedFlagReasons
            ? _self.allowedFlagReasons
            : allowedFlagReasons // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        autoTranslation: freezed == autoTranslation
            ? _self.autoTranslation
            : autoTranslation // ignore: cast_nullable_to_non_nullable
                  as AutoTranslationConfig?,
        automod: null == automod
            ? _self.automod
            : automod // ignore: cast_nullable_to_non_nullable
                  as AutomodMode,
        automodBehavior: null == automodBehavior
            ? _self.automodBehavior
            : automodBehavior // ignore: cast_nullable_to_non_nullable
                  as ChannelModerationBehavior,
        automodThresholds: freezed == automodThresholds
            ? _self.automodThresholds
            : automodThresholds // ignore: cast_nullable_to_non_nullable
                  as Thresholds?,
        blocklist: freezed == blocklist
            ? _self.blocklist
            : blocklist // ignore: cast_nullable_to_non_nullable
                  as String?,
        blocklistBehavior: freezed == blocklistBehavior
            ? _self.blocklistBehavior
            : blocklistBehavior // ignore: cast_nullable_to_non_nullable
                  as ChannelModerationBehavior?,
        blocklists: freezed == blocklists
            ? _self.blocklists
            : blocklists // ignore: cast_nullable_to_non_nullable
                  as List<BlockListOptions>?,
        chatPreferences: freezed == chatPreferences
            ? _self.chatPreferences
            : chatPreferences // ignore: cast_nullable_to_non_nullable
                  as ChatPreferences?,
        commands: null == commands
            ? _self.commands
            : commands // ignore: cast_nullable_to_non_nullable
                  as List<Command>,
        connectEvents: null == connectEvents
            ? _self.connectEvents
            : connectEvents // ignore: cast_nullable_to_non_nullable
                  as bool,
        countMessages: null == countMessages
            ? _self.countMessages
            : countMessages // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        customEvents: null == customEvents
            ? _self.customEvents
            : customEvents // ignore: cast_nullable_to_non_nullable
                  as bool,
        deliveryEvents: null == deliveryEvents
            ? _self.deliveryEvents
            : deliveryEvents // ignore: cast_nullable_to_non_nullable
                  as bool,
        grants: freezed == grants
            ? _self.grants
            : grants // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<String>>?,
        markMessagesPending: null == markMessagesPending
            ? _self.markMessagesPending
            : markMessagesPending // ignore: cast_nullable_to_non_nullable
                  as bool,
        markTypes: freezed == markTypes
            ? _self.markTypes
            : markTypes // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        maxMessageLength: null == maxMessageLength
            ? _self.maxMessageLength
            : maxMessageLength // ignore: cast_nullable_to_non_nullable
                  as int,
        messageRetention: null == messageRetention
            ? _self.messageRetention
            : messageRetention // ignore: cast_nullable_to_non_nullable
                  as String,
        mutes: null == mutes
            ? _self.mutes
            : mutes // ignore: cast_nullable_to_non_nullable
                  as bool,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        partitionSize: freezed == partitionSize
            ? _self.partitionSize
            : partitionSize // ignore: cast_nullable_to_non_nullable
                  as int?,
        partitionTtl: freezed == partitionTtl
            ? _self.partitionTtl
            : partitionTtl // ignore: cast_nullable_to_non_nullable
                  as String?,
        polls: null == polls
            ? _self.polls
            : polls // ignore: cast_nullable_to_non_nullable
                  as bool,
        pushLevel: freezed == pushLevel
            ? _self.pushLevel
            : pushLevel // ignore: cast_nullable_to_non_nullable
                  as PushLevel?,
        pushNotifications: null == pushNotifications
            ? _self.pushNotifications
            : pushNotifications // ignore: cast_nullable_to_non_nullable
                  as bool,
        quotes: null == quotes
            ? _self.quotes
            : quotes // ignore: cast_nullable_to_non_nullable
                  as bool,
        reactions: null == reactions
            ? _self.reactions
            : reactions // ignore: cast_nullable_to_non_nullable
                  as bool,
        readEvents: null == readEvents
            ? _self.readEvents
            : readEvents // ignore: cast_nullable_to_non_nullable
                  as bool,
        reminders: null == reminders
            ? _self.reminders
            : reminders // ignore: cast_nullable_to_non_nullable
                  as bool,
        replies: null == replies
            ? _self.replies
            : replies // ignore: cast_nullable_to_non_nullable
                  as bool,
        scheduledMessagesMaxLeadTimeSeconds:
            freezed == scheduledMessagesMaxLeadTimeSeconds
            ? _self.scheduledMessagesMaxLeadTimeSeconds
            : scheduledMessagesMaxLeadTimeSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        scheduledMessagesMaxPerChannel:
            freezed == scheduledMessagesMaxPerChannel
            ? _self.scheduledMessagesMaxPerChannel
            : scheduledMessagesMaxPerChannel // ignore: cast_nullable_to_non_nullable
                  as int?,
        scheduledMessagesMaxPerUser: freezed == scheduledMessagesMaxPerUser
            ? _self.scheduledMessagesMaxPerUser
            : scheduledMessagesMaxPerUser // ignore: cast_nullable_to_non_nullable
                  as int?,
        scheduledMessagesMinLeadTimeSeconds:
            freezed == scheduledMessagesMinLeadTimeSeconds
            ? _self.scheduledMessagesMinLeadTimeSeconds
            : scheduledMessagesMinLeadTimeSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        search: null == search
            ? _self.search
            : search // ignore: cast_nullable_to_non_nullable
                  as bool,
        sharedLocations: null == sharedLocations
            ? _self.sharedLocations
            : sharedLocations // ignore: cast_nullable_to_non_nullable
                  as bool,
        skipLastMsgUpdateForSystemMsgs: null == skipLastMsgUpdateForSystemMsgs
            ? _self.skipLastMsgUpdateForSystemMsgs
            : skipLastMsgUpdateForSystemMsgs // ignore: cast_nullable_to_non_nullable
                  as bool,
        typingEvents: null == typingEvents
            ? _self.typingEvents
            : typingEvents // ignore: cast_nullable_to_non_nullable
                  as bool,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        uploads: null == uploads
            ? _self.uploads
            : uploads // ignore: cast_nullable_to_non_nullable
                  as bool,
        urlEnrichment: null == urlEnrichment
            ? _self.urlEnrichment
            : urlEnrichment // ignore: cast_nullable_to_non_nullable
                  as bool,
        userMessageReminders: null == userMessageReminders
            ? _self.userMessageReminders
            : userMessageReminders // ignore: cast_nullable_to_non_nullable
                  as bool,
        voiceTranscription: null == voiceTranscription
            ? _self.voiceTranscription
            : voiceTranscription // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}
