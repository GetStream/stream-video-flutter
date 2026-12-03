// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlaybackResponse {
  /// Create a copy of PlaybackResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackResponseCopyWith<PlaybackResponse> get copyWith =>
      _$PlaybackResponseCopyWithImpl<PlaybackResponse>(
        this as PlaybackResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackResponse &&
            (identical(other.playlistUrl, _this.playlistUrl) ||
                other.playlistUrl == _this.playlistUrl) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.statsToken, _this.statsToken) ||
                other.statsToken == _this.statsToken) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as PlaybackResponse;
    return Object.hash(
      runtimeType,
      _this.playlistUrl,
      _this.reason,
      _this.statsToken,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as PlaybackResponse;
    return 'PlaybackResponse(playlistUrl: ${_this.playlistUrl}, reason: ${_this.reason}, statsToken: ${_this.statsToken}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $PlaybackResponseCopyWith<$Res> {
  factory $PlaybackResponseCopyWith(
    PlaybackResponse value,
    $Res Function(PlaybackResponse) _then,
  ) = _$PlaybackResponseCopyWithImpl;
  @useResult
  $Res call({
    String playlistUrl,
    PlaybackResponseReason reason,
    String? statsToken,
    PlaybackResponseType type,
  });
}

/// @nodoc
class _$PlaybackResponseCopyWithImpl<$Res>
    implements $PlaybackResponseCopyWith<$Res> {
  _$PlaybackResponseCopyWithImpl(this._self, this._then);

  final PlaybackResponse _self;
  final $Res Function(PlaybackResponse) _then;

  /// Create a copy of PlaybackResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? playlistUrl = null,
    Object? reason = null,
    Object? statsToken = freezed,
    Object? type = null,
  }) {
    return _then(
      PlaybackResponse(
        playlistUrl: null == playlistUrl
            ? _self.playlistUrl
            : playlistUrl // ignore: cast_nullable_to_non_nullable
                  as String,
        reason: null == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as PlaybackResponseReason,
        statsToken: freezed == statsToken
            ? _self.statsToken
            : statsToken // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as PlaybackResponseType,
      ),
    );
  }
}
