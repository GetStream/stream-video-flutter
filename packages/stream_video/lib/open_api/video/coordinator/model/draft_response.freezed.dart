// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'draft_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DraftResponse {
  /// Create a copy of DraftResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DraftResponseCopyWith<DraftResponse> get copyWith =>
      _$DraftResponseCopyWithImpl<DraftResponse>(
        this as DraftResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as DraftResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DraftResponse &&
            (identical(other.channel, _this.channel) ||
                other.channel == _this.channel) &&
            (identical(other.channelCid, _this.channelCid) ||
                other.channelCid == _this.channelCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            (identical(other.parentId, _this.parentId) ||
                other.parentId == _this.parentId) &&
            (identical(other.parentMessage, _this.parentMessage) ||
                other.parentMessage == _this.parentMessage) &&
            (identical(other.quotedMessage, _this.quotedMessage) ||
                other.quotedMessage == _this.quotedMessage));
  }

  @override
  int get hashCode {
    final _this = this as DraftResponse;
    return Object.hash(
      runtimeType,
      _this.channel,
      _this.channelCid,
      _this.createdAt,
      _this.message,
      _this.parentId,
      _this.parentMessage,
      _this.quotedMessage,
    );
  }

  @override
  String toString() {
    final _this = this as DraftResponse;
    return 'DraftResponse(channel: ${_this.channel}, channelCid: ${_this.channelCid}, createdAt: ${_this.createdAt}, message: ${_this.message}, parentId: ${_this.parentId}, parentMessage: ${_this.parentMessage}, quotedMessage: ${_this.quotedMessage})';
  }
}

/// @nodoc
abstract mixin class $DraftResponseCopyWith<$Res> {
  factory $DraftResponseCopyWith(
    DraftResponse value,
    $Res Function(DraftResponse) _then,
  ) = _$DraftResponseCopyWithImpl;
  @useResult
  $Res call({
    ChannelResponse? channel,
    String channelCid,
    DateTime createdAt,
    DraftPayloadResponse message,
    String? parentId,
    MessageResponse? parentMessage,
    MessageResponse? quotedMessage,
  });
}

/// @nodoc
class _$DraftResponseCopyWithImpl<$Res>
    implements $DraftResponseCopyWith<$Res> {
  _$DraftResponseCopyWithImpl(this._self, this._then);

  final DraftResponse _self;
  final $Res Function(DraftResponse) _then;

  /// Create a copy of DraftResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channel = freezed,
    Object? channelCid = null,
    Object? createdAt = null,
    Object? message = null,
    Object? parentId = freezed,
    Object? parentMessage = freezed,
    Object? quotedMessage = freezed,
  }) {
    return _then(
      DraftResponse(
        channel: freezed == channel
            ? _self.channel
            : channel // ignore: cast_nullable_to_non_nullable
                  as ChannelResponse?,
        channelCid: null == channelCid
            ? _self.channelCid
            : channelCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        message: null == message
            ? _self.message
            : message // ignore: cast_nullable_to_non_nullable
                  as DraftPayloadResponse,
        parentId: freezed == parentId
            ? _self.parentId
            : parentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        parentMessage: freezed == parentMessage
            ? _self.parentMessage
            : parentMessage // ignore: cast_nullable_to_non_nullable
                  as MessageResponse?,
        quotedMessage: freezed == quotedMessage
            ? _self.quotedMessage
            : quotedMessage // ignore: cast_nullable_to_non_nullable
                  as MessageResponse?,
      ),
    );
  }
}
