// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'image_rule_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ImageRuleParameters {
  /// Create a copy of ImageRuleParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ImageRuleParametersCopyWith<ImageRuleParameters> get copyWith =>
      _$ImageRuleParametersCopyWithImpl<ImageRuleParameters>(
        this as ImageRuleParameters,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ImageRuleParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ImageRuleParameters &&
            const DeepCollectionEquality().equals(
              other.harmLabels,
              _this.harmLabels,
            ) &&
            (identical(other.minConfidence, _this.minConfidence) ||
                other.minConfidence == _this.minConfidence) &&
            (identical(other.threshold, _this.threshold) ||
                other.threshold == _this.threshold) &&
            (identical(other.timeWindow, _this.timeWindow) ||
                other.timeWindow == _this.timeWindow));
  }

  @override
  int get hashCode {
    final _this = this as ImageRuleParameters;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.harmLabels),
      _this.minConfidence,
      _this.threshold,
      _this.timeWindow,
    );
  }

  @override
  String toString() {
    final _this = this as ImageRuleParameters;
    return 'ImageRuleParameters(harmLabels: ${_this.harmLabels}, minConfidence: ${_this.minConfidence}, threshold: ${_this.threshold}, timeWindow: ${_this.timeWindow})';
  }
}

/// @nodoc
abstract mixin class $ImageRuleParametersCopyWith<$Res> {
  factory $ImageRuleParametersCopyWith(
    ImageRuleParameters value,
    $Res Function(ImageRuleParameters) _then,
  ) = _$ImageRuleParametersCopyWithImpl;
  @useResult
  $Res call({
    List<String>? harmLabels,
    double? minConfidence,
    int? threshold,
    String? timeWindow,
  });
}

/// @nodoc
class _$ImageRuleParametersCopyWithImpl<$Res>
    implements $ImageRuleParametersCopyWith<$Res> {
  _$ImageRuleParametersCopyWithImpl(this._self, this._then);

  final ImageRuleParameters _self;
  final $Res Function(ImageRuleParameters) _then;

  /// Create a copy of ImageRuleParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? harmLabels = freezed,
    Object? minConfidence = freezed,
    Object? threshold = freezed,
    Object? timeWindow = freezed,
  }) {
    return _then(
      ImageRuleParameters(
        harmLabels: freezed == harmLabels
            ? _self.harmLabels
            : harmLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        minConfidence: freezed == minConfidence
            ? _self.minConfidence
            : minConfidence // ignore: cast_nullable_to_non_nullable
                  as double?,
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
