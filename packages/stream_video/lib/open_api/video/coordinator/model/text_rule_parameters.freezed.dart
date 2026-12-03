// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'text_rule_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TextRuleParameters {
  /// Create a copy of TextRuleParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TextRuleParametersCopyWith<TextRuleParameters> get copyWith =>
      _$TextRuleParametersCopyWithImpl<TextRuleParameters>(
        this as TextRuleParameters,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as TextRuleParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TextRuleParameters &&
            const DeepCollectionEquality().equals(
              other.blocklistMatch,
              _this.blocklistMatch,
            ) &&
            (identical(other.containsUrl, _this.containsUrl) ||
                other.containsUrl == _this.containsUrl) &&
            const DeepCollectionEquality().equals(
              other.harmLabels,
              _this.harmLabels,
            ) &&
            const DeepCollectionEquality().equals(
              other.llmHarmLabels,
              _this.llmHarmLabels,
            ) &&
            (identical(
                  other.semanticFilterMinThreshold,
                  _this.semanticFilterMinThreshold,
                ) ||
                other.semanticFilterMinThreshold ==
                    _this.semanticFilterMinThreshold) &&
            const DeepCollectionEquality().equals(
              other.semanticFilterNames,
              _this.semanticFilterNames,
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
    final _this = this as TextRuleParameters;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.blocklistMatch),
      _this.containsUrl,
      const DeepCollectionEquality().hash(_this.harmLabels),
      const DeepCollectionEquality().hash(_this.llmHarmLabels),
      _this.semanticFilterMinThreshold,
      const DeepCollectionEquality().hash(_this.semanticFilterNames),
      const DeepCollectionEquality().hash(_this.severities),
      _this.severity,
      _this.threshold,
      _this.timeWindow,
    );
  }

  @override
  String toString() {
    final _this = this as TextRuleParameters;
    return 'TextRuleParameters(blocklistMatch: ${_this.blocklistMatch}, containsUrl: ${_this.containsUrl}, harmLabels: ${_this.harmLabels}, llmHarmLabels: ${_this.llmHarmLabels}, semanticFilterMinThreshold: ${_this.semanticFilterMinThreshold}, semanticFilterNames: ${_this.semanticFilterNames}, severities: ${_this.severities}, severity: ${_this.severity}, threshold: ${_this.threshold}, timeWindow: ${_this.timeWindow})';
  }
}

/// @nodoc
abstract mixin class $TextRuleParametersCopyWith<$Res> {
  factory $TextRuleParametersCopyWith(
    TextRuleParameters value,
    $Res Function(TextRuleParameters) _then,
  ) = _$TextRuleParametersCopyWithImpl;
  @useResult
  $Res call({
    List<String>? blocklistMatch,
    bool? containsUrl,
    List<String>? harmLabels,
    Map<String, String>? llmHarmLabels,
    double? semanticFilterMinThreshold,
    List<String>? semanticFilterNames,
    List<String>? severities,
    String? severity,
    int? threshold,
    String? timeWindow,
  });
}

/// @nodoc
class _$TextRuleParametersCopyWithImpl<$Res>
    implements $TextRuleParametersCopyWith<$Res> {
  _$TextRuleParametersCopyWithImpl(this._self, this._then);

  final TextRuleParameters _self;
  final $Res Function(TextRuleParameters) _then;

  /// Create a copy of TextRuleParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? blocklistMatch = freezed,
    Object? containsUrl = freezed,
    Object? harmLabels = freezed,
    Object? llmHarmLabels = freezed,
    Object? semanticFilterMinThreshold = freezed,
    Object? semanticFilterNames = freezed,
    Object? severities = freezed,
    Object? severity = freezed,
    Object? threshold = freezed,
    Object? timeWindow = freezed,
  }) {
    return _then(
      TextRuleParameters(
        blocklistMatch: freezed == blocklistMatch
            ? _self.blocklistMatch
            : blocklistMatch // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        containsUrl: freezed == containsUrl
            ? _self.containsUrl
            : containsUrl // ignore: cast_nullable_to_non_nullable
                  as bool?,
        harmLabels: freezed == harmLabels
            ? _self.harmLabels
            : harmLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        llmHarmLabels: freezed == llmHarmLabels
            ? _self.llmHarmLabels
            : llmHarmLabels // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        semanticFilterMinThreshold: freezed == semanticFilterMinThreshold
            ? _self.semanticFilterMinThreshold
            : semanticFilterMinThreshold // ignore: cast_nullable_to_non_nullable
                  as double?,
        semanticFilterNames: freezed == semanticFilterNames
            ? _self.semanticFilterNames
            : semanticFilterNames // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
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
