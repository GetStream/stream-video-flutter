// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'action_sequence.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ActionSequence {
  /// Create a copy of ActionSequence
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ActionSequenceCopyWith<ActionSequence> get copyWith =>
      _$ActionSequenceCopyWithImpl<ActionSequence>(
        this as ActionSequence,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ActionSequence;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ActionSequence &&
            (identical(other.action, _this.action) ||
                other.action == _this.action) &&
            (identical(other.blur, _this.blur) || other.blur == _this.blur) &&
            (identical(other.cooldownPeriod, _this.cooldownPeriod) ||
                other.cooldownPeriod == _this.cooldownPeriod) &&
            (identical(other.threshold, _this.threshold) ||
                other.threshold == _this.threshold) &&
            (identical(other.timeWindow, _this.timeWindow) ||
                other.timeWindow == _this.timeWindow) &&
            (identical(other.warning, _this.warning) ||
                other.warning == _this.warning) &&
            (identical(other.warningText, _this.warningText) ||
                other.warningText == _this.warningText));
  }

  @override
  int get hashCode {
    final _this = this as ActionSequence;
    return Object.hash(
      runtimeType,
      _this.action,
      _this.blur,
      _this.cooldownPeriod,
      _this.threshold,
      _this.timeWindow,
      _this.warning,
      _this.warningText,
    );
  }

  @override
  String toString() {
    final _this = this as ActionSequence;
    return 'ActionSequence(action: ${_this.action}, blur: ${_this.blur}, cooldownPeriod: ${_this.cooldownPeriod}, threshold: ${_this.threshold}, timeWindow: ${_this.timeWindow}, warning: ${_this.warning}, warningText: ${_this.warningText})';
  }
}

/// @nodoc
abstract mixin class $ActionSequenceCopyWith<$Res> {
  factory $ActionSequenceCopyWith(
    ActionSequence value,
    $Res Function(ActionSequence) _then,
  ) = _$ActionSequenceCopyWithImpl;
  @useResult
  $Res call({
    String action,
    bool blur,
    int cooldownPeriod,
    int threshold,
    int timeWindow,
    bool warning,
    String warningText,
  });
}

/// @nodoc
class _$ActionSequenceCopyWithImpl<$Res>
    implements $ActionSequenceCopyWith<$Res> {
  _$ActionSequenceCopyWithImpl(this._self, this._then);

  final ActionSequence _self;
  final $Res Function(ActionSequence) _then;

  /// Create a copy of ActionSequence
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? action = null,
    Object? blur = null,
    Object? cooldownPeriod = null,
    Object? threshold = null,
    Object? timeWindow = null,
    Object? warning = null,
    Object? warningText = null,
  }) {
    return _then(
      ActionSequence(
        action: null == action
            ? _self.action
            : action // ignore: cast_nullable_to_non_nullable
                  as String,
        blur: null == blur
            ? _self.blur
            : blur // ignore: cast_nullable_to_non_nullable
                  as bool,
        cooldownPeriod: null == cooldownPeriod
            ? _self.cooldownPeriod
            : cooldownPeriod // ignore: cast_nullable_to_non_nullable
                  as int,
        threshold: null == threshold
            ? _self.threshold
            : threshold // ignore: cast_nullable_to_non_nullable
                  as int,
        timeWindow: null == timeWindow
            ? _self.timeWindow
            : timeWindow // ignore: cast_nullable_to_non_nullable
                  as int,
        warning: null == warning
            ? _self.warning
            : warning // ignore: cast_nullable_to_non_nullable
                  as bool,
        warningText: null == warningText
            ? _self.warningText
            : warningText // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
