// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metric_descriptor.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MetricDescriptor {
  /// Create a copy of MetricDescriptor
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MetricDescriptorCopyWith<MetricDescriptor> get copyWith =>
      _$MetricDescriptorCopyWithImpl<MetricDescriptor>(
        this as MetricDescriptor,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as MetricDescriptor;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MetricDescriptor &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
            (identical(other.unit, _this.unit) || other.unit == _this.unit));
  }

  @override
  int get hashCode {
    final _this = this as MetricDescriptor;
    return Object.hash(runtimeType, _this.description, _this.label, _this.unit);
  }

  @override
  String toString() {
    final _this = this as MetricDescriptor;
    return 'MetricDescriptor(description: ${_this.description}, label: ${_this.label}, unit: ${_this.unit})';
  }
}

/// @nodoc
abstract mixin class $MetricDescriptorCopyWith<$Res> {
  factory $MetricDescriptorCopyWith(
    MetricDescriptor value,
    $Res Function(MetricDescriptor) _then,
  ) = _$MetricDescriptorCopyWithImpl;
  @useResult
  $Res call({String? description, String label, String? unit});
}

/// @nodoc
class _$MetricDescriptorCopyWithImpl<$Res>
    implements $MetricDescriptorCopyWith<$Res> {
  _$MetricDescriptorCopyWithImpl(this._self, this._then);

  final MetricDescriptor _self;
  final $Res Function(MetricDescriptor) _then;

  /// Create a copy of MetricDescriptor
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? description = freezed,
    Object? label = null,
    Object? unit = freezed,
  }) {
    return _then(
      MetricDescriptor(
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        label: null == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        unit: freezed == unit
            ? _self.unit
            : unit // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
