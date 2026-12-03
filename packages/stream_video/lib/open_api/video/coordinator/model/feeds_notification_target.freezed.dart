// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feeds_notification_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedsNotificationTarget {
  /// Create a copy of FeedsNotificationTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedsNotificationTargetCopyWith<FeedsNotificationTarget> get copyWith =>
      _$FeedsNotificationTargetCopyWithImpl<FeedsNotificationTarget>(
        this as FeedsNotificationTarget,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FeedsNotificationTarget;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedsNotificationTarget &&
            const DeepCollectionEquality().equals(
              other.attachments,
              _this.attachments,
            ) &&
            (identical(other.comment, _this.comment) ||
                other.comment == _this.comment) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.parentActivity, _this.parentActivity) ||
                other.parentActivity == _this.parentActivity) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as FeedsNotificationTarget;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.attachments),
      _this.comment,
      const DeepCollectionEquality().hash(_this.custom),
      _this.id,
      _this.name,
      _this.parentActivity,
      _this.text,
      _this.type,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as FeedsNotificationTarget;
    return 'FeedsNotificationTarget(attachments: ${_this.attachments}, comment: ${_this.comment}, custom: ${_this.custom}, id: ${_this.id}, name: ${_this.name}, parentActivity: ${_this.parentActivity}, text: ${_this.text}, type: ${_this.type}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $FeedsNotificationTargetCopyWith<$Res> {
  factory $FeedsNotificationTargetCopyWith(
    FeedsNotificationTarget value,
    $Res Function(FeedsNotificationTarget) _then,
  ) = _$FeedsNotificationTargetCopyWithImpl;
  @useResult
  $Res call({
    List<Attachment>? attachments,
    FeedsNotificationComment? comment,
    Map<String, Object?>? custom,
    String id,
    String? name,
    FeedsNotificationParentActivity? parentActivity,
    String? text,
    String? type,
    String? userId,
  });
}

/// @nodoc
class _$FeedsNotificationTargetCopyWithImpl<$Res>
    implements $FeedsNotificationTargetCopyWith<$Res> {
  _$FeedsNotificationTargetCopyWithImpl(this._self, this._then);

  final FeedsNotificationTarget _self;
  final $Res Function(FeedsNotificationTarget) _then;

  /// Create a copy of FeedsNotificationTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attachments = freezed,
    Object? comment = freezed,
    Object? custom = freezed,
    Object? id = null,
    Object? name = freezed,
    Object? parentActivity = freezed,
    Object? text = freezed,
    Object? type = freezed,
    Object? userId = freezed,
  }) {
    return _then(
      FeedsNotificationTarget(
        attachments: freezed == attachments
            ? _self.attachments
            : attachments // ignore: cast_nullable_to_non_nullable
                  as List<Attachment>?,
        comment: freezed == comment
            ? _self.comment
            : comment // ignore: cast_nullable_to_non_nullable
                  as FeedsNotificationComment?,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: freezed == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String?,
        parentActivity: freezed == parentActivity
            ? _self.parentActivity
            : parentActivity // ignore: cast_nullable_to_non_nullable
                  as FeedsNotificationParentActivity?,
        text: freezed == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: freezed == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String?,
        userId: freezed == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
