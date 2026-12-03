// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_role_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserRoleParameters {
  /// Create a copy of UserRoleParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserRoleParametersCopyWith<UserRoleParameters> get copyWith =>
      _$UserRoleParametersCopyWithImpl<UserRoleParameters>(
        this as UserRoleParameters,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserRoleParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserRoleParameters &&
            (identical(other.operator, _this.operator) ||
                other.operator == _this.operator) &&
            (identical(other.role, _this.role) || other.role == _this.role));
  }

  @override
  int get hashCode {
    final _this = this as UserRoleParameters;
    return Object.hash(runtimeType, _this.operator, _this.role);
  }

  @override
  String toString() {
    final _this = this as UserRoleParameters;
    return 'UserRoleParameters(operator: ${_this.operator}, role: ${_this.role})';
  }
}

/// @nodoc
abstract mixin class $UserRoleParametersCopyWith<$Res> {
  factory $UserRoleParametersCopyWith(
    UserRoleParameters value,
    $Res Function(UserRoleParameters) _then,
  ) = _$UserRoleParametersCopyWithImpl;
  @useResult
  $Res call({String? operator, String? role});
}

/// @nodoc
class _$UserRoleParametersCopyWithImpl<$Res>
    implements $UserRoleParametersCopyWith<$Res> {
  _$UserRoleParametersCopyWithImpl(this._self, this._then);

  final UserRoleParameters _self;
  final $Res Function(UserRoleParameters) _then;

  /// Create a copy of UserRoleParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? operator = freezed, Object? role = freezed}) {
    return _then(
      UserRoleParameters(
        operator: freezed == operator
            ? _self.operator
            : operator // ignore: cast_nullable_to_non_nullable
                  as String?,
        role: freezed == role
            ? _self.role
            : role // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
