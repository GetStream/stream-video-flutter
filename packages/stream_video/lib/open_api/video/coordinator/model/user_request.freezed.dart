// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserRequest {
  /// Create a copy of UserRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserRequestCopyWith<UserRequest> get copyWith =>
      _$UserRequestCopyWithImpl<UserRequest>(this as UserRequest, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as UserRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserRequest &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.image, _this.image) ||
                other.image == _this.image) &&
            (identical(other.invisible, _this.invisible) ||
                other.invisible == _this.invisible) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.privacySettings, _this.privacySettings) ||
                other.privacySettings == _this.privacySettings));
  }

  @override
  int get hashCode {
    final _this = this as UserRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.custom),
      _this.id,
      _this.image,
      _this.invisible,
      _this.language,
      _this.name,
      _this.privacySettings,
    );
  }

  @override
  String toString() {
    final _this = this as UserRequest;
    return 'UserRequest(custom: ${_this.custom}, id: ${_this.id}, image: ${_this.image}, invisible: ${_this.invisible}, language: ${_this.language}, name: ${_this.name}, privacySettings: ${_this.privacySettings})';
  }
}

/// @nodoc
abstract mixin class $UserRequestCopyWith<$Res> {
  factory $UserRequestCopyWith(
    UserRequest value,
    $Res Function(UserRequest) _then,
  ) = _$UserRequestCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?>? custom,
    String id,
    String? image,
    bool? invisible,
    String? language,
    String? name,
    PrivacySettingsResponse? privacySettings,
  });
}

/// @nodoc
class _$UserRequestCopyWithImpl<$Res> implements $UserRequestCopyWith<$Res> {
  _$UserRequestCopyWithImpl(this._self, this._then);

  final UserRequest _self;
  final $Res Function(UserRequest) _then;

  /// Create a copy of UserRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? custom = freezed,
    Object? id = null,
    Object? image = freezed,
    Object? invisible = freezed,
    Object? language = freezed,
    Object? name = freezed,
    Object? privacySettings = freezed,
  }) {
    return _then(
      UserRequest(
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        image: freezed == image
            ? _self.image
            : image // ignore: cast_nullable_to_non_nullable
                  as String?,
        invisible: freezed == invisible
            ? _self.invisible
            : invisible // ignore: cast_nullable_to_non_nullable
                  as bool?,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
        name: freezed == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String?,
        privacySettings: freezed == privacySettings
            ? _self.privacySettings
            : privacySettings // ignore: cast_nullable_to_non_nullable
                  as PrivacySettingsResponse?,
      ),
    );
  }
}
