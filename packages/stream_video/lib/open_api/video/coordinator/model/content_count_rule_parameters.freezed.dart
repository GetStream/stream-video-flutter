// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_count_rule_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContentCountRuleParameters {
  /// Create a copy of ContentCountRuleParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ContentCountRuleParametersCopyWith<ContentCountRuleParameters>
  get copyWith =>
      _$ContentCountRuleParametersCopyWithImpl<ContentCountRuleParameters>(
        this as ContentCountRuleParameters,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ContentCountRuleParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ContentCountRuleParameters &&
            (identical(other.threshold, _this.threshold) ||
                other.threshold == _this.threshold) &&
            (identical(other.timeWindow, _this.timeWindow) ||
                other.timeWindow == _this.timeWindow));
  }

  @override
  int get hashCode {
    final _this = this as ContentCountRuleParameters;
    return Object.hash(runtimeType, _this.threshold, _this.timeWindow);
  }

  @override
  String toString() {
    final _this = this as ContentCountRuleParameters;
    return 'ContentCountRuleParameters(threshold: ${_this.threshold}, timeWindow: ${_this.timeWindow})';
  }
}

/// @nodoc
abstract mixin class $ContentCountRuleParametersCopyWith<$Res> {
  factory $ContentCountRuleParametersCopyWith(
    ContentCountRuleParameters value,
    $Res Function(ContentCountRuleParameters) _then,
  ) = _$ContentCountRuleParametersCopyWithImpl;
  @useResult
  $Res call({int? threshold, String? timeWindow});
}

/// @nodoc
class _$ContentCountRuleParametersCopyWithImpl<$Res>
    implements $ContentCountRuleParametersCopyWith<$Res> {
  _$ContentCountRuleParametersCopyWithImpl(this._self, this._then);

  final ContentCountRuleParameters _self;
  final $Res Function(ContentCountRuleParameters) _then;

  /// Create a copy of ContentCountRuleParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? threshold = freezed, Object? timeWindow = freezed}) {
    return _then(
      ContentCountRuleParameters(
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
