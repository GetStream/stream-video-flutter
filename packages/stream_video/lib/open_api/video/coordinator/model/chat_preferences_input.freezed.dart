// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_preferences_input.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatPreferencesInput {
  /// Create a copy of ChatPreferencesInput
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChatPreferencesInputCopyWith<ChatPreferencesInput> get copyWith =>
      _$ChatPreferencesInputCopyWithImpl<ChatPreferencesInput>(
        this as ChatPreferencesInput,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChatPreferencesInput;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChatPreferencesInput &&
            (identical(other.channelMentions, _this.channelMentions) ||
                other.channelMentions == _this.channelMentions) &&
            (identical(other.defaultPreference, _this.defaultPreference) ||
                other.defaultPreference == _this.defaultPreference) &&
            (identical(other.directMentions, _this.directMentions) ||
                other.directMentions == _this.directMentions) &&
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
    final _this = this as ChatPreferencesInput;
    return Object.hash(
      runtimeType,
      _this.channelMentions,
      _this.defaultPreference,
      _this.directMentions,
      _this.groupMentions,
      _this.hereMentions,
      _this.roleMentions,
      _this.threadReplies,
    );
  }

  @override
  String toString() {
    final _this = this as ChatPreferencesInput;
    return 'ChatPreferencesInput(channelMentions: ${_this.channelMentions}, defaultPreference: ${_this.defaultPreference}, directMentions: ${_this.directMentions}, groupMentions: ${_this.groupMentions}, hereMentions: ${_this.hereMentions}, roleMentions: ${_this.roleMentions}, threadReplies: ${_this.threadReplies})';
  }
}

/// @nodoc
abstract mixin class $ChatPreferencesInputCopyWith<$Res> {
  factory $ChatPreferencesInputCopyWith(
    ChatPreferencesInput value,
    $Res Function(ChatPreferencesInput) _then,
  ) = _$ChatPreferencesInputCopyWithImpl;
  @useResult
  $Res call({
    ChatPreferencesInputChannelMentions? channelMentions,
    ChatPreferencesInputDefaultPreference? defaultPreference,
    ChatPreferencesInputDirectMentions? directMentions,
    ChatPreferencesInputGroupMentions? groupMentions,
    ChatPreferencesInputHereMentions? hereMentions,
    ChatPreferencesInputRoleMentions? roleMentions,
    ChatPreferencesInputThreadReplies? threadReplies,
  });
}

/// @nodoc
class _$ChatPreferencesInputCopyWithImpl<$Res>
    implements $ChatPreferencesInputCopyWith<$Res> {
  _$ChatPreferencesInputCopyWithImpl(this._self, this._then);

  final ChatPreferencesInput _self;
  final $Res Function(ChatPreferencesInput) _then;

  /// Create a copy of ChatPreferencesInput
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channelMentions = freezed,
    Object? defaultPreference = freezed,
    Object? directMentions = freezed,
    Object? groupMentions = freezed,
    Object? hereMentions = freezed,
    Object? roleMentions = freezed,
    Object? threadReplies = freezed,
  }) {
    return _then(
      ChatPreferencesInput(
        channelMentions: freezed == channelMentions
            ? _self.channelMentions
            : channelMentions // ignore: cast_nullable_to_non_nullable
                  as ChatPreferencesInputChannelMentions?,
        defaultPreference: freezed == defaultPreference
            ? _self.defaultPreference
            : defaultPreference // ignore: cast_nullable_to_non_nullable
                  as ChatPreferencesInputDefaultPreference?,
        directMentions: freezed == directMentions
            ? _self.directMentions
            : directMentions // ignore: cast_nullable_to_non_nullable
                  as ChatPreferencesInputDirectMentions?,
        groupMentions: freezed == groupMentions
            ? _self.groupMentions
            : groupMentions // ignore: cast_nullable_to_non_nullable
                  as ChatPreferencesInputGroupMentions?,
        hereMentions: freezed == hereMentions
            ? _self.hereMentions
            : hereMentions // ignore: cast_nullable_to_non_nullable
                  as ChatPreferencesInputHereMentions?,
        roleMentions: freezed == roleMentions
            ? _self.roleMentions
            : roleMentions // ignore: cast_nullable_to_non_nullable
                  as ChatPreferencesInputRoleMentions?,
        threadReplies: freezed == threadReplies
            ? _self.threadReplies
            : threadReplies // ignore: cast_nullable_to_non_nullable
                  as ChatPreferencesInputThreadReplies?,
      ),
    );
  }
}
