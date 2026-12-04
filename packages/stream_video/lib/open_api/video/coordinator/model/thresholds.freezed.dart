// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'thresholds.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Thresholds {
  /// Create a copy of Thresholds
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ThresholdsCopyWith<Thresholds> get copyWith =>
      _$ThresholdsCopyWithImpl<Thresholds>(this as Thresholds, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Thresholds;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Thresholds &&
            (identical(other.explicit, _this.explicit) ||
                other.explicit == _this.explicit) &&
            (identical(other.spam, _this.spam) || other.spam == _this.spam) &&
            (identical(other.toxic, _this.toxic) ||
                other.toxic == _this.toxic));
  }

  @override
  int get hashCode {
    final _this = this as Thresholds;
    return Object.hash(runtimeType, _this.explicit, _this.spam, _this.toxic);
  }

  @override
  String toString() {
    final _this = this as Thresholds;
    return 'Thresholds(explicit: ${_this.explicit}, spam: ${_this.spam}, toxic: ${_this.toxic})';
  }
}

/// @nodoc
abstract mixin class $ThresholdsCopyWith<$Res> {
  factory $ThresholdsCopyWith(
    Thresholds value,
    $Res Function(Thresholds) _then,
  ) = _$ThresholdsCopyWithImpl;
  @useResult
  $Res call({
    LabelThresholds? explicit,
    LabelThresholds? spam,
    LabelThresholds? toxic,
  });
}

/// @nodoc
class _$ThresholdsCopyWithImpl<$Res> implements $ThresholdsCopyWith<$Res> {
  _$ThresholdsCopyWithImpl(this._self, this._then);

  final Thresholds _self;
  final $Res Function(Thresholds) _then;

  /// Create a copy of Thresholds
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? explicit = freezed,
    Object? spam = freezed,
    Object? toxic = freezed,
  }) {
    return _then(
      Thresholds(
        explicit: freezed == explicit
            ? _self.explicit
            : explicit // ignore: cast_nullable_to_non_nullable
                  as LabelThresholds?,
        spam: freezed == spam
            ? _self.spam
            : spam // ignore: cast_nullable_to_non_nullable
                  as LabelThresholds?,
        toxic: freezed == toxic
            ? _self.toxic
            : toxic // ignore: cast_nullable_to_non_nullable
                  as LabelThresholds?,
      ),
    );
  }
}
