// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'score_bands.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScoreBands {
  /// Create a copy of ScoreBands
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ScoreBandsCopyWith<ScoreBands> get copyWith =>
      _$ScoreBandsCopyWithImpl<ScoreBands>(this as ScoreBands, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ScoreBands;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ScoreBands &&
            (identical(other.good, _this.good) || other.good == _this.good) &&
            (identical(other.ok, _this.ok) || other.ok == _this.ok) &&
            (identical(other.poor, _this.poor) || other.poor == _this.poor));
  }

  @override
  int get hashCode {
    final _this = this as ScoreBands;
    return Object.hash(runtimeType, _this.good, _this.ok, _this.poor);
  }

  @override
  String toString() {
    final _this = this as ScoreBands;
    return 'ScoreBands(good: ${_this.good}, ok: ${_this.ok}, poor: ${_this.poor})';
  }
}

/// @nodoc
abstract mixin class $ScoreBandsCopyWith<$Res> {
  factory $ScoreBandsCopyWith(
    ScoreBands value,
    $Res Function(ScoreBands) _then,
  ) = _$ScoreBandsCopyWithImpl;
  @useResult
  $Res call({double? good, double? ok, double? poor});
}

/// @nodoc
class _$ScoreBandsCopyWithImpl<$Res> implements $ScoreBandsCopyWith<$Res> {
  _$ScoreBandsCopyWithImpl(this._self, this._then);

  final ScoreBands _self;
  final $Res Function(ScoreBands) _then;

  /// Create a copy of ScoreBands
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? good = freezed,
    Object? ok = freezed,
    Object? poor = freezed,
  }) {
    return _then(
      ScoreBands(
        good: freezed == good
            ? _self.good
            : good // ignore: cast_nullable_to_non_nullable
                  as double?,
        ok: freezed == ok
            ? _self.ok
            : ok // ignore: cast_nullable_to_non_nullable
                  as double?,
        poor: freezed == poor
            ? _self.poor
            : poor // ignore: cast_nullable_to_non_nullable
                  as double?,
      ),
    );
  }
}
