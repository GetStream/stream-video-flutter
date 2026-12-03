// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'video_reaction_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VideoReactionResponse {
  /// Create a copy of VideoReactionResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VideoReactionResponseCopyWith<VideoReactionResponse> get copyWith =>
      _$VideoReactionResponseCopyWithImpl<VideoReactionResponse>(
        this as VideoReactionResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as VideoReactionResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VideoReactionResponse &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.emojiCode, _this.emojiCode) ||
                other.emojiCode == _this.emojiCode) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as VideoReactionResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.custom),
      _this.emojiCode,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as VideoReactionResponse;
    return 'VideoReactionResponse(custom: ${_this.custom}, emojiCode: ${_this.emojiCode}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $VideoReactionResponseCopyWith<$Res> {
  factory $VideoReactionResponseCopyWith(
    VideoReactionResponse value,
    $Res Function(VideoReactionResponse) _then,
  ) = _$VideoReactionResponseCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?>? custom,
    String? emojiCode,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$VideoReactionResponseCopyWithImpl<$Res>
    implements $VideoReactionResponseCopyWith<$Res> {
  _$VideoReactionResponseCopyWithImpl(this._self, this._then);

  final VideoReactionResponse _self;
  final $Res Function(VideoReactionResponse) _then;

  /// Create a copy of VideoReactionResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? custom = freezed,
    Object? emojiCode = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      VideoReactionResponse(
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        emojiCode: freezed == emojiCode
            ? _self.emojiCode
            : emojiCode // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}
