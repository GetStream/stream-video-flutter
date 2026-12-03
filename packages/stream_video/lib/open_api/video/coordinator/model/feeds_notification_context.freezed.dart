// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feeds_notification_context.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedsNotificationContext {
  /// Create a copy of FeedsNotificationContext
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedsNotificationContextCopyWith<FeedsNotificationContext> get copyWith =>
      _$FeedsNotificationContextCopyWithImpl<FeedsNotificationContext>(
        this as FeedsNotificationContext,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FeedsNotificationContext;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedsNotificationContext &&
            (identical(other.target, _this.target) ||
                other.target == _this.target) &&
            (identical(other.trigger, _this.trigger) ||
                other.trigger == _this.trigger));
  }

  @override
  int get hashCode {
    final _this = this as FeedsNotificationContext;
    return Object.hash(runtimeType, _this.target, _this.trigger);
  }

  @override
  String toString() {
    final _this = this as FeedsNotificationContext;
    return 'FeedsNotificationContext(target: ${_this.target}, trigger: ${_this.trigger})';
  }
}

/// @nodoc
abstract mixin class $FeedsNotificationContextCopyWith<$Res> {
  factory $FeedsNotificationContextCopyWith(
    FeedsNotificationContext value,
    $Res Function(FeedsNotificationContext) _then,
  ) = _$FeedsNotificationContextCopyWithImpl;
  @useResult
  $Res call({
    FeedsNotificationTarget? target,
    FeedsNotificationTrigger? trigger,
  });
}

/// @nodoc
class _$FeedsNotificationContextCopyWithImpl<$Res>
    implements $FeedsNotificationContextCopyWith<$Res> {
  _$FeedsNotificationContextCopyWithImpl(this._self, this._then);

  final FeedsNotificationContext _self;
  final $Res Function(FeedsNotificationContext) _then;

  /// Create a copy of FeedsNotificationContext
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? target = freezed, Object? trigger = freezed}) {
    return _then(
      FeedsNotificationContext(
        target: freezed == target
            ? _self.target
            : target // ignore: cast_nullable_to_non_nullable
                  as FeedsNotificationTarget?,
        trigger: freezed == trigger
            ? _self.trigger
            : trigger // ignore: cast_nullable_to_non_nullable
                  as FeedsNotificationTrigger?,
      ),
    );
  }
}
