// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moderation_queue_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ModerationQueueResponse {
  /// Create a copy of ModerationQueueResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ModerationQueueResponseCopyWith<ModerationQueueResponse> get copyWith =>
      _$ModerationQueueResponseCopyWithImpl<ModerationQueueResponse>(
        this as ModerationQueueResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ModerationQueueResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ModerationQueueResponse &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.createdBy, _this.createdBy) ||
                other.createdBy == _this.createdBy) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            const DeepCollectionEquality().equals(
              other.filters,
              _this.filters,
            ) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.itemCount, _this.itemCount) ||
                other.itemCount == _this.itemCount) &&
            (identical(other.itemCountCapped, _this.itemCountCapped) ||
                other.itemCountCapped == _this.itemCountCapped) &&
            (identical(other.itemCountPending, _this.itemCountPending) ||
                other.itemCountPending == _this.itemCountPending) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            const DeepCollectionEquality().equals(other.sort, _this.sort) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @override
  int get hashCode {
    final _this = this as ModerationQueueResponse;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      _this.createdBy,
      _this.description,
      const DeepCollectionEquality().hash(_this.filters),
      _this.id,
      _this.itemCount,
      _this.itemCountCapped,
      _this.itemCountPending,
      _this.name,
      const DeepCollectionEquality().hash(_this.sort),
      _this.type,
      _this.updatedAt,
    );
  }

  @override
  String toString() {
    final _this = this as ModerationQueueResponse;
    return 'ModerationQueueResponse(createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, description: ${_this.description}, filters: ${_this.filters}, id: ${_this.id}, itemCount: ${_this.itemCount}, itemCountCapped: ${_this.itemCountCapped}, itemCountPending: ${_this.itemCountPending}, name: ${_this.name}, sort: ${_this.sort}, type: ${_this.type}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $ModerationQueueResponseCopyWith<$Res> {
  factory $ModerationQueueResponseCopyWith(
    ModerationQueueResponse value,
    $Res Function(ModerationQueueResponse) _then,
  ) = _$ModerationQueueResponseCopyWithImpl;
  @useResult
  $Res call({
    DateTime createdAt,
    String createdBy,
    String description,
    Map<String, Object?> filters,
    String id,
    int itemCount,
    bool itemCountCapped,
    bool itemCountPending,
    String name,
    List<Map<String, Object?>> sort,
    String type,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$ModerationQueueResponseCopyWithImpl<$Res>
    implements $ModerationQueueResponseCopyWith<$Res> {
  _$ModerationQueueResponseCopyWithImpl(this._self, this._then);

  final ModerationQueueResponse _self;
  final $Res Function(ModerationQueueResponse) _then;

  /// Create a copy of ModerationQueueResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? createdAt = null,
    Object? createdBy = null,
    Object? description = null,
    Object? filters = null,
    Object? id = null,
    Object? itemCount = null,
    Object? itemCountCapped = null,
    Object? itemCountPending = null,
    Object? name = null,
    Object? sort = null,
    Object? type = null,
    Object? updatedAt = null,
  }) {
    return _then(
      ModerationQueueResponse(
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdBy: null == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        filters: null == filters
            ? _self.filters
            : filters // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        itemCount: null == itemCount
            ? _self.itemCount
            : itemCount // ignore: cast_nullable_to_non_nullable
                  as int,
        itemCountCapped: null == itemCountCapped
            ? _self.itemCountCapped
            : itemCountCapped // ignore: cast_nullable_to_non_nullable
                  as bool,
        itemCountPending: null == itemCountPending
            ? _self.itemCountPending
            : itemCountPending // ignore: cast_nullable_to_non_nullable
                  as bool,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        sort: null == sort
            ? _self.sort
            : sort // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, Object?>>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}
