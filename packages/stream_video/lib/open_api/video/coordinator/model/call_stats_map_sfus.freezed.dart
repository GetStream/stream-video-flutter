// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_stats_map_sfus.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStatsMapSFUs {
  /// Create a copy of CallStatsMapSFUs
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallStatsMapSFUsCopyWith<CallStatsMapSFUs> get copyWith =>
      _$CallStatsMapSFUsCopyWithImpl<CallStatsMapSFUs>(
        this as CallStatsMapSFUs,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallStatsMapSFUs;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStatsMapSFUs &&
            const DeepCollectionEquality().equals(
              other.locations,
              _this.locations,
            ));
  }

  @override
  int get hashCode {
    final _this = this as CallStatsMapSFUs;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.locations),
    );
  }

  @override
  String toString() {
    final _this = this as CallStatsMapSFUs;
    return 'CallStatsMapSFUs(locations: ${_this.locations})';
  }
}

/// @nodoc
abstract mixin class $CallStatsMapSFUsCopyWith<$Res> {
  factory $CallStatsMapSFUsCopyWith(
    CallStatsMapSFUs value,
    $Res Function(CallStatsMapSFUs) _then,
  ) = _$CallStatsMapSFUsCopyWithImpl;
  @useResult
  $Res call({List<SFULocationResponse> locations});
}

/// @nodoc
class _$CallStatsMapSFUsCopyWithImpl<$Res>
    implements $CallStatsMapSFUsCopyWith<$Res> {
  _$CallStatsMapSFUsCopyWithImpl(this._self, this._then);

  final CallStatsMapSFUs _self;
  final $Res Function(CallStatsMapSFUs) _then;

  /// Create a copy of CallStatsMapSFUs
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? locations = null}) {
    return _then(
      CallStatsMapSFUs(
        locations: null == locations
            ? _self.locations
            : locations // ignore: cast_nullable_to_non_nullable
                  as List<SFULocationResponse>,
      ),
    );
  }
}
