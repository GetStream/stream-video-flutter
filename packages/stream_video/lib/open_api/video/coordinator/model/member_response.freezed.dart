// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MemberResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as MemberResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MemberResponse &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            (identical(other.role, _this.role) || other.role == _this.role) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as MemberResponse;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deletedAt,
      _this.role,
      _this.updatedAt,
      _this.user,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as MemberResponse;
    return 'MemberResponse(createdAt: ${_this.createdAt}, custom: ${_this.custom}, deletedAt: ${_this.deletedAt}, role: ${_this.role}, updatedAt: ${_this.updatedAt}, user: ${_this.user}, userId: ${_this.userId})';
  }
}
