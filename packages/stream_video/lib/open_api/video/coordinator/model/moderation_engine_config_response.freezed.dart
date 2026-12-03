// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moderation_engine_config_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ModerationEngineConfigResponse {
  /// Create a copy of ModerationEngineConfigResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ModerationEngineConfigResponseCopyWith<ModerationEngineConfigResponse>
  get copyWith =>
      _$ModerationEngineConfigResponseCopyWithImpl<
        ModerationEngineConfigResponse
      >(this as ModerationEngineConfigResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ModerationEngineConfigResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ModerationEngineConfigResponse &&
            (identical(other.model, _this.model) ||
                other.model == _this.model) &&
            (identical(other.provider, _this.provider) ||
                other.provider == _this.provider) &&
            (identical(other.reasoningEffort, _this.reasoningEffort) ||
                other.reasoningEffort == _this.reasoningEffort) &&
            (identical(other.strictness, _this.strictness) ||
                other.strictness == _this.strictness));
  }

  @override
  int get hashCode {
    final _this = this as ModerationEngineConfigResponse;
    return Object.hash(
      runtimeType,
      _this.model,
      _this.provider,
      _this.reasoningEffort,
      _this.strictness,
    );
  }

  @override
  String toString() {
    final _this = this as ModerationEngineConfigResponse;
    return 'ModerationEngineConfigResponse(model: ${_this.model}, provider: ${_this.provider}, reasoningEffort: ${_this.reasoningEffort}, strictness: ${_this.strictness})';
  }
}

/// @nodoc
abstract mixin class $ModerationEngineConfigResponseCopyWith<$Res> {
  factory $ModerationEngineConfigResponseCopyWith(
    ModerationEngineConfigResponse value,
    $Res Function(ModerationEngineConfigResponse) _then,
  ) = _$ModerationEngineConfigResponseCopyWithImpl;
  @useResult
  $Res call({
    String? model,
    ModerationEngineConfigResponseProvider? provider,
    String? reasoningEffort,
    ModerationEngineConfigResponseStrictness? strictness,
  });
}

/// @nodoc
class _$ModerationEngineConfigResponseCopyWithImpl<$Res>
    implements $ModerationEngineConfigResponseCopyWith<$Res> {
  _$ModerationEngineConfigResponseCopyWithImpl(this._self, this._then);

  final ModerationEngineConfigResponse _self;
  final $Res Function(ModerationEngineConfigResponse) _then;

  /// Create a copy of ModerationEngineConfigResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? model = freezed,
    Object? provider = freezed,
    Object? reasoningEffort = freezed,
    Object? strictness = freezed,
  }) {
    return _then(
      ModerationEngineConfigResponse(
        model: freezed == model
            ? _self.model
            : model // ignore: cast_nullable_to_non_nullable
                  as String?,
        provider: freezed == provider
            ? _self.provider
            : provider // ignore: cast_nullable_to_non_nullable
                  as ModerationEngineConfigResponseProvider?,
        reasoningEffort: freezed == reasoningEffort
            ? _self.reasoningEffort
            : reasoningEffort // ignore: cast_nullable_to_non_nullable
                  as String?,
        strictness: freezed == strictness
            ? _self.strictness
            : strictness // ignore: cast_nullable_to_non_nullable
                  as ModerationEngineConfigResponseStrictness?,
      ),
    );
  }
}
