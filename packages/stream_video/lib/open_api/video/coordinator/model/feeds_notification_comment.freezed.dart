// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feeds_notification_comment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedsNotificationComment {
  /// Create a copy of FeedsNotificationComment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedsNotificationCommentCopyWith<FeedsNotificationComment> get copyWith =>
      _$FeedsNotificationCommentCopyWithImpl<FeedsNotificationComment>(
        this as FeedsNotificationComment,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FeedsNotificationComment;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedsNotificationComment &&
            const DeepCollectionEquality().equals(
              other.attachments,
              _this.attachments,
            ) &&
            (identical(other.comment, _this.comment) ||
                other.comment == _this.comment) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.parentId, _this.parentId) ||
                other.parentId == _this.parentId) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as FeedsNotificationComment;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.attachments),
      _this.comment,
      _this.id,
      _this.parentId,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as FeedsNotificationComment;
    return 'FeedsNotificationComment(attachments: ${_this.attachments}, comment: ${_this.comment}, id: ${_this.id}, parentId: ${_this.parentId}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $FeedsNotificationCommentCopyWith<$Res> {
  factory $FeedsNotificationCommentCopyWith(
    FeedsNotificationComment value,
    $Res Function(FeedsNotificationComment) _then,
  ) = _$FeedsNotificationCommentCopyWithImpl;
  @useResult
  $Res call({
    List<Attachment>? attachments,
    String comment,
    String id,
    String? parentId,
    String userId,
  });
}

/// @nodoc
class _$FeedsNotificationCommentCopyWithImpl<$Res>
    implements $FeedsNotificationCommentCopyWith<$Res> {
  _$FeedsNotificationCommentCopyWithImpl(this._self, this._then);

  final FeedsNotificationComment _self;
  final $Res Function(FeedsNotificationComment) _then;

  /// Create a copy of FeedsNotificationComment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attachments = freezed,
    Object? comment = null,
    Object? id = null,
    Object? parentId = freezed,
    Object? userId = null,
  }) {
    return _then(
      FeedsNotificationComment(
        attachments: freezed == attachments
            ? _self.attachments
            : attachments // ignore: cast_nullable_to_non_nullable
                  as List<Attachment>?,
        comment: null == comment
            ? _self.comment
            : comment // ignore: cast_nullable_to_non_nullable
                  as String,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        parentId: freezed == parentId
            ? _self.parentId
            : parentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
