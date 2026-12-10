// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hls_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HLSSettingsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as HLSSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HLSSettingsResponse &&
            (identical(other.autoOn, _this.autoOn) ||
                other.autoOn == _this.autoOn) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            const DeepCollectionEquality().equals(
              other.qualityTracks,
              _this.qualityTracks,
            ));
  }

  @override
  int get hashCode {
    final _this = this as HLSSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.autoOn,
      _this.enabled,
      const DeepCollectionEquality().hash(_this.qualityTracks),
    );
  }

  @override
  String toString() {
    final _this = this as HLSSettingsResponse;
    return 'HLSSettingsResponse(autoOn: ${_this.autoOn}, enabled: ${_this.enabled}, qualityTracks: ${_this.qualityTracks})';
  }
}
