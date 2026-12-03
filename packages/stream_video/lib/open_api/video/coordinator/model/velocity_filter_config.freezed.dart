// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'velocity_filter_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VelocityFilterConfig {
  /// Create a copy of VelocityFilterConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VelocityFilterConfigCopyWith<VelocityFilterConfig> get copyWith =>
      _$VelocityFilterConfigCopyWithImpl<VelocityFilterConfig>(
        this as VelocityFilterConfig,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as VelocityFilterConfig;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VelocityFilterConfig &&
            (identical(other.advancedFilters, _this.advancedFilters) ||
                other.advancedFilters == _this.advancedFilters) &&
            (identical(other.async, _this.async) ||
                other.async == _this.async) &&
            (identical(other.cascadingActions, _this.cascadingActions) ||
                other.cascadingActions == _this.cascadingActions) &&
            (identical(other.cidsPerUser, _this.cidsPerUser) ||
                other.cidsPerUser == _this.cidsPerUser) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            (identical(other.firstMessageOnly, _this.firstMessageOnly) ||
                other.firstMessageOnly == _this.firstMessageOnly) &&
            const DeepCollectionEquality().equals(other.rules, _this.rules));
  }

  @override
  int get hashCode {
    final _this = this as VelocityFilterConfig;
    return Object.hash(
      runtimeType,
      _this.advancedFilters,
      _this.async,
      _this.cascadingActions,
      _this.cidsPerUser,
      _this.enabled,
      _this.firstMessageOnly,
      const DeepCollectionEquality().hash(_this.rules),
    );
  }

  @override
  String toString() {
    final _this = this as VelocityFilterConfig;
    return 'VelocityFilterConfig(advancedFilters: ${_this.advancedFilters}, async: ${_this.async}, cascadingActions: ${_this.cascadingActions}, cidsPerUser: ${_this.cidsPerUser}, enabled: ${_this.enabled}, firstMessageOnly: ${_this.firstMessageOnly}, rules: ${_this.rules})';
  }
}

/// @nodoc
abstract mixin class $VelocityFilterConfigCopyWith<$Res> {
  factory $VelocityFilterConfigCopyWith(
    VelocityFilterConfig value,
    $Res Function(VelocityFilterConfig) _then,
  ) = _$VelocityFilterConfigCopyWithImpl;
  @useResult
  $Res call({
    bool advancedFilters,
    bool? async,
    bool cascadingActions,
    int cidsPerUser,
    bool enabled,
    bool firstMessageOnly,
    List<VelocityFilterConfigRule> rules,
  });
}

/// @nodoc
class _$VelocityFilterConfigCopyWithImpl<$Res>
    implements $VelocityFilterConfigCopyWith<$Res> {
  _$VelocityFilterConfigCopyWithImpl(this._self, this._then);

  final VelocityFilterConfig _self;
  final $Res Function(VelocityFilterConfig) _then;

  /// Create a copy of VelocityFilterConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? advancedFilters = null,
    Object? async = freezed,
    Object? cascadingActions = null,
    Object? cidsPerUser = null,
    Object? enabled = null,
    Object? firstMessageOnly = null,
    Object? rules = null,
  }) {
    return _then(
      VelocityFilterConfig(
        advancedFilters: null == advancedFilters
            ? _self.advancedFilters
            : advancedFilters // ignore: cast_nullable_to_non_nullable
                  as bool,
        async: freezed == async
            ? _self.async
            : async // ignore: cast_nullable_to_non_nullable
                  as bool?,
        cascadingActions: null == cascadingActions
            ? _self.cascadingActions
            : cascadingActions // ignore: cast_nullable_to_non_nullable
                  as bool,
        cidsPerUser: null == cidsPerUser
            ? _self.cidsPerUser
            : cidsPerUser // ignore: cast_nullable_to_non_nullable
                  as int,
        enabled: null == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        firstMessageOnly: null == firstMessageOnly
            ? _self.firstMessageOnly
            : firstMessageOnly // ignore: cast_nullable_to_non_nullable
                  as bool,
        rules: null == rules
            ? _self.rules
            : rules // ignore: cast_nullable_to_non_nullable
                  as List<VelocityFilterConfigRule>,
      ),
    );
  }
}
