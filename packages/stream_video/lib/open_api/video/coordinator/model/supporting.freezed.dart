// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supporting.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Supporting {
  /// Create a copy of Supporting
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SupportingCopyWith<Supporting> get copyWith =>
      _$SupportingCopyWithImpl<Supporting>(this as Supporting, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Supporting;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Supporting &&
            const DeepCollectionEquality().equals(
              other.deliveryIncidentWindows,
              _this.deliveryIncidentWindows,
            ) &&
            const DeepCollectionEquality().equals(
              other.edgeOutlierZones,
              _this.edgeOutlierZones,
            ) &&
            const DeepCollectionEquality().equals(
              other.sourceDropWindows,
              _this.sourceDropWindows,
            ));
  }

  @override
  int get hashCode {
    final _this = this as Supporting;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.deliveryIncidentWindows),
      const DeepCollectionEquality().hash(_this.edgeOutlierZones),
      const DeepCollectionEquality().hash(_this.sourceDropWindows),
    );
  }

  @override
  String toString() {
    final _this = this as Supporting;
    return 'Supporting(deliveryIncidentWindows: ${_this.deliveryIncidentWindows}, edgeOutlierZones: ${_this.edgeOutlierZones}, sourceDropWindows: ${_this.sourceDropWindows})';
  }
}

/// @nodoc
abstract mixin class $SupportingCopyWith<$Res> {
  factory $SupportingCopyWith(
    Supporting value,
    $Res Function(Supporting) _then,
  ) = _$SupportingCopyWithImpl;
  @useResult
  $Res call({
    List<Incident> deliveryIncidentWindows,
    List<String> edgeOutlierZones,
    List<TimeWindow> sourceDropWindows,
  });
}

/// @nodoc
class _$SupportingCopyWithImpl<$Res> implements $SupportingCopyWith<$Res> {
  _$SupportingCopyWithImpl(this._self, this._then);

  final Supporting _self;
  final $Res Function(Supporting) _then;

  /// Create a copy of Supporting
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? deliveryIncidentWindows = null,
    Object? edgeOutlierZones = null,
    Object? sourceDropWindows = null,
  }) {
    return _then(
      Supporting(
        deliveryIncidentWindows: null == deliveryIncidentWindows
            ? _self.deliveryIncidentWindows
            : deliveryIncidentWindows // ignore: cast_nullable_to_non_nullable
                  as List<Incident>,
        edgeOutlierZones: null == edgeOutlierZones
            ? _self.edgeOutlierZones
            : edgeOutlierZones // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        sourceDropWindows: null == sourceDropWindows
            ? _self.sourceDropWindows
            : sourceDropWindows // ignore: cast_nullable_to_non_nullable
                  as List<TimeWindow>,
      ),
    );
  }
}
