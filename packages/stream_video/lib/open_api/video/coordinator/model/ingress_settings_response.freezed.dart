// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ingress_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IngressSettingsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as IngressSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IngressSettingsResponse &&
            (identical(
                  other.audioEncodingOptions,
                  _this.audioEncodingOptions,
                ) ||
                other.audioEncodingOptions == _this.audioEncodingOptions) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            const DeepCollectionEquality().equals(
              other.videoEncodingOptions,
              _this.videoEncodingOptions,
            ));
  }

  @override
  int get hashCode {
    final _this = this as IngressSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.audioEncodingOptions,
      _this.enabled,
      const DeepCollectionEquality().hash(_this.videoEncodingOptions),
    );
  }

  @override
  String toString() {
    final _this = this as IngressSettingsResponse;
    return 'IngressSettingsResponse(audioEncodingOptions: ${_this.audioEncodingOptions}, enabled: ${_this.enabled}, videoEncodingOptions: ${_this.videoEncodingOptions})';
  }
}
