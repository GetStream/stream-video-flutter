// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_fork_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelForkSummary {
  /// Create a copy of ChannelForkSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChannelForkSummaryCopyWith<ChannelForkSummary> get copyWith =>
      _$ChannelForkSummaryCopyWithImpl<ChannelForkSummary>(
        this as ChannelForkSummary,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChannelForkSummary;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChannelForkSummary &&
            (identical(other.channelCid, _this.channelCid) ||
                other.channelCid == _this.channelCid) &&
            (identical(other.copiedMessageCount, _this.copiedMessageCount) ||
                other.copiedMessageCount == _this.copiedMessageCount) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.failedReason, _this.failedReason) ||
                other.failedReason == _this.failedReason) &&
            (identical(
                  other.oldestSourceMessageId,
                  _this.oldestSourceMessageId,
                ) ||
                other.oldestSourceMessageId == _this.oldestSourceMessageId) &&
            (identical(other.sourceChannelCid, _this.sourceChannelCid) ||
                other.sourceChannelCid == _this.sourceChannelCid) &&
            (identical(other.sourceMessageId, _this.sourceMessageId) ||
                other.sourceMessageId == _this.sourceMessageId) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            (identical(other.taskId, _this.taskId) ||
                other.taskId == _this.taskId) &&
            (identical(other.truncated, _this.truncated) ||
                other.truncated == _this.truncated));
  }

  @override
  int get hashCode {
    final _this = this as ChannelForkSummary;
    return Object.hash(
      runtimeType,
      _this.channelCid,
      _this.copiedMessageCount,
      _this.createdAt,
      _this.failedReason,
      _this.oldestSourceMessageId,
      _this.sourceChannelCid,
      _this.sourceMessageId,
      _this.status,
      _this.taskId,
      _this.truncated,
    );
  }

  @override
  String toString() {
    final _this = this as ChannelForkSummary;
    return 'ChannelForkSummary(channelCid: ${_this.channelCid}, copiedMessageCount: ${_this.copiedMessageCount}, createdAt: ${_this.createdAt}, failedReason: ${_this.failedReason}, oldestSourceMessageId: ${_this.oldestSourceMessageId}, sourceChannelCid: ${_this.sourceChannelCid}, sourceMessageId: ${_this.sourceMessageId}, status: ${_this.status}, taskId: ${_this.taskId}, truncated: ${_this.truncated})';
  }
}

/// @nodoc
abstract mixin class $ChannelForkSummaryCopyWith<$Res> {
  factory $ChannelForkSummaryCopyWith(
    ChannelForkSummary value,
    $Res Function(ChannelForkSummary) _then,
  ) = _$ChannelForkSummaryCopyWithImpl;
  @useResult
  $Res call({
    String channelCid,
    int copiedMessageCount,
    DateTime createdAt,
    String? failedReason,
    String? oldestSourceMessageId,
    String sourceChannelCid,
    String sourceMessageId,
    String status,
    String? taskId,
    bool? truncated,
  });
}

/// @nodoc
class _$ChannelForkSummaryCopyWithImpl<$Res>
    implements $ChannelForkSummaryCopyWith<$Res> {
  _$ChannelForkSummaryCopyWithImpl(this._self, this._then);

  final ChannelForkSummary _self;
  final $Res Function(ChannelForkSummary) _then;

  /// Create a copy of ChannelForkSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channelCid = null,
    Object? copiedMessageCount = null,
    Object? createdAt = null,
    Object? failedReason = freezed,
    Object? oldestSourceMessageId = freezed,
    Object? sourceChannelCid = null,
    Object? sourceMessageId = null,
    Object? status = null,
    Object? taskId = freezed,
    Object? truncated = freezed,
  }) {
    return _then(
      ChannelForkSummary(
        channelCid: null == channelCid
            ? _self.channelCid
            : channelCid // ignore: cast_nullable_to_non_nullable
                  as String,
        copiedMessageCount: null == copiedMessageCount
            ? _self.copiedMessageCount
            : copiedMessageCount // ignore: cast_nullable_to_non_nullable
                  as int,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        failedReason: freezed == failedReason
            ? _self.failedReason
            : failedReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        oldestSourceMessageId: freezed == oldestSourceMessageId
            ? _self.oldestSourceMessageId
            : oldestSourceMessageId // ignore: cast_nullable_to_non_nullable
                  as String?,
        sourceChannelCid: null == sourceChannelCid
            ? _self.sourceChannelCid
            : sourceChannelCid // ignore: cast_nullable_to_non_nullable
                  as String,
        sourceMessageId: null == sourceMessageId
            ? _self.sourceMessageId
            : sourceMessageId // ignore: cast_nullable_to_non_nullable
                  as String,
        status: null == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        taskId: freezed == taskId
            ? _self.taskId
            : taskId // ignore: cast_nullable_to_non_nullable
                  as String?,
        truncated: freezed == truncated
            ? _self.truncated
            : truncated // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
