// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ban_action_request_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BanActionRequestPayload {
  /// Create a copy of BanActionRequestPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BanActionRequestPayloadCopyWith<BanActionRequestPayload> get copyWith =>
      _$BanActionRequestPayloadCopyWithImpl<BanActionRequestPayload>(
        this as BanActionRequestPayload,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as BanActionRequestPayload;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BanActionRequestPayload &&
            (identical(
                  other.banFromFutureChannels,
                  _this.banFromFutureChannels,
                ) ||
                other.banFromFutureChannels == _this.banFromFutureChannels) &&
            (identical(other.channelBanOnly, _this.channelBanOnly) ||
                other.channelBanOnly == _this.channelBanOnly) &&
            (identical(other.channelCid, _this.channelCid) ||
                other.channelCid == _this.channelCid) &&
            (identical(other.deleteMessages, _this.deleteMessages) ||
                other.deleteMessages == _this.deleteMessages) &&
            (identical(other.ipBan, _this.ipBan) ||
                other.ipBan == _this.ipBan) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.shadow, _this.shadow) ||
                other.shadow == _this.shadow) &&
            (identical(other.targetUserId, _this.targetUserId) ||
                other.targetUserId == _this.targetUserId) &&
            (identical(other.timeout, _this.timeout) ||
                other.timeout == _this.timeout));
  }

  @override
  int get hashCode {
    final _this = this as BanActionRequestPayload;
    return Object.hash(
      runtimeType,
      _this.banFromFutureChannels,
      _this.channelBanOnly,
      _this.channelCid,
      _this.deleteMessages,
      _this.ipBan,
      _this.reason,
      _this.shadow,
      _this.targetUserId,
      _this.timeout,
    );
  }

  @override
  String toString() {
    final _this = this as BanActionRequestPayload;
    return 'BanActionRequestPayload(banFromFutureChannels: ${_this.banFromFutureChannels}, channelBanOnly: ${_this.channelBanOnly}, channelCid: ${_this.channelCid}, deleteMessages: ${_this.deleteMessages}, ipBan: ${_this.ipBan}, reason: ${_this.reason}, shadow: ${_this.shadow}, targetUserId: ${_this.targetUserId}, timeout: ${_this.timeout})';
  }
}

/// @nodoc
abstract mixin class $BanActionRequestPayloadCopyWith<$Res> {
  factory $BanActionRequestPayloadCopyWith(
    BanActionRequestPayload value,
    $Res Function(BanActionRequestPayload) _then,
  ) = _$BanActionRequestPayloadCopyWithImpl;
  @useResult
  $Res call({
    bool? banFromFutureChannels,
    bool? channelBanOnly,
    String? channelCid,
    DeleteMessages? deleteMessages,
    bool? ipBan,
    String? reason,
    bool? shadow,
    String? targetUserId,
    int? timeout,
  });
}

/// @nodoc
class _$BanActionRequestPayloadCopyWithImpl<$Res>
    implements $BanActionRequestPayloadCopyWith<$Res> {
  _$BanActionRequestPayloadCopyWithImpl(this._self, this._then);

  final BanActionRequestPayload _self;
  final $Res Function(BanActionRequestPayload) _then;

  /// Create a copy of BanActionRequestPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? banFromFutureChannels = freezed,
    Object? channelBanOnly = freezed,
    Object? channelCid = freezed,
    Object? deleteMessages = freezed,
    Object? ipBan = freezed,
    Object? reason = freezed,
    Object? shadow = freezed,
    Object? targetUserId = freezed,
    Object? timeout = freezed,
  }) {
    return _then(
      BanActionRequestPayload(
        banFromFutureChannels: freezed == banFromFutureChannels
            ? _self.banFromFutureChannels
            : banFromFutureChannels // ignore: cast_nullable_to_non_nullable
                  as bool?,
        channelBanOnly: freezed == channelBanOnly
            ? _self.channelBanOnly
            : channelBanOnly // ignore: cast_nullable_to_non_nullable
                  as bool?,
        channelCid: freezed == channelCid
            ? _self.channelCid
            : channelCid // ignore: cast_nullable_to_non_nullable
                  as String?,
        deleteMessages: freezed == deleteMessages
            ? _self.deleteMessages
            : deleteMessages // ignore: cast_nullable_to_non_nullable
                  as DeleteMessages?,
        ipBan: freezed == ipBan
            ? _self.ipBan
            : ipBan // ignore: cast_nullable_to_non_nullable
                  as bool?,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        shadow: freezed == shadow
            ? _self.shadow
            : shadow // ignore: cast_nullable_to_non_nullable
                  as bool?,
        targetUserId: freezed == targetUserId
            ? _self.targetUserId
            : targetUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        timeout: freezed == timeout
            ? _self.timeout
            : timeout // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}
