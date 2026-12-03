// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'source_interruption.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SourceInterruption {
  /// Create a copy of SourceInterruption
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SourceInterruptionCopyWith<SourceInterruption> get copyWith =>
      _$SourceInterruptionCopyWithImpl<SourceInterruption>(
        this as SourceInterruption,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as SourceInterruption;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SourceInterruption &&
            (identical(other.atOffsetMin, _this.atOffsetMin) ||
                other.atOffsetMin == _this.atOffsetMin) &&
            (identical(other.deadAirS, _this.deadAirS) ||
                other.deadAirS == _this.deadAirS) &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.seamless, _this.seamless) ||
                other.seamless == _this.seamless));
  }

  @override
  int get hashCode {
    final _this = this as SourceInterruption;
    return Object.hash(
      runtimeType,
      _this.atOffsetMin,
      _this.deadAirS,
      _this.kind,
      _this.seamless,
    );
  }

  @override
  String toString() {
    final _this = this as SourceInterruption;
    return 'SourceInterruption(atOffsetMin: ${_this.atOffsetMin}, deadAirS: ${_this.deadAirS}, kind: ${_this.kind}, seamless: ${_this.seamless})';
  }
}

/// @nodoc
abstract mixin class $SourceInterruptionCopyWith<$Res> {
  factory $SourceInterruptionCopyWith(
    SourceInterruption value,
    $Res Function(SourceInterruption) _then,
  ) = _$SourceInterruptionCopyWithImpl;
  @useResult
  $Res call({double atOffsetMin, int deadAirS, String kind, bool? seamless});
}

/// @nodoc
class _$SourceInterruptionCopyWithImpl<$Res>
    implements $SourceInterruptionCopyWith<$Res> {
  _$SourceInterruptionCopyWithImpl(this._self, this._then);

  final SourceInterruption _self;
  final $Res Function(SourceInterruption) _then;

  /// Create a copy of SourceInterruption
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? atOffsetMin = null,
    Object? deadAirS = null,
    Object? kind = null,
    Object? seamless = freezed,
  }) {
    return _then(
      SourceInterruption(
        atOffsetMin: null == atOffsetMin
            ? _self.atOffsetMin
            : atOffsetMin // ignore: cast_nullable_to_non_nullable
                  as double,
        deadAirS: null == deadAirS
            ? _self.deadAirS
            : deadAirS // ignore: cast_nullable_to_non_nullable
                  as int,
        kind: null == kind
            ? _self.kind
            : kind // ignore: cast_nullable_to_non_nullable
                  as String,
        seamless: freezed == seamless
            ? _self.seamless
            : seamless // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
