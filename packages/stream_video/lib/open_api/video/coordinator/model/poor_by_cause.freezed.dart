// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'poor_by_cause.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PoorByCause {
  /// Create a copy of PoorByCause
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PoorByCauseCopyWith<PoorByCause> get copyWith =>
      _$PoorByCauseCopyWithImpl<PoorByCause>(this as PoorByCause, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as PoorByCause;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PoorByCause &&
            (identical(other.delivery, _this.delivery) ||
                other.delivery == _this.delivery) &&
            (identical(other.edge, _this.edge) || other.edge == _this.edge) &&
            (identical(other.isolatedLocal, _this.isolatedLocal) ||
                other.isolatedLocal == _this.isolatedLocal) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.unattributed, _this.unattributed) ||
                other.unattributed == _this.unattributed));
  }

  @override
  int get hashCode {
    final _this = this as PoorByCause;
    return Object.hash(
      runtimeType,
      _this.delivery,
      _this.edge,
      _this.isolatedLocal,
      _this.source,
      _this.unattributed,
    );
  }

  @override
  String toString() {
    final _this = this as PoorByCause;
    return 'PoorByCause(delivery: ${_this.delivery}, edge: ${_this.edge}, isolatedLocal: ${_this.isolatedLocal}, source: ${_this.source}, unattributed: ${_this.unattributed})';
  }
}

/// @nodoc
abstract mixin class $PoorByCauseCopyWith<$Res> {
  factory $PoorByCauseCopyWith(
    PoorByCause value,
    $Res Function(PoorByCause) _then,
  ) = _$PoorByCauseCopyWithImpl;
  @useResult
  $Res call({
    int delivery,
    int edge,
    int isolatedLocal,
    int source,
    int unattributed,
  });
}

/// @nodoc
class _$PoorByCauseCopyWithImpl<$Res> implements $PoorByCauseCopyWith<$Res> {
  _$PoorByCauseCopyWithImpl(this._self, this._then);

  final PoorByCause _self;
  final $Res Function(PoorByCause) _then;

  /// Create a copy of PoorByCause
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? delivery = null,
    Object? edge = null,
    Object? isolatedLocal = null,
    Object? source = null,
    Object? unattributed = null,
  }) {
    return _then(
      PoorByCause(
        delivery: null == delivery
            ? _self.delivery
            : delivery // ignore: cast_nullable_to_non_nullable
                  as int,
        edge: null == edge
            ? _self.edge
            : edge // ignore: cast_nullable_to_non_nullable
                  as int,
        isolatedLocal: null == isolatedLocal
            ? _self.isolatedLocal
            : isolatedLocal // ignore: cast_nullable_to_non_nullable
                  as int,
        source: null == source
            ? _self.source
            : source // ignore: cast_nullable_to_non_nullable
                  as int,
        unattributed: null == unattributed
            ? _self.unattributed
            : unattributed // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
