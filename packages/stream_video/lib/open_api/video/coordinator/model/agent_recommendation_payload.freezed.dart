// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_recommendation_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AgentRecommendationPayload {
  /// Create a copy of AgentRecommendationPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AgentRecommendationPayloadCopyWith<AgentRecommendationPayload>
  get copyWith =>
      _$AgentRecommendationPayloadCopyWithImpl<AgentRecommendationPayload>(
        this as AgentRecommendationPayload,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AgentRecommendationPayload;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AgentRecommendationPayload &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.recommendedAction, _this.recommendedAction) ||
                other.recommendedAction == _this.recommendedAction));
  }

  @override
  int get hashCode {
    final _this = this as AgentRecommendationPayload;
    return Object.hash(runtimeType, _this.reason, _this.recommendedAction);
  }

  @override
  String toString() {
    final _this = this as AgentRecommendationPayload;
    return 'AgentRecommendationPayload(reason: ${_this.reason}, recommendedAction: ${_this.recommendedAction})';
  }
}

/// @nodoc
abstract mixin class $AgentRecommendationPayloadCopyWith<$Res> {
  factory $AgentRecommendationPayloadCopyWith(
    AgentRecommendationPayload value,
    $Res Function(AgentRecommendationPayload) _then,
  ) = _$AgentRecommendationPayloadCopyWithImpl;
  @useResult
  $Res call({
    String reason,
    AgentRecommendationPayloadRecommendedAction recommendedAction,
  });
}

/// @nodoc
class _$AgentRecommendationPayloadCopyWithImpl<$Res>
    implements $AgentRecommendationPayloadCopyWith<$Res> {
  _$AgentRecommendationPayloadCopyWithImpl(this._self, this._then);

  final AgentRecommendationPayload _self;
  final $Res Function(AgentRecommendationPayload) _then;

  /// Create a copy of AgentRecommendationPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? reason = null, Object? recommendedAction = null}) {
    return _then(
      AgentRecommendationPayload(
        reason: null == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String,
        recommendedAction: null == recommendedAction
            ? _self.recommendedAction
            : recommendedAction // ignore: cast_nullable_to_non_nullable
                  as AgentRecommendationPayloadRecommendedAction,
      ),
    );
  }
}
