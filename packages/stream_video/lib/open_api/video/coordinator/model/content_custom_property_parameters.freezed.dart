// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_custom_property_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContentCustomPropertyParameters {
  /// Create a copy of ContentCustomPropertyParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ContentCustomPropertyParametersCopyWith<ContentCustomPropertyParameters>
  get copyWith =>
      _$ContentCustomPropertyParametersCopyWithImpl<
        ContentCustomPropertyParameters
      >(this as ContentCustomPropertyParameters, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ContentCustomPropertyParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ContentCustomPropertyParameters &&
            const DeepCollectionEquality().equals(
              other.expectedValue,
              _this.expectedValue,
            ) &&
            (identical(other.operator, _this.operator) ||
                other.operator == _this.operator) &&
            (identical(other.propertyKey, _this.propertyKey) ||
                other.propertyKey == _this.propertyKey));
  }

  @override
  int get hashCode {
    final _this = this as ContentCustomPropertyParameters;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.expectedValue),
      _this.operator,
      _this.propertyKey,
    );
  }

  @override
  String toString() {
    final _this = this as ContentCustomPropertyParameters;
    return 'ContentCustomPropertyParameters(expectedValue: ${_this.expectedValue}, operator: ${_this.operator}, propertyKey: ${_this.propertyKey})';
  }
}

/// @nodoc
abstract mixin class $ContentCustomPropertyParametersCopyWith<$Res> {
  factory $ContentCustomPropertyParametersCopyWith(
    ContentCustomPropertyParameters value,
    $Res Function(ContentCustomPropertyParameters) _then,
  ) = _$ContentCustomPropertyParametersCopyWithImpl;
  @useResult
  $Res call({Object? expectedValue, String? operator, String? propertyKey});
}

/// @nodoc
class _$ContentCustomPropertyParametersCopyWithImpl<$Res>
    implements $ContentCustomPropertyParametersCopyWith<$Res> {
  _$ContentCustomPropertyParametersCopyWithImpl(this._self, this._then);

  final ContentCustomPropertyParameters _self;
  final $Res Function(ContentCustomPropertyParameters) _then;

  /// Create a copy of ContentCustomPropertyParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? expectedValue = freezed,
    Object? operator = freezed,
    Object? propertyKey = freezed,
  }) {
    return _then(
      ContentCustomPropertyParameters(
        expectedValue: freezed == expectedValue
            ? _self.expectedValue
            : expectedValue,
        operator: freezed == operator
            ? _self.operator
            : operator // ignore: cast_nullable_to_non_nullable
                  as String?,
        propertyKey: freezed == propertyKey
            ? _self.propertyKey
            : propertyKey // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
