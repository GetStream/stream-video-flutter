// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_violation_count_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallViolationCountParameters {
  /// Create a copy of CallViolationCountParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallViolationCountParametersCopyWith<CallViolationCountParameters>
  get copyWith =>
      _$CallViolationCountParametersCopyWithImpl<CallViolationCountParameters>(
        this as CallViolationCountParameters,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallViolationCountParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallViolationCountParameters &&
            (identical(other.threshold, _this.threshold) ||
                other.threshold == _this.threshold) &&
            (identical(other.timeWindow, _this.timeWindow) ||
                other.timeWindow == _this.timeWindow));
  }

  @override
  int get hashCode {
    final _this = this as CallViolationCountParameters;
    return Object.hash(runtimeType, _this.threshold, _this.timeWindow);
  }

  @override
  String toString() {
    final _this = this as CallViolationCountParameters;
    return 'CallViolationCountParameters(threshold: ${_this.threshold}, timeWindow: ${_this.timeWindow})';
  }
}

/// @nodoc
abstract mixin class $CallViolationCountParametersCopyWith<$Res> {
  factory $CallViolationCountParametersCopyWith(
    CallViolationCountParameters value,
    $Res Function(CallViolationCountParameters) _then,
  ) = _$CallViolationCountParametersCopyWithImpl;
  @useResult
  $Res call({int? threshold, String? timeWindow});
}

/// @nodoc
class _$CallViolationCountParametersCopyWithImpl<$Res>
    implements $CallViolationCountParametersCopyWith<$Res> {
  _$CallViolationCountParametersCopyWithImpl(this._self, this._then);

  final CallViolationCountParameters _self;
  final $Res Function(CallViolationCountParameters) _then;

  /// Create a copy of CallViolationCountParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? threshold = freezed, Object? timeWindow = freezed}) {
    return _then(
      CallViolationCountParameters(
        threshold: freezed == threshold
            ? _self.threshold
            : threshold // ignore: cast_nullable_to_non_nullable
                  as int?,
        timeWindow: freezed == timeWindow
            ? _self.timeWindow
            : timeWindow // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
