// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_state_response_fields.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStateResponseFields {
  @override
  bool operator ==(Object other) {
    final _this = this as CallStateResponseFields;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStateResponseFields &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.membership, _this.membership) ||
                other.membership == _this.membership) &&
            const DeepCollectionEquality().equals(
              other.ownCapabilities,
              _this.ownCapabilities,
            ));
  }

  @override
  int get hashCode {
    final _this = this as CallStateResponseFields;
    return Object.hash(
      runtimeType,
      _this.call,
      const DeepCollectionEquality().hash(_this.members),
      _this.membership,
      const DeepCollectionEquality().hash(_this.ownCapabilities),
    );
  }

  @override
  String toString() {
    final _this = this as CallStateResponseFields;
    return 'CallStateResponseFields(call: ${_this.call}, members: ${_this.members}, membership: ${_this.membership}, ownCapabilities: ${_this.ownCapabilities})';
  }
}
