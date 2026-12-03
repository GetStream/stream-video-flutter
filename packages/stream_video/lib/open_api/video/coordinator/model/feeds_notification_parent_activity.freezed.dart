// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feeds_notification_parent_activity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedsNotificationParentActivity {
  /// Create a copy of FeedsNotificationParentActivity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedsNotificationParentActivityCopyWith<FeedsNotificationParentActivity>
  get copyWith =>
      _$FeedsNotificationParentActivityCopyWithImpl<
        FeedsNotificationParentActivity
      >(this as FeedsNotificationParentActivity, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as FeedsNotificationParentActivity;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedsNotificationParentActivity &&
            const DeepCollectionEquality().equals(
              other.attachments,
              _this.attachments,
            ) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as FeedsNotificationParentActivity;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.attachments),
      _this.id,
      _this.text,
      _this.type,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as FeedsNotificationParentActivity;
    return 'FeedsNotificationParentActivity(attachments: ${_this.attachments}, id: ${_this.id}, text: ${_this.text}, type: ${_this.type}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $FeedsNotificationParentActivityCopyWith<$Res> {
  factory $FeedsNotificationParentActivityCopyWith(
    FeedsNotificationParentActivity value,
    $Res Function(FeedsNotificationParentActivity) _then,
  ) = _$FeedsNotificationParentActivityCopyWithImpl;
  @useResult
  $Res call({
    List<Attachment>? attachments,
    String id,
    String? text,
    String? type,
    String? userId,
  });
}

/// @nodoc
class _$FeedsNotificationParentActivityCopyWithImpl<$Res>
    implements $FeedsNotificationParentActivityCopyWith<$Res> {
  _$FeedsNotificationParentActivityCopyWithImpl(this._self, this._then);

  final FeedsNotificationParentActivity _self;
  final $Res Function(FeedsNotificationParentActivity) _then;

  /// Create a copy of FeedsNotificationParentActivity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attachments = freezed,
    Object? id = null,
    Object? text = freezed,
    Object? type = freezed,
    Object? userId = freezed,
  }) {
    return _then(
      FeedsNotificationParentActivity(
        attachments: freezed == attachments
            ? _self.attachments
            : attachments // ignore: cast_nullable_to_non_nullable
                  as List<Attachment>?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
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
