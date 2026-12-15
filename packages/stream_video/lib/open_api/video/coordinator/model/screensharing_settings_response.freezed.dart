// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'screensharing_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScreensharingSettingsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as ScreensharingSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ScreensharingSettingsResponse &&
            (identical(
                  other.accessRequestEnabled,
                  _this.accessRequestEnabled,
                ) ||
                other.accessRequestEnabled == _this.accessRequestEnabled) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            (identical(other.targetResolution, _this.targetResolution) ||
                other.targetResolution == _this.targetResolution));
  }

  @override
  int get hashCode {
    final _this = this as ScreensharingSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.accessRequestEnabled,
      _this.enabled,
      _this.targetResolution,
    );
  }

  @override
  String toString() {
    final _this = this as ScreensharingSettingsResponse;
    return 'ScreensharingSettingsResponse(accessRequestEnabled: ${_this.accessRequestEnabled}, enabled: ${_this.enabled}, targetResolution: ${_this.targetResolution})';
  }
}
