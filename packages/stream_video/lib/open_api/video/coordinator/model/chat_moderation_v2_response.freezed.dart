// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_moderation_v2_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatModerationV2Response {
  /// Create a copy of ChatModerationV2Response
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChatModerationV2ResponseCopyWith<ChatModerationV2Response> get copyWith =>
      _$ChatModerationV2ResponseCopyWithImpl<ChatModerationV2Response>(
        this as ChatModerationV2Response,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChatModerationV2Response;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChatModerationV2Response &&
            (identical(other.action, _this.action) ||
                other.action == _this.action) &&
            (identical(other.blocklistMatched, _this.blocklistMatched) ||
                other.blocklistMatched == _this.blocklistMatched) &&
            const DeepCollectionEquality().equals(
              other.blocklistsMatched,
              _this.blocklistsMatched,
            ) &&
            const DeepCollectionEquality().equals(
              other.imageHarms,
              _this.imageHarms,
            ) &&
            (identical(other.originalText, _this.originalText) ||
                other.originalText == _this.originalText) &&
            (identical(
                  other.platformCircumvented,
                  _this.platformCircumvented,
                ) ||
                other.platformCircumvented == _this.platformCircumvented) &&
            (identical(
                  other.semanticFilterMatched,
                  _this.semanticFilterMatched,
                ) ||
                other.semanticFilterMatched == _this.semanticFilterMatched) &&
            const DeepCollectionEquality().equals(
              other.textHarms,
              _this.textHarms,
            ));
  }

  @override
  int get hashCode {
    final _this = this as ChatModerationV2Response;
    return Object.hash(
      runtimeType,
      _this.action,
      _this.blocklistMatched,
      const DeepCollectionEquality().hash(_this.blocklistsMatched),
      const DeepCollectionEquality().hash(_this.imageHarms),
      _this.originalText,
      _this.platformCircumvented,
      _this.semanticFilterMatched,
      const DeepCollectionEquality().hash(_this.textHarms),
    );
  }

  @override
  String toString() {
    final _this = this as ChatModerationV2Response;
    return 'ChatModerationV2Response(action: ${_this.action}, blocklistMatched: ${_this.blocklistMatched}, blocklistsMatched: ${_this.blocklistsMatched}, imageHarms: ${_this.imageHarms}, originalText: ${_this.originalText}, platformCircumvented: ${_this.platformCircumvented}, semanticFilterMatched: ${_this.semanticFilterMatched}, textHarms: ${_this.textHarms})';
  }
}

/// @nodoc
abstract mixin class $ChatModerationV2ResponseCopyWith<$Res> {
  factory $ChatModerationV2ResponseCopyWith(
    ChatModerationV2Response value,
    $Res Function(ChatModerationV2Response) _then,
  ) = _$ChatModerationV2ResponseCopyWithImpl;
  @useResult
  $Res call({
    String action,
    String? blocklistMatched,
    List<String>? blocklistsMatched,
    List<String>? imageHarms,
    String originalText,
    bool? platformCircumvented,
    String? semanticFilterMatched,
    List<String>? textHarms,
  });
}

/// @nodoc
class _$ChatModerationV2ResponseCopyWithImpl<$Res>
    implements $ChatModerationV2ResponseCopyWith<$Res> {
  _$ChatModerationV2ResponseCopyWithImpl(this._self, this._then);

  final ChatModerationV2Response _self;
  final $Res Function(ChatModerationV2Response) _then;

  /// Create a copy of ChatModerationV2Response
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? action = null,
    Object? blocklistMatched = freezed,
    Object? blocklistsMatched = freezed,
    Object? imageHarms = freezed,
    Object? originalText = null,
    Object? platformCircumvented = freezed,
    Object? semanticFilterMatched = freezed,
    Object? textHarms = freezed,
  }) {
    return _then(
      ChatModerationV2Response(
        action: null == action
            ? _self.action
            : action // ignore: cast_nullable_to_non_nullable
                  as String,
        blocklistMatched: freezed == blocklistMatched
            ? _self.blocklistMatched
            : blocklistMatched // ignore: cast_nullable_to_non_nullable
                  as String?,
        blocklistsMatched: freezed == blocklistsMatched
            ? _self.blocklistsMatched
            : blocklistsMatched // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        imageHarms: freezed == imageHarms
            ? _self.imageHarms
            : imageHarms // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        originalText: null == originalText
            ? _self.originalText
            : originalText // ignore: cast_nullable_to_non_nullable
                  as String,
        platformCircumvented: freezed == platformCircumvented
            ? _self.platformCircumvented
            : platformCircumvented // ignore: cast_nullable_to_non_nullable
                  as bool?,
        semanticFilterMatched: freezed == semanticFilterMatched
            ? _self.semanticFilterMatched
            : semanticFilterMatched // ignore: cast_nullable_to_non_nullable
                  as String?,
        textHarms: freezed == textHarms
            ? _self.textHarms
            : textHarms // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
      ),
    );
  }
}
