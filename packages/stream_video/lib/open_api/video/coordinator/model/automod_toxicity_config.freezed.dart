// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'automod_toxicity_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AutomodToxicityConfig {
  /// Create a copy of AutomodToxicityConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AutomodToxicityConfigCopyWith<AutomodToxicityConfig> get copyWith =>
      _$AutomodToxicityConfigCopyWithImpl<AutomodToxicityConfig>(
        this as AutomodToxicityConfig,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AutomodToxicityConfig;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AutomodToxicityConfig &&
            (identical(other.async, _this.async) ||
                other.async == _this.async) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            const DeepCollectionEquality().equals(other.rules, _this.rules));
  }

  @override
  int get hashCode {
    final _this = this as AutomodToxicityConfig;
    return Object.hash(
      runtimeType,
      _this.async,
      _this.enabled,
      const DeepCollectionEquality().hash(_this.rules),
    );
  }

  @override
  String toString() {
    final _this = this as AutomodToxicityConfig;
    return 'AutomodToxicityConfig(async: ${_this.async}, enabled: ${_this.enabled}, rules: ${_this.rules})';
  }
}

/// @nodoc
abstract mixin class $AutomodToxicityConfigCopyWith<$Res> {
  factory $AutomodToxicityConfigCopyWith(
    AutomodToxicityConfig value,
    $Res Function(AutomodToxicityConfig) _then,
  ) = _$AutomodToxicityConfigCopyWithImpl;
  @useResult
  $Res call({bool? async, bool enabled, List<AutomodRule> rules});
}

/// @nodoc
class _$AutomodToxicityConfigCopyWithImpl<$Res>
    implements $AutomodToxicityConfigCopyWith<$Res> {
  _$AutomodToxicityConfigCopyWithImpl(this._self, this._then);

  final AutomodToxicityConfig _self;
  final $Res Function(AutomodToxicityConfig) _then;

  /// Create a copy of AutomodToxicityConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? async = freezed,
    Object? enabled = null,
    Object? rules = null,
  }) {
    return _then(
      AutomodToxicityConfig(
        async: freezed == async
            ? _self.async
            : async // ignore: cast_nullable_to_non_nullable
                  as bool?,
        enabled: null == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        rules: null == rules
            ? _self.rules
            : rules // ignore: cast_nullable_to_non_nullable
                  as List<AutomodRule>,
      ),
    );
  }
}
