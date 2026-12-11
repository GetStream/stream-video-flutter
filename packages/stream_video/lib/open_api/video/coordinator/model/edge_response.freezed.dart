// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edge_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EdgeResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as EdgeResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EdgeResponse &&
            (identical(other.continentCode, _this.continentCode) ||
                other.continentCode == _this.continentCode) &&
            (identical(other.countryIsoCode, _this.countryIsoCode) ||
                other.countryIsoCode == _this.countryIsoCode) &&
            (identical(other.green, _this.green) ||
                other.green == _this.green) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.latencyTestUrl, _this.latencyTestUrl) ||
                other.latencyTestUrl == _this.latencyTestUrl) &&
            (identical(other.latitude, _this.latitude) ||
                other.latitude == _this.latitude) &&
            (identical(other.longitude, _this.longitude) ||
                other.longitude == _this.longitude) &&
            (identical(other.red, _this.red) || other.red == _this.red) &&
            (identical(other.subdivisionIsoCode, _this.subdivisionIsoCode) ||
                other.subdivisionIsoCode == _this.subdivisionIsoCode) &&
            (identical(other.yellow, _this.yellow) ||
                other.yellow == _this.yellow));
  }

  @override
  int get hashCode {
    final _this = this as EdgeResponse;
    return Object.hash(
      runtimeType,
      _this.continentCode,
      _this.countryIsoCode,
      _this.green,
      _this.id,
      _this.latencyTestUrl,
      _this.latitude,
      _this.longitude,
      _this.red,
      _this.subdivisionIsoCode,
      _this.yellow,
    );
  }

  @override
  String toString() {
    final _this = this as EdgeResponse;
    return 'EdgeResponse(continentCode: ${_this.continentCode}, countryIsoCode: ${_this.countryIsoCode}, green: ${_this.green}, id: ${_this.id}, latencyTestUrl: ${_this.latencyTestUrl}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, red: ${_this.red}, subdivisionIsoCode: ${_this.subdivisionIsoCode}, yellow: ${_this.yellow})';
  }
}
