// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_user_messages_request_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeleteUserMessagesRequestPayload {
  /// Create a copy of DeleteUserMessagesRequestPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DeleteUserMessagesRequestPayloadCopyWith<DeleteUserMessagesRequestPayload>
  get copyWith =>
      _$DeleteUserMessagesRequestPayloadCopyWithImpl<
        DeleteUserMessagesRequestPayload
      >(this as DeleteUserMessagesRequestPayload, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as DeleteUserMessagesRequestPayload;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DeleteUserMessagesRequestPayload &&
            (identical(other.channelCid, _this.channelCid) ||
                other.channelCid == _this.channelCid) &&
            (identical(other.deleteMessages, _this.deleteMessages) ||
                other.deleteMessages == _this.deleteMessages) &&
            (identical(other.deleteReactions, _this.deleteReactions) ||
                other.deleteReactions == _this.deleteReactions) &&
            (identical(other.entityId, _this.entityId) ||
                other.entityId == _this.entityId) &&
            (identical(other.entityType, _this.entityType) ||
                other.entityType == _this.entityType) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason));
  }

  @override
  int get hashCode {
    final _this = this as DeleteUserMessagesRequestPayload;
    return Object.hash(
      runtimeType,
      _this.channelCid,
      _this.deleteMessages,
      _this.deleteReactions,
      _this.entityId,
      _this.entityType,
      _this.reason,
    );
  }

  @override
  String toString() {
    final _this = this as DeleteUserMessagesRequestPayload;
    return 'DeleteUserMessagesRequestPayload(channelCid: ${_this.channelCid}, deleteMessages: ${_this.deleteMessages}, deleteReactions: ${_this.deleteReactions}, entityId: ${_this.entityId}, entityType: ${_this.entityType}, reason: ${_this.reason})';
  }
}

/// @nodoc
abstract mixin class $DeleteUserMessagesRequestPayloadCopyWith<$Res> {
  factory $DeleteUserMessagesRequestPayloadCopyWith(
    DeleteUserMessagesRequestPayload value,
    $Res Function(DeleteUserMessagesRequestPayload) _then,
  ) = _$DeleteUserMessagesRequestPayloadCopyWithImpl;
  @useResult
  $Res call({
    String? channelCid,
    DeleteMessages deleteMessages,
    bool? deleteReactions,
    String? entityId,
    String? entityType,
    String? reason,
  });
}

/// @nodoc
class _$DeleteUserMessagesRequestPayloadCopyWithImpl<$Res>
    implements $DeleteUserMessagesRequestPayloadCopyWith<$Res> {
  _$DeleteUserMessagesRequestPayloadCopyWithImpl(this._self, this._then);

  final DeleteUserMessagesRequestPayload _self;
  final $Res Function(DeleteUserMessagesRequestPayload) _then;

  /// Create a copy of DeleteUserMessagesRequestPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channelCid = freezed,
    Object? deleteMessages = null,
    Object? deleteReactions = freezed,
    Object? entityId = freezed,
    Object? entityType = freezed,
    Object? reason = freezed,
  }) {
    return _then(
      DeleteUserMessagesRequestPayload(
        channelCid: freezed == channelCid
            ? _self.channelCid
            : channelCid // ignore: cast_nullable_to_non_nullable
                  as String?,
        deleteMessages: null == deleteMessages
            ? _self.deleteMessages
            : deleteMessages // ignore: cast_nullable_to_non_nullable
                  as DeleteMessages,
        deleteReactions: freezed == deleteReactions
            ? _self.deleteReactions
            : deleteReactions // ignore: cast_nullable_to_non_nullable
                  as bool?,
        entityId: freezed == entityId
            ? _self.entityId
            : entityId // ignore: cast_nullable_to_non_nullable
                  as String?,
        entityType: freezed == entityType
            ? _self.entityType
            : entityType // ignore: cast_nullable_to_non_nullable
                  as String?,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
