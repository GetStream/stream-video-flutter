// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'aws_rekognition_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AWSRekognitionRule {
  /// Create a copy of AWSRekognitionRule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AWSRekognitionRuleCopyWith<AWSRekognitionRule> get copyWith =>
      _$AWSRekognitionRuleCopyWithImpl<AWSRekognitionRule>(
        this as AWSRekognitionRule,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AWSRekognitionRule;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AWSRekognitionRule &&
            (identical(other.action, _this.action) ||
                other.action == _this.action) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
            (identical(other.minConfidence, _this.minConfidence) ||
                other.minConfidence == _this.minConfidence) &&
            const DeepCollectionEquality().equals(
              other.subclassifications,
              _this.subclassifications,
            ));
  }

  @override
  int get hashCode {
    final _this = this as AWSRekognitionRule;
    return Object.hash(
      runtimeType,
      _this.action,
      _this.label,
      _this.minConfidence,
      const DeepCollectionEquality().hash(_this.subclassifications),
    );
  }

  @override
  String toString() {
    final _this = this as AWSRekognitionRule;
    return 'AWSRekognitionRule(action: ${_this.action}, label: ${_this.label}, minConfidence: ${_this.minConfidence}, subclassifications: ${_this.subclassifications})';
  }
}

/// @nodoc
abstract mixin class $AWSRekognitionRuleCopyWith<$Res> {
  factory $AWSRekognitionRuleCopyWith(
    AWSRekognitionRule value,
    $Res Function(AWSRekognitionRule) _then,
  ) = _$AWSRekognitionRuleCopyWithImpl;
  @useResult
  $Res call({
    ModerationAction action,
    String label,
    double minConfidence,
    Map<String, Object?>? subclassifications,
  });
}

/// @nodoc
class _$AWSRekognitionRuleCopyWithImpl<$Res>
    implements $AWSRekognitionRuleCopyWith<$Res> {
  _$AWSRekognitionRuleCopyWithImpl(this._self, this._then);

  final AWSRekognitionRule _self;
  final $Res Function(AWSRekognitionRule) _then;

  /// Create a copy of AWSRekognitionRule
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? action = null,
    Object? label = null,
    Object? minConfidence = null,
    Object? subclassifications = freezed,
  }) {
    return _then(
      AWSRekognitionRule(
        action: null == action
            ? _self.action
            : action // ignore: cast_nullable_to_non_nullable
                  as ModerationAction,
        label: null == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        minConfidence: null == minConfidence
            ? _self.minConfidence
            : minConfidence // ignore: cast_nullable_to_non_nullable
                  as double,
        subclassifications: freezed == subclassifications
            ? _self.subclassifications
            : subclassifications // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
      ),
    );
  }
}
