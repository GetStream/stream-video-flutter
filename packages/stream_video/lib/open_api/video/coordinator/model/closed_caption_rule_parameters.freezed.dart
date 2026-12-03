// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'closed_caption_rule_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClosedCaptionRuleParameters {
  /// Create a copy of ClosedCaptionRuleParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ClosedCaptionRuleParametersCopyWith<ClosedCaptionRuleParameters>
  get copyWith =>
      _$ClosedCaptionRuleParametersCopyWithImpl<ClosedCaptionRuleParameters>(
        this as ClosedCaptionRuleParameters,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ClosedCaptionRuleParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ClosedCaptionRuleParameters &&
            const DeepCollectionEquality().equals(
              other.harmLabels,
              _this.harmLabels,
            ) &&
            const DeepCollectionEquality().equals(
              other.llmHarmLabels,
              _this.llmHarmLabels,
            ) &&
            const DeepCollectionEquality().equals(
              other.severities,
              _this.severities,
            ) &&
            (identical(other.severity, _this.severity) ||
                other.severity == _this.severity) &&
            (identical(other.threshold, _this.threshold) ||
                other.threshold == _this.threshold) &&
            (identical(other.timeWindow, _this.timeWindow) ||
                other.timeWindow == _this.timeWindow));
  }

  @override
  int get hashCode {
    final _this = this as ClosedCaptionRuleParameters;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.harmLabels),
      const DeepCollectionEquality().hash(_this.llmHarmLabels),
      const DeepCollectionEquality().hash(_this.severities),
      _this.severity,
      _this.threshold,
      _this.timeWindow,
    );
  }

  @override
  String toString() {
    final _this = this as ClosedCaptionRuleParameters;
    return 'ClosedCaptionRuleParameters(harmLabels: ${_this.harmLabels}, llmHarmLabels: ${_this.llmHarmLabels}, severities: ${_this.severities}, severity: ${_this.severity}, threshold: ${_this.threshold}, timeWindow: ${_this.timeWindow})';
  }
}

/// @nodoc
abstract mixin class $ClosedCaptionRuleParametersCopyWith<$Res> {
  factory $ClosedCaptionRuleParametersCopyWith(
    ClosedCaptionRuleParameters value,
    $Res Function(ClosedCaptionRuleParameters) _then,
  ) = _$ClosedCaptionRuleParametersCopyWithImpl;
  @useResult
  $Res call({
    List<String>? harmLabels,
    Map<String, String>? llmHarmLabels,
    List<String>? severities,
    String? severity,
    int? threshold,
    String? timeWindow,
  });
}

/// @nodoc
class _$ClosedCaptionRuleParametersCopyWithImpl<$Res>
    implements $ClosedCaptionRuleParametersCopyWith<$Res> {
  _$ClosedCaptionRuleParametersCopyWithImpl(this._self, this._then);

  final ClosedCaptionRuleParameters _self;
  final $Res Function(ClosedCaptionRuleParameters) _then;

  /// Create a copy of ClosedCaptionRuleParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? harmLabels = freezed,
    Object? llmHarmLabels = freezed,
    Object? severities = freezed,
    Object? severity = freezed,
    Object? threshold = freezed,
    Object? timeWindow = freezed,
  }) {
    return _then(
      ClosedCaptionRuleParameters(
        harmLabels: freezed == harmLabels
            ? _self.harmLabels
            : harmLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        llmHarmLabels: freezed == llmHarmLabels
            ? _self.llmHarmLabels
            : llmHarmLabels // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        severities: freezed == severities
            ? _self.severities
            : severities // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        severity: freezed == severity
            ? _self.severity
            : severity // ignore: cast_nullable_to_non_nullable
                  as String?,
        threshold: freezed == threshold
            ? _self.threshold
            : threshold // ignore: cast_nullable_to_non_nullable
                  as int?,
        timeWindow: freezed == timeWindow
            ? _self.timeWindow
            : timeWindow // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
