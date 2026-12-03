// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'velocity_filter_config_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VelocityFilterConfigRule {
  /// Create a copy of VelocityFilterConfigRule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VelocityFilterConfigRuleCopyWith<VelocityFilterConfigRule> get copyWith =>
      _$VelocityFilterConfigRuleCopyWithImpl<VelocityFilterConfigRule>(
        this as VelocityFilterConfigRule,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as VelocityFilterConfigRule;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VelocityFilterConfigRule &&
            (identical(other.action, _this.action) ||
                other.action == _this.action) &&
            (identical(other.banDuration, _this.banDuration) ||
                other.banDuration == _this.banDuration) &&
            (identical(other.cascadingAction, _this.cascadingAction) ||
                other.cascadingAction == _this.cascadingAction) &&
            (identical(other.cascadingThreshold, _this.cascadingThreshold) ||
                other.cascadingThreshold == _this.cascadingThreshold) &&
            (identical(other.checkMessageContext, _this.checkMessageContext) ||
                other.checkMessageContext == _this.checkMessageContext) &&
            (identical(other.fastSpamThreshold, _this.fastSpamThreshold) ||
                other.fastSpamThreshold == _this.fastSpamThreshold) &&
            (identical(other.fastSpamTtl, _this.fastSpamTtl) ||
                other.fastSpamTtl == _this.fastSpamTtl) &&
            (identical(other.ipBan, _this.ipBan) ||
                other.ipBan == _this.ipBan) &&
            (identical(other.probationPeriod, _this.probationPeriod) ||
                other.probationPeriod == _this.probationPeriod) &&
            (identical(other.shadowBan, _this.shadowBan) ||
                other.shadowBan == _this.shadowBan) &&
            (identical(other.slowSpamBanDuration, _this.slowSpamBanDuration) ||
                other.slowSpamBanDuration == _this.slowSpamBanDuration) &&
            (identical(other.slowSpamThreshold, _this.slowSpamThreshold) ||
                other.slowSpamThreshold == _this.slowSpamThreshold) &&
            (identical(other.slowSpamTtl, _this.slowSpamTtl) ||
                other.slowSpamTtl == _this.slowSpamTtl) &&
            (identical(other.urlOnly, _this.urlOnly) ||
                other.urlOnly == _this.urlOnly));
  }

  @override
  int get hashCode {
    final _this = this as VelocityFilterConfigRule;
    return Object.hash(
      runtimeType,
      _this.action,
      _this.banDuration,
      _this.cascadingAction,
      _this.cascadingThreshold,
      _this.checkMessageContext,
      _this.fastSpamThreshold,
      _this.fastSpamTtl,
      _this.ipBan,
      _this.probationPeriod,
      _this.shadowBan,
      _this.slowSpamBanDuration,
      _this.slowSpamThreshold,
      _this.slowSpamTtl,
      _this.urlOnly,
    );
  }

  @override
  String toString() {
    final _this = this as VelocityFilterConfigRule;
    return 'VelocityFilterConfigRule(action: ${_this.action}, banDuration: ${_this.banDuration}, cascadingAction: ${_this.cascadingAction}, cascadingThreshold: ${_this.cascadingThreshold}, checkMessageContext: ${_this.checkMessageContext}, fastSpamThreshold: ${_this.fastSpamThreshold}, fastSpamTtl: ${_this.fastSpamTtl}, ipBan: ${_this.ipBan}, probationPeriod: ${_this.probationPeriod}, shadowBan: ${_this.shadowBan}, slowSpamBanDuration: ${_this.slowSpamBanDuration}, slowSpamThreshold: ${_this.slowSpamThreshold}, slowSpamTtl: ${_this.slowSpamTtl}, urlOnly: ${_this.urlOnly})';
  }
}

