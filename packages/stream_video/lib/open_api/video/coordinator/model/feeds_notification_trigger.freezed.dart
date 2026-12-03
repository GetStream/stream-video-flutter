// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feeds_notification_trigger.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedsNotificationTrigger {
  /// Create a copy of FeedsNotificationTrigger
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedsNotificationTriggerCopyWith<FeedsNotificationTrigger> get copyWith =>
      _$FeedsNotificationTriggerCopyWithImpl<FeedsNotificationTrigger>(
        this as FeedsNotificationTrigger,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FeedsNotificationTrigger;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedsNotificationTrigger &&
            (identical(other.comment, _this.comment) ||
                other.comment == _this.comment) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as FeedsNotificationTrigger;
    return Object.hash(
      runtimeType,
      _this.comment,
      const DeepCollectionEquality().hash(_this.custom),
      _this.text,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as FeedsNotificationTrigger;
    return 'FeedsNotificationTrigger(comment: ${_this.comment}, custom: ${_this.custom}, text: ${_this.text}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $FeedsNotificationTriggerCopyWith<$Res> {
  factory $FeedsNotificationTriggerCopyWith(
    FeedsNotificationTrigger value,
    $Res Function(FeedsNotificationTrigger) _then,
  ) = _$FeedsNotificationTriggerCopyWithImpl;
  @useResult
  $Res call({
    FeedsNotificationComment? comment,
    Map<String, Object?>? custom,
    String text,
    String type,
  });
}

/// @nodoc
class _$FeedsNotificationTriggerCopyWithImpl<$Res>
    implements $FeedsNotificationTriggerCopyWith<$Res> {
  _$FeedsNotificationTriggerCopyWithImpl(this._self, this._then);

  final FeedsNotificationTrigger _self;
  final $Res Function(FeedsNotificationTrigger) _then;

  /// Create a copy of FeedsNotificationTrigger
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? comment = freezed,
    Object? custom = freezed,
    Object? text = null,
    Object? type = null,
  }) {
    return _then(
      FeedsNotificationTrigger(
        comment: freezed == comment
            ? _self.comment
            : comment // ignore: cast_nullable_to_non_nullable
                  as FeedsNotificationComment?,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        text: null == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
