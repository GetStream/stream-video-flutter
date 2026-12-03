// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bound.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Bound {
  /// Create a copy of Bound
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BoundCopyWith<Bound> get copyWith =>
      _$BoundCopyWithImpl<Bound>(this as Bound, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Bound;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Bound &&
            (identical(other.inclusive, _this.inclusive) ||
                other.inclusive == _this.inclusive) &&
            (identical(other.value, _this.value) ||
                other.value == _this.value));
  }

  @override
  int get hashCode {
    final _this = this as Bound;
    return Object.hash(runtimeType, _this.inclusive, _this.value);
  }

  @override
  String toString() {
    final _this = this as Bound;
    return 'Bound(inclusive: ${_this.inclusive}, value: ${_this.value})';
  }
}

/// @nodoc
abstract mixin class $BoundCopyWith<$Res> {
  factory $BoundCopyWith(Bound value, $Res Function(Bound) _then) =
      _$BoundCopyWithImpl;
  @useResult
  $Res call({bool inclusive, double value});
}

/// @nodoc
class _$BoundCopyWithImpl<$Res> implements $BoundCopyWith<$Res> {
  _$BoundCopyWithImpl(this._self, this._then);

  final Bound _self;
  final $Res Function(Bound) _then;

  /// Create a copy of Bound
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? inclusive = null, Object? value = null}) {
    return _then(
      Bound(
        inclusive: null == inclusive
            ? _self.inclusive
            : inclusive // ignore: cast_nullable_to_non_nullable
                  as bool,
        value: null == value
            ? _self.value
            : value // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}
