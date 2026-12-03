// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_custom_property_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallCustomPropertyParameters {
  /// Create a copy of CallCustomPropertyParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallCustomPropertyParametersCopyWith<CallCustomPropertyParameters>
  get copyWith =>
      _$CallCustomPropertyParametersCopyWithImpl<CallCustomPropertyParameters>(
        this as CallCustomPropertyParameters,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallCustomPropertyParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallCustomPropertyParameters &&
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
    final _this = this as CallCustomPropertyParameters;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.expectedValue),
      _this.operator,
      _this.propertyKey,
    );
  }

  @override
  String toString() {
    final _this = this as CallCustomPropertyParameters;
    return 'CallCustomPropertyParameters(expectedValue: ${_this.expectedValue}, operator: ${_this.operator}, propertyKey: ${_this.propertyKey})';
  }
}

/// @nodoc
abstract mixin class $CallCustomPropertyParametersCopyWith<$Res> {
  factory $CallCustomPropertyParametersCopyWith(
    CallCustomPropertyParameters value,
    $Res Function(CallCustomPropertyParameters) _then,
  ) = _$CallCustomPropertyParametersCopyWithImpl;
  @useResult
  $Res call({Object? expectedValue, String? operator, String? propertyKey});
}

/// @nodoc
class _$CallCustomPropertyParametersCopyWithImpl<$Res>
    implements $CallCustomPropertyParametersCopyWith<$Res> {
  _$CallCustomPropertyParametersCopyWithImpl(this._self, this._then);

  final CallCustomPropertyParameters _self;
  final $Res Function(CallCustomPropertyParameters) _then;

  /// Create a copy of CallCustomPropertyParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? expectedValue = freezed,
    Object? operator = freezed,
    Object? propertyKey = freezed,
  }) {
    return _then(
      CallCustomPropertyParameters(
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
