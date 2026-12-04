// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_preferences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatPreferences {
  /// Create a copy of ChatPreferences
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChatPreferencesCopyWith<ChatPreferences> get copyWith =>
      _$ChatPreferencesCopyWithImpl<ChatPreferences>(
        this as ChatPreferences,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChatPreferences;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChatPreferences &&
            (identical(other.channelMentions, _this.channelMentions) ||
                other.channelMentions == _this.channelMentions) &&
            (identical(other.defaultPreference, _this.defaultPreference) ||
                other.defaultPreference == _this.defaultPreference) &&
            (identical(other.directMentions, _this.directMentions) ||
                other.directMentions == _this.directMentions) &&
            (identical(
                  other.distinctChannelMessages,
                  _this.distinctChannelMessages,
                ) ||
                other.distinctChannelMessages ==
                    _this.distinctChannelMessages) &&
            (identical(other.groupMentions, _this.groupMentions) ||
                other.groupMentions == _this.groupMentions) &&
            (identical(other.hereMentions, _this.hereMentions) ||
                other.hereMentions == _this.hereMentions) &&
            (identical(other.roleMentions, _this.roleMentions) ||
                other.roleMentions == _this.roleMentions) &&
            (identical(other.threadReplies, _this.threadReplies) ||
                other.threadReplies == _this.threadReplies));
  }

  @override
  int get hashCode {
    final _this = this as ChatPreferences;
    return Object.hash(
      runtimeType,
      _this.channelMentions,
      _this.defaultPreference,
      _this.directMentions,
      _this.distinctChannelMessages,
      _this.groupMentions,
      _this.hereMentions,
      _this.roleMentions,
      _this.threadReplies,
    );
  }

  @override
  String toString() {
    final _this = this as ChatPreferences;
    return 'ChatPreferences(channelMentions: ${_this.channelMentions}, defaultPreference: ${_this.defaultPreference}, directMentions: ${_this.directMentions}, distinctChannelMessages: ${_this.distinctChannelMessages}, groupMentions: ${_this.groupMentions}, hereMentions: ${_this.hereMentions}, roleMentions: ${_this.roleMentions}, threadReplies: ${_this.threadReplies})';
  }
}

/// @nodoc
abstract mixin class $ChatPreferencesCopyWith<$Res> {
  factory $ChatPreferencesCopyWith(
    ChatPreferences value,
    $Res Function(ChatPreferences) _then,
  ) = _$ChatPreferencesCopyWithImpl;
  @useResult
  $Res call({
    String? channelMentions,
    String? defaultPreference,
    String? directMentions,
    String? distinctChannelMessages,
    String? groupMentions,
    String? hereMentions,
    String? roleMentions,
    String? threadReplies,
  });
}

/// @nodoc
class _$ChatPreferencesCopyWithImpl<$Res>
    implements $ChatPreferencesCopyWith<$Res> {
  _$ChatPreferencesCopyWithImpl(this._self, this._then);

  final ChatPreferences _self;
  final $Res Function(ChatPreferences) _then;

  /// Create a copy of ChatPreferences
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channelMentions = freezed,
    Object? defaultPreference = freezed,
    Object? directMentions = freezed,
    Object? distinctChannelMessages = freezed,
    Object? groupMentions = freezed,
    Object? hereMentions = freezed,
    Object? roleMentions = freezed,
    Object? threadReplies = freezed,
  }) {
    return _then(
      ChatPreferences(
        channelMentions: freezed == channelMentions
            ? _self.channelMentions
            : channelMentions // ignore: cast_nullable_to_non_nullable
                  as String?,
        defaultPreference: freezed == defaultPreference
            ? _self.defaultPreference
            : defaultPreference // ignore: cast_nullable_to_non_nullable
                  as String?,
        directMentions: freezed == directMentions
            ? _self.directMentions
            : directMentions // ignore: cast_nullable_to_non_nullable
                  as String?,
        distinctChannelMessages: freezed == distinctChannelMessages
            ? _self.distinctChannelMessages
            : distinctChannelMessages // ignore: cast_nullable_to_non_nullable
                  as String?,
        groupMentions: freezed == groupMentions
            ? _self.groupMentions
            : groupMentions // ignore: cast_nullable_to_non_nullable
                  as String?,
        hereMentions: freezed == hereMentions
            ? _self.hereMentions
            : hereMentions // ignore: cast_nullable_to_non_nullable
                  as String?,
        roleMentions: freezed == roleMentions
            ? _self.roleMentions
            : roleMentions // ignore: cast_nullable_to_non_nullable
                  as String?,
        threadReplies: freezed == threadReplies
            ? _self.threadReplies
            : threadReplies // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
