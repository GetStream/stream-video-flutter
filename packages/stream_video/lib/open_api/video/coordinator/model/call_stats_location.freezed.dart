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
  /// Create a copy of CallStatsLocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallStatsLocationCopyWith<CallStatsLocation> get copyWith =>
      _$CallStatsLocationCopyWithImpl<CallStatsLocation>(
        this as CallStatsLocation,
        _$identity,
      );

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

/// @nodoc
abstract mixin class $CallStatsLocationCopyWith<$Res> {
  factory $CallStatsLocationCopyWith(
    CallStatsLocation value,
    $Res Function(CallStatsLocation) _then,
  ) = _$CallStatsLocationCopyWithImpl;
  @useResult
  $Res call({
    int? accuracyRadiusMeters,
    String? city,
    String? continent,
    String? country,
    String? countryIsoCode,
    double? latitude,
    double? longitude,
    String? subdivision,
  });
}

/// @nodoc
class _$CallStatsLocationCopyWithImpl<$Res>
    implements $CallStatsLocationCopyWith<$Res> {
  _$CallStatsLocationCopyWithImpl(this._self, this._then);

  final CallStatsLocation _self;
  final $Res Function(CallStatsLocation) _then;

  /// Create a copy of CallStatsLocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accuracyRadiusMeters = freezed,
    Object? city = freezed,
    Object? continent = freezed,
    Object? country = freezed,
    Object? countryIsoCode = freezed,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? subdivision = freezed,
  }) {
    return _then(
      CallStatsLocation(
        accuracyRadiusMeters: freezed == accuracyRadiusMeters
            ? _self.accuracyRadiusMeters
            : accuracyRadiusMeters // ignore: cast_nullable_to_non_nullable
                  as int?,
        city: freezed == city
            ? _self.city
            : city // ignore: cast_nullable_to_non_nullable
                  as String?,
        continent: freezed == continent
            ? _self.continent
            : continent // ignore: cast_nullable_to_non_nullable
                  as String?,
        country: freezed == country
            ? _self.country
            : country // ignore: cast_nullable_to_non_nullable
                  as String?,
        countryIsoCode: freezed == countryIsoCode
            ? _self.countryIsoCode
            : countryIsoCode // ignore: cast_nullable_to_non_nullable
                  as String?,
        latitude: freezed == latitude
            ? _self.latitude
            : latitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        longitude: freezed == longitude
            ? _self.longitude
            : longitude // ignore: cast_nullable_to_non_nullable
                  as double?,
        subdivision: freezed == subdivision
            ? _self.subdivision
            : subdivision // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
