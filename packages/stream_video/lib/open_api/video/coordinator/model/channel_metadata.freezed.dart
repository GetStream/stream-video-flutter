// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_metadata.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChannelMetadata {
  /// Create a copy of ChannelMetadata
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChannelMetadataCopyWith<ChannelMetadata> get copyWith =>
      _$ChannelMetadataCopyWithImpl<ChannelMetadata>(
        this as ChannelMetadata,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChannelMetadata;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChannelMetadata &&
            (identical(other.cid, _this.cid) || other.cid == _this.cid) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.lastMessageAt, _this.lastMessageAt) ||
                other.lastMessageAt == _this.lastMessageAt) &&
            (identical(other.memberCount, _this.memberCount) ||
                other.memberCount == _this.memberCount) &&
            (identical(other.messageCount, _this.messageCount) ||
                other.messageCount == _this.messageCount) &&
            (identical(other.pushLevel, _this.pushLevel) ||
                other.pushLevel == _this.pushLevel) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as ChannelMetadata;
    return Object.hash(
      runtimeType,
      _this.cid,
      const DeepCollectionEquality().hash(_this.custom),
      _this.id,
      _this.lastMessageAt,
      _this.memberCount,
      _this.messageCount,
      _this.pushLevel,
      _this.team,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as ChannelMetadata;
    return 'ChannelMetadata(cid: ${_this.cid}, custom: ${_this.custom}, id: ${_this.id}, lastMessageAt: ${_this.lastMessageAt}, memberCount: ${_this.memberCount}, messageCount: ${_this.messageCount}, pushLevel: ${_this.pushLevel}, team: ${_this.team}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $ChannelMetadataCopyWith<$Res> {
  factory $ChannelMetadataCopyWith(
    ChannelMetadata value,
    $Res Function(ChannelMetadata) _then,
  ) = _$ChannelMetadataCopyWithImpl;
  @useResult
  $Res call({
    String cid,
    Map<String, Object?> custom,
    String id,
    DateTime? lastMessageAt,
    int? memberCount,
    int? messageCount,
    PushLevel? pushLevel,
    String? team,
    String type,
  });
}

/// @nodoc
class _$ChannelMetadataCopyWithImpl<$Res>
    implements $ChannelMetadataCopyWith<$Res> {
  _$ChannelMetadataCopyWithImpl(this._self, this._then);

  final ChannelMetadata _self;
  final $Res Function(ChannelMetadata) _then;

  /// Create a copy of ChannelMetadata
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? cid = null,
    Object? custom = null,
    Object? id = null,
    Object? lastMessageAt = freezed,
    Object? memberCount = freezed,
    Object? messageCount = freezed,
    Object? pushLevel = freezed,
    Object? team = freezed,
    Object? type = null,
  }) {
    return _then(
      ChannelMetadata(
        cid: null == cid
            ? _self.cid
            : cid // ignore: cast_nullable_to_non_nullable
                  as String,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        lastMessageAt: freezed == lastMessageAt
            ? _self.lastMessageAt
            : lastMessageAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        memberCount: freezed == memberCount
            ? _self.memberCount
            : memberCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        messageCount: freezed == messageCount
            ? _self.messageCount
            : messageCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        pushLevel: freezed == pushLevel
            ? _self.pushLevel
            : pushLevel // ignore: cast_nullable_to_non_nullable
                  as PushLevel?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
