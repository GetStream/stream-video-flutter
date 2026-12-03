// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ocr_content_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OCRContentParameters {
  /// Create a copy of OCRContentParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $OCRContentParametersCopyWith<OCRContentParameters> get copyWith =>
      _$OCRContentParametersCopyWithImpl<OCRContentParameters>(
        this as OCRContentParameters,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as OCRContentParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is OCRContentParameters &&
            const DeepCollectionEquality().equals(
              other.harmLabels,
              _this.harmLabels,
            ) &&
            (identical(other.labelOperator, _this.labelOperator) ||
                other.labelOperator == _this.labelOperator) &&
            const DeepCollectionEquality().equals(
              other.severities,
              _this.severities,
            ) &&
            (identical(other.severity, _this.severity) ||
                other.severity == _this.severity));
  }

  @override
  int get hashCode {
    final _this = this as OCRContentParameters;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.harmLabels),
      _this.labelOperator,
      const DeepCollectionEquality().hash(_this.severities),
      _this.severity,
    );
  }

  @override
  String toString() {
    final _this = this as OCRContentParameters;
    return 'OCRContentParameters(harmLabels: ${_this.harmLabels}, labelOperator: ${_this.labelOperator}, severities: ${_this.severities}, severity: ${_this.severity})';
  }
}

/// @nodoc
abstract mixin class $OCRContentParametersCopyWith<$Res> {
  factory $OCRContentParametersCopyWith(
    OCRContentParameters value,
    $Res Function(OCRContentParameters) _then,
  ) = _$OCRContentParametersCopyWithImpl;
  @useResult
  $Res call({
    List<String>? harmLabels,
    String? labelOperator,
    List<String>? severities,
    String? severity,
  });
}

/// @nodoc
class _$OCRContentParametersCopyWithImpl<$Res>
    implements $OCRContentParametersCopyWith<$Res> {
  _$OCRContentParametersCopyWithImpl(this._self, this._then);

  final OCRContentParameters _self;
  final $Res Function(OCRContentParameters) _then;

  /// Create a copy of OCRContentParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? harmLabels = freezed,
    Object? labelOperator = freezed,
    Object? severities = freezed,
    Object? severity = freezed,
  }) {
    return _then(
      OCRContentParameters(
        harmLabels: freezed == harmLabels
            ? _self.harmLabels
            : harmLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        labelOperator: freezed == labelOperator
            ? _self.labelOperator
            : labelOperator // ignore: cast_nullable_to_non_nullable
                  as String?,
        severities: freezed == severities
            ? _self.severities
            : severities // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        severity: freezed == severity
            ? _self.severity
            : severity // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
