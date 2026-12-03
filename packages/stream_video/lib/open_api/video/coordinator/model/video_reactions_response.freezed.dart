// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'video_reactions_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VideoReactionsResponse {
  /// Create a copy of VideoReactionsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VideoReactionsResponseCopyWith<VideoReactionsResponse> get copyWith =>
      _$VideoReactionsResponseCopyWithImpl<VideoReactionsResponse>(
        this as VideoReactionsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as VideoReactionsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VideoReactionsResponse &&
            (identical(other.countOverTime, _this.countOverTime) ||
                other.countOverTime == _this.countOverTime) &&
            (identical(other.reaction, _this.reaction) ||
                other.reaction == _this.reaction));
  }

  @override
  int get hashCode {
    final _this = this as VideoReactionsResponse;
    return Object.hash(runtimeType, _this.countOverTime, _this.reaction);
  }

  @override
  String toString() {
    final _this = this as VideoReactionsResponse;
    return 'VideoReactionsResponse(countOverTime: ${_this.countOverTime}, reaction: ${_this.reaction})';
  }
}

/// @nodoc
abstract mixin class $VideoReactionsResponseCopyWith<$Res> {
  factory $VideoReactionsResponseCopyWith(
    VideoReactionsResponse value,
    $Res Function(VideoReactionsResponse) _then,
  ) = _$VideoReactionsResponseCopyWithImpl;
  @useResult
  $Res call({VideoReactionOverTimeResponse? countOverTime, String reaction});
}

/// @nodoc
class _$VideoReactionsResponseCopyWithImpl<$Res>
    implements $VideoReactionsResponseCopyWith<$Res> {
  _$VideoReactionsResponseCopyWithImpl(this._self, this._then);

  final VideoReactionsResponse _self;
  final $Res Function(VideoReactionsResponse) _then;

  /// Create a copy of VideoReactionsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? countOverTime = freezed, Object? reaction = null}) {
    return _then(
      VideoReactionsResponse(
        countOverTime: freezed == countOverTime
            ? _self.countOverTime
            : countOverTime // ignore: cast_nullable_to_non_nullable
                  as VideoReactionOverTimeResponse?,
        reaction: null == reaction
            ? _self.reaction
            : reaction // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
