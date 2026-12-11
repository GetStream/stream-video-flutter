// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_stats_location.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStatsLocation {
  @override
  bool operator ==(Object other) {
    final _this = this as CallStatsLocation;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStatsLocation &&
            (identical(
                  other.accuracyRadiusMeters,
                  _this.accuracyRadiusMeters,
                ) ||
                other.accuracyRadiusMeters == _this.accuracyRadiusMeters) &&
            (identical(other.city, _this.city) || other.city == _this.city) &&
            (identical(other.continent, _this.continent) ||
                other.continent == _this.continent) &&
            (identical(other.country, _this.country) ||
                other.country == _this.country) &&
            (identical(other.countryIsoCode, _this.countryIsoCode) ||
                other.countryIsoCode == _this.countryIsoCode) &&
            (identical(other.latitude, _this.latitude) ||
                other.latitude == _this.latitude) &&
            (identical(other.longitude, _this.longitude) ||
                other.longitude == _this.longitude) &&
            (identical(other.subdivision, _this.subdivision) ||
                other.subdivision == _this.subdivision));
  }

  @override
  int get hashCode {
    final _this = this as CallStatsLocation;
    return Object.hash(
      runtimeType,
      _this.accuracyRadiusMeters,
      _this.city,
      _this.continent,
      _this.country,
      _this.countryIsoCode,
      _this.latitude,
      _this.longitude,
      _this.subdivision,
    );
  }

  @override
  String toString() {
    final _this = this as CallStatsLocation;
    return 'CallStatsLocation(accuracyRadiusMeters: ${_this.accuracyRadiusMeters}, city: ${_this.city}, continent: ${_this.continent}, country: ${_this.country}, countryIsoCode: ${_this.countryIsoCode}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, subdivision: ${_this.subdivision})';
  }
}
