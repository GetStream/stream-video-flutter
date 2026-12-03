// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule_builder_action.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RuleBuilderAction {
  /// Create a copy of RuleBuilderAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RuleBuilderActionCopyWith<RuleBuilderAction> get copyWith =>
      _$RuleBuilderActionCopyWithImpl<RuleBuilderAction>(
        this as RuleBuilderAction,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as RuleBuilderAction;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RuleBuilderAction &&
            (identical(other.banOptions, _this.banOptions) ||
                other.banOptions == _this.banOptions) &&
            (identical(other.callOptions, _this.callOptions) ||
                other.callOptions == _this.callOptions) &&
            (identical(other.flagUserOptions, _this.flagUserOptions) ||
                other.flagUserOptions == _this.flagUserOptions) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.skipInbox, _this.skipInbox) ||
                other.skipInbox == _this.skipInbox) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as RuleBuilderAction;
    return Object.hash(
      runtimeType,
      _this.banOptions,
      _this.callOptions,
      _this.flagUserOptions,
      _this.reason,
      _this.skipInbox,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as RuleBuilderAction;
    return 'RuleBuilderAction(banOptions: ${_this.banOptions}, callOptions: ${_this.callOptions}, flagUserOptions: ${_this.flagUserOptions}, reason: ${_this.reason}, skipInbox: ${_this.skipInbox}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $RuleBuilderActionCopyWith<$Res> {
  factory $RuleBuilderActionCopyWith(
    RuleBuilderAction value,
    $Res Function(RuleBuilderAction) _then,
  ) = _$RuleBuilderActionCopyWithImpl;
  @useResult
  $Res call({
    BanOptions? banOptions,
    CallActionOptions? callOptions,
    FlagUserOptions? flagUserOptions,
    String? reason,
    bool? skipInbox,
    RuleBuilderActionType? type,
  });
}

/// @nodoc
class _$RuleBuilderActionCopyWithImpl<$Res>
    implements $RuleBuilderActionCopyWith<$Res> {
  _$RuleBuilderActionCopyWithImpl(this._self, this._then);

  final RuleBuilderAction _self;
  final $Res Function(RuleBuilderAction) _then;

  /// Create a copy of RuleBuilderAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? banOptions = freezed,
    Object? callOptions = freezed,
    Object? flagUserOptions = freezed,
    Object? reason = freezed,
    Object? skipInbox = freezed,
    Object? type = freezed,
  }) {
    return _then(
      RuleBuilderAction(
        banOptions: freezed == banOptions
            ? _self.banOptions
            : banOptions // ignore: cast_nullable_to_non_nullable
                  as BanOptions?,
        callOptions: freezed == callOptions
            ? _self.callOptions
            : callOptions // ignore: cast_nullable_to_non_nullable
                  as CallActionOptions?,
        flagUserOptions: freezed == flagUserOptions
            ? _self.flagUserOptions
            : flagUserOptions // ignore: cast_nullable_to_non_nullable
                  as FlagUserOptions?,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        skipInbox: freezed == skipInbox
            ? _self.skipInbox
            : skipInbox // ignore: cast_nullable_to_non_nullable
                  as bool?,
        type: freezed == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as RuleBuilderActionType?,
      ),
    );
  }
}
