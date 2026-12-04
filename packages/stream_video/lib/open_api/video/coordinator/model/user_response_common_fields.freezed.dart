// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_response_common_fields.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserResponseCommonFields {
  /// Create a copy of UserResponseCommonFields
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserResponseCommonFieldsCopyWith<UserResponseCommonFields> get copyWith =>
      _$UserResponseCommonFieldsCopyWithImpl<UserResponseCommonFields>(
        this as UserResponseCommonFields,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserResponseCommonFields;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserResponseCommonFields &&
            (identical(other.avgResponseTime, _this.avgResponseTime) ||
                other.avgResponseTime == _this.avgResponseTime) &&
            (identical(other.banned, _this.banned) ||
                other.banned == _this.banned) &&
            const DeepCollectionEquality().equals(
              other.blockedUserIds,
              _this.blockedUserIds,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deactivatedAt, _this.deactivatedAt) ||
                other.deactivatedAt == _this.deactivatedAt) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.image, _this.image) ||
                other.image == _this.image) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.lastActive, _this.lastActive) ||
                other.lastActive == _this.lastActive) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.online, _this.online) ||
                other.online == _this.online) &&
            (identical(other.role, _this.role) || other.role == _this.role) &&
            const DeepCollectionEquality().equals(other.teams, _this.teams) &&
            const DeepCollectionEquality().equals(
              other.teamsRole,
              _this.teamsRole,
            ) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @override
  int get hashCode {
    final _this = this as UserResponseCommonFields;
    return Object.hash(
      runtimeType,
      _this.avgResponseTime,
      _this.banned,
      const DeepCollectionEquality().hash(_this.blockedUserIds),
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deactivatedAt,
      _this.deletedAt,
      _this.id,
      _this.image,
      _this.language,
      _this.lastActive,
      _this.name,
      _this.online,
      _this.role,
      const DeepCollectionEquality().hash(_this.teams),
      const DeepCollectionEquality().hash(_this.teamsRole),
      _this.updatedAt,
    );
  }

  @override
  String toString() {
    final _this = this as UserResponseCommonFields;
    return 'UserResponseCommonFields(avgResponseTime: ${_this.avgResponseTime}, banned: ${_this.banned}, blockedUserIds: ${_this.blockedUserIds}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, deactivatedAt: ${_this.deactivatedAt}, deletedAt: ${_this.deletedAt}, id: ${_this.id}, image: ${_this.image}, language: ${_this.language}, lastActive: ${_this.lastActive}, name: ${_this.name}, online: ${_this.online}, role: ${_this.role}, teams: ${_this.teams}, teamsRole: ${_this.teamsRole}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $UserResponseCommonFieldsCopyWith<$Res> {
  factory $UserResponseCommonFieldsCopyWith(
    UserResponseCommonFields value,
    $Res Function(UserResponseCommonFields) _then,
  ) = _$UserResponseCommonFieldsCopyWithImpl;
  @useResult
  $Res call({
    int? avgResponseTime,
    bool banned,
    List<String> blockedUserIds,
    DateTime createdAt,
    Map<String, Object?> custom,
    DateTime? deactivatedAt,
    DateTime? deletedAt,
    String id,
    String? image,
    String language,
    DateTime? lastActive,
    String? name,
    bool online,
    String role,
    List<String> teams,
    Map<String, String>? teamsRole,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$UserResponseCommonFieldsCopyWithImpl<$Res>
    implements $UserResponseCommonFieldsCopyWith<$Res> {
  _$UserResponseCommonFieldsCopyWithImpl(this._self, this._then);

  final UserResponseCommonFields _self;
  final $Res Function(UserResponseCommonFields) _then;

  /// Create a copy of UserResponseCommonFields
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? avgResponseTime = freezed,
    Object? banned = null,
    Object? blockedUserIds = null,
    Object? createdAt = null,
    Object? custom = null,
    Object? deactivatedAt = freezed,
    Object? deletedAt = freezed,
    Object? id = null,
    Object? image = freezed,
    Object? language = null,
    Object? lastActive = freezed,
    Object? name = freezed,
    Object? online = null,
    Object? role = null,
    Object? teams = null,
    Object? teamsRole = freezed,
    Object? updatedAt = null,
  }) {
    return _then(
      UserResponseCommonFields(
        avgResponseTime: freezed == avgResponseTime
            ? _self.avgResponseTime
            : avgResponseTime // ignore: cast_nullable_to_non_nullable
                  as int?,
        banned: null == banned
            ? _self.banned
            : banned // ignore: cast_nullable_to_non_nullable
                  as bool,
        blockedUserIds: null == blockedUserIds
            ? _self.blockedUserIds
            : blockedUserIds // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        deactivatedAt: freezed == deactivatedAt
            ? _self.deactivatedAt
            : deactivatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        deletedAt: freezed == deletedAt
            ? _self.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        image: freezed == image
            ? _self.image
            : image // ignore: cast_nullable_to_non_nullable
                  as String?,
        language: null == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String,
        lastActive: freezed == lastActive
            ? _self.lastActive
            : lastActive // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        name: freezed == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String?,
        online: null == online
            ? _self.online
            : online // ignore: cast_nullable_to_non_nullable
                  as bool,
        role: null == role
            ? _self.role
            : role // ignore: cast_nullable_to_non_nullable
                  as String,
        teams: null == teams
            ? _self.teams
            : teams // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        teamsRole: freezed == teamsRole
            ? _self.teamsRole
            : teamsRole // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}