/// @nodoc
abstract mixin class $VelocityFilterConfigRuleCopyWith<$Res> {
  factory $VelocityFilterConfigRuleCopyWith(
    VelocityFilterConfigRule value,
    $Res Function(VelocityFilterConfigRule) _then,
  ) = _$VelocityFilterConfigRuleCopyWithImpl;
  @useResult
  $Res call({
    VelocityFilterConfigRuleAction action,
    int banDuration,
    VelocityFilterConfigRuleCascadingAction cascadingAction,
    int cascadingThreshold,
    bool checkMessageContext,
    int fastSpamThreshold,
    int fastSpamTtl,
    bool ipBan,
    int probationPeriod,
    bool shadowBan,
    int? slowSpamBanDuration,
    int slowSpamThreshold,
    int slowSpamTtl,
    bool urlOnly,
  });
}

/// @nodoc
class _$VelocityFilterConfigRuleCopyWithImpl<$Res>
    implements $VelocityFilterConfigRuleCopyWith<$Res> {
  _$VelocityFilterConfigRuleCopyWithImpl(this._self, this._then);

  final VelocityFilterConfigRule _self;
  final $Res Function(VelocityFilterConfigRule) _then;

  /// Create a copy of VelocityFilterConfigRule
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? action = null,
    Object? banDuration = null,
    Object? cascadingAction = null,
    Object? cascadingThreshold = null,
    Object? checkMessageContext = null,
    Object? fastSpamThreshold = null,
    Object? fastSpamTtl = null,
    Object? ipBan = null,
    Object? probationPeriod = null,
    Object? shadowBan = null,
    Object? slowSpamBanDuration = freezed,
    Object? slowSpamThreshold = null,
    Object? slowSpamTtl = null,
    Object? urlOnly = null,
  }) {
    return _then(
      VelocityFilterConfigRule(
        action: null == action
            ? _self.action
            : action // ignore: cast_nullable_to_non_nullable
                  as VelocityFilterConfigRuleAction,
        banDuration: null == banDuration
            ? _self.banDuration
            : banDuration // ignore: cast_nullable_to_non_nullable
                  as int,
        cascadingAction: null == cascadingAction
            ? _self.cascadingAction
            : cascadingAction // ignore: cast_nullable_to_non_nullable
                  as VelocityFilterConfigRuleCascadingAction,
        cascadingThreshold: null == cascadingThreshold
            ? _self.cascadingThreshold
            : cascadingThreshold // ignore: cast_nullable_to_non_nullable
                  as int,
        checkMessageContext: null == checkMessageContext
            ? _self.checkMessageContext
            : checkMessageContext // ignore: cast_nullable_to_non_nullable
                  as bool,
        fastSpamThreshold: null == fastSpamThreshold
            ? _self.fastSpamThreshold
            : fastSpamThreshold // ignore: cast_nullable_to_non_nullable
                  as int,
        fastSpamTtl: null == fastSpamTtl
            ? _self.fastSpamTtl
            : fastSpamTtl // ignore: cast_nullable_to_non_nullable
                  as int,
        ipBan: null == ipBan
            ? _self.ipBan
            : ipBan // ignore: cast_nullable_to_non_nullable
                  as bool,
        probationPeriod: null == probationPeriod
            ? _self.probationPeriod
            : probationPeriod // ignore: cast_nullable_to_non_nullable
                  as int,
        shadowBan: null == shadowBan
            ? _self.shadowBan
            : shadowBan // ignore: cast_nullable_to_non_nullable
                  as bool,
        slowSpamBanDuration: freezed == slowSpamBanDuration
            ? _self.slowSpamBanDuration
            : slowSpamBanDuration // ignore: cast_nullable_to_non_nullable
                  as int?,
        slowSpamThreshold: null == slowSpamThreshold
            ? _self.slowSpamThreshold
            : slowSpamThreshold // ignore: cast_nullable_to_non_nullable
                  as int,
        slowSpamTtl: null == slowSpamTtl
            ? _self.slowSpamTtl
            : slowSpamTtl // ignore: cast_nullable_to_non_nullable
                  as int,
        urlOnly: null == urlOnly
            ? _self.urlOnly
            : urlOnly // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}
