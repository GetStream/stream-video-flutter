// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'poor_tail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PoorTail {
  /// Create a copy of PoorTail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PoorTailCopyWith<PoorTail> get copyWith =>
      _$PoorTailCopyWithImpl<PoorTail>(this as PoorTail, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as PoorTail;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PoorTail &&
            (identical(other.healthyPct, _this.healthyPct) ||
                other.healthyPct == _this.healthyPct) &&
            (identical(other.healthyViewers, _this.healthyViewers) ||
                other.healthyViewers == _this.healthyViewers) &&
            (identical(other.note, _this.note) || other.note == _this.note) &&
            (identical(other.poorByCause, _this.poorByCause) ||
                other.poorByCause == _this.poorByCause) &&
            (identical(other.poorTotal, _this.poorTotal) ||
                other.poorTotal == _this.poorTotal) &&
            (identical(other.supporting, _this.supporting) ||
                other.supporting == _this.supporting));
  }

  @override
  int get hashCode {
    final _this = this as PoorTail;
    return Object.hash(
      runtimeType,
      _this.healthyPct,
      _this.healthyViewers,
      _this.note,
      _this.poorByCause,
      _this.poorTotal,
      _this.supporting,
    );
  }

  @override
  String toString() {
    final _this = this as PoorTail;
    return 'PoorTail(healthyPct: ${_this.healthyPct}, healthyViewers: ${_this.healthyViewers}, note: ${_this.note}, poorByCause: ${_this.poorByCause}, poorTotal: ${_this.poorTotal}, supporting: ${_this.supporting})';
  }
}

/// @nodoc
abstract mixin class $PoorTailCopyWith<$Res> {
  factory $PoorTailCopyWith(PoorTail value, $Res Function(PoorTail) _then) =
      _$PoorTailCopyWithImpl;
  @useResult
  $Res call({
    double? healthyPct,
    int healthyViewers,
    String note,
    PoorByCause poorByCause,
    int poorTotal,
    Supporting supporting,
  });
}

/// @nodoc
class _$PoorTailCopyWithImpl<$Res> implements $PoorTailCopyWith<$Res> {
  _$PoorTailCopyWithImpl(this._self, this._then);

  final PoorTail _self;
  final $Res Function(PoorTail) _then;

  /// Create a copy of PoorTail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? healthyPct = freezed,
    Object? healthyViewers = null,
    Object? note = null,
    Object? poorByCause = null,
    Object? poorTotal = null,
    Object? supporting = null,
  }) {
    return _then(
      PoorTail(
        healthyPct: freezed == healthyPct
            ? _self.healthyPct
            : healthyPct // ignore: cast_nullable_to_non_nullable
                  as double?,
        healthyViewers: null == healthyViewers
            ? _self.healthyViewers
            : healthyViewers // ignore: cast_nullable_to_non_nullable
                  as int,
        note: null == note
            ? _self.note
            : note // ignore: cast_nullable_to_non_nullable
                  as String,
        poorByCause: null == poorByCause
            ? _self.poorByCause
            : poorByCause // ignore: cast_nullable_to_non_nullable
                  as PoorByCause,
        poorTotal: null == poorTotal
            ? _self.poorTotal
            : poorTotal // ignore: cast_nullable_to_non_nullable
                  as int,
        supporting: null == supporting
            ? _self.supporting
            : supporting // ignore: cast_nullable_to_non_nullable
                  as Supporting,
      ),
    );
  }
}
