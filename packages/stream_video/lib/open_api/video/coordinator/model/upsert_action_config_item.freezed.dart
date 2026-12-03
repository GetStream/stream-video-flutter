// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upsert_action_config_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpsertActionConfigItem {
  /// Create a copy of UpsertActionConfigItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpsertActionConfigItemCopyWith<UpsertActionConfigItem> get copyWith =>
      _$UpsertActionConfigItemCopyWithImpl<UpsertActionConfigItem>(
        this as UpsertActionConfigItem,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UpsertActionConfigItem;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpsertActionConfigItem &&
            (identical(other.action, _this.action) ||
                other.action == _this.action) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.entityType, _this.entityType) ||
                other.entityType == _this.entityType) &&
            (identical(other.icon, _this.icon) || other.icon == _this.icon) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.order, _this.order) ||
                other.order == _this.order) &&
            (identical(other.queueType, _this.queueType) ||
                other.queueType == _this.queueType));
  }

  @override
  int get hashCode {
    final _this = this as UpsertActionConfigItem;
    return Object.hash(
      runtimeType,
      _this.action,
      const DeepCollectionEquality().hash(_this.custom),
      _this.description,
      _this.entityType,
      _this.icon,
      _this.id,
      _this.order,
      _this.queueType,
    );
  }

  @override
  String toString() {
    final _this = this as UpsertActionConfigItem;
    return 'UpsertActionConfigItem(action: ${_this.action}, custom: ${_this.custom}, description: ${_this.description}, entityType: ${_this.entityType}, icon: ${_this.icon}, id: ${_this.id}, order: ${_this.order}, queueType: ${_this.queueType})';
  }
}

/// @nodoc
abstract mixin class $UpsertActionConfigItemCopyWith<$Res> {
  factory $UpsertActionConfigItemCopyWith(
    UpsertActionConfigItem value,
    $Res Function(UpsertActionConfigItem) _then,
  ) = _$UpsertActionConfigItemCopyWithImpl;
  @useResult
  $Res call({
    String action,
    Map<String, Object?>? custom,
    String? description,
    String entityType,
    String? icon,
    String? id,
    int order,
    String? queueType,
  });
}

/// @nodoc
class _$UpsertActionConfigItemCopyWithImpl<$Res>
    implements $UpsertActionConfigItemCopyWith<$Res> {
  _$UpsertActionConfigItemCopyWithImpl(this._self, this._then);

  final UpsertActionConfigItem _self;
  final $Res Function(UpsertActionConfigItem) _then;

  /// Create a copy of UpsertActionConfigItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? action = null,
    Object? custom = freezed,
    Object? description = freezed,
    Object? entityType = null,
    Object? icon = freezed,
    Object? id = freezed,
    Object? order = null,
    Object? queueType = freezed,
  }) {
    return _then(
      UpsertActionConfigItem(
        action: null == action
            ? _self.action
            : action // ignore: cast_nullable_to_non_nullable
                  as String,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        entityType: null == entityType
            ? _self.entityType
            : entityType // ignore: cast_nullable_to_non_nullable
                  as String,
        icon: freezed == icon
            ? _self.icon
            : icon // ignore: cast_nullable_to_non_nullable
                  as String?,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        order: null == order
            ? _self.order
            : order // ignore: cast_nullable_to_non_nullable
                  as int,
        queueType: freezed == queueType
            ? _self.queueType
            : queueType // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
