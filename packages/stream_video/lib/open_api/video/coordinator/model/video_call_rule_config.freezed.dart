// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'video_call_rule_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VideoCallRuleConfig {
  /// Create a copy of VideoCallRuleConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VideoCallRuleConfigCopyWith<VideoCallRuleConfig> get copyWith =>
      _$VideoCallRuleConfigCopyWithImpl<VideoCallRuleConfig>(
        this as VideoCallRuleConfig,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as VideoCallRuleConfig;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VideoCallRuleConfig &&
            (identical(other.flagAllLabels, _this.flagAllLabels) ||
                other.flagAllLabels == _this.flagAllLabels) &&
            const DeepCollectionEquality().equals(
              other.flaggedLabels,
              _this.flaggedLabels,
            ) &&
            const DeepCollectionEquality().equals(other.rules, _this.rules));
  }

  @override
  int get hashCode {
    final _this = this as VideoCallRuleConfig;
    return Object.hash(
      runtimeType,
      _this.flagAllLabels,
      const DeepCollectionEquality().hash(_this.flaggedLabels),
      const DeepCollectionEquality().hash(_this.rules),
    );
  }

  @override
  String toString() {
    final _this = this as VideoCallRuleConfig;
    return 'VideoCallRuleConfig(flagAllLabels: ${_this.flagAllLabels}, flaggedLabels: ${_this.flaggedLabels}, rules: ${_this.rules})';
  }
}

/// @nodoc
abstract mixin class $VideoCallRuleConfigCopyWith<$Res> {
  factory $VideoCallRuleConfigCopyWith(
    VideoCallRuleConfig value,
    $Res Function(VideoCallRuleConfig) _then,
  ) = _$VideoCallRuleConfigCopyWithImpl;
  @useResult
  $Res call({
    bool flagAllLabels,
    List<String> flaggedLabels,
    List<HarmConfig> rules,
  });
}

/// @nodoc
class _$VideoCallRuleConfigCopyWithImpl<$Res>
    implements $VideoCallRuleConfigCopyWith<$Res> {
  _$VideoCallRuleConfigCopyWithImpl(this._self, this._then);

  final VideoCallRuleConfig _self;
  final $Res Function(VideoCallRuleConfig) _then;

  /// Create a copy of VideoCallRuleConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? flagAllLabels = null,
    Object? flaggedLabels = null,
    Object? rules = null,
  }) {
    return _then(
      VideoCallRuleConfig(
        flagAllLabels: null == flagAllLabels
            ? _self.flagAllLabels
            : flagAllLabels // ignore: cast_nullable_to_non_nullable
                  as bool,
        flaggedLabels: null == flaggedLabels
            ? _self.flaggedLabels
            : flaggedLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        rules: null == rules
            ? _self.rules
            : rules // ignore: cast_nullable_to_non_nullable
                  as List<HarmConfig>,
      ),
    );
  }
}
