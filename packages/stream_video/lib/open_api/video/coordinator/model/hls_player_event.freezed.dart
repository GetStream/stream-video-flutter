// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hls_player_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HLSPlayerEvent {
  @override
  bool operator ==(Object other) {
    final _this = this as HLSPlayerEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HLSPlayerEvent &&
            const DeepCollectionEquality().equals(other.data, _this.data) &&
            (identical(other.timestamp, _this.timestamp) ||
                other.timestamp == _this.timestamp) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as HLSPlayerEvent;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.data),
      _this.timestamp,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as HLSPlayerEvent;
    return 'HLSPlayerEvent(data: ${_this.data}, timestamp: ${_this.timestamp}, type: ${_this.type})';
  }
}
