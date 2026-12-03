// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'segments.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Segments {
  /// Create a copy of Segments
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SegmentsCopyWith<Segments> get copyWith =>
      _$SegmentsCopyWithImpl<Segments>(this as Segments, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Segments;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Segments &&
            const DeepCollectionEquality().equals(
              other.byBrowser,
              _this.byBrowser,
            ) &&
            const DeepCollectionEquality().equals(
              other.byCountry,
              _this.byCountry,
            ) &&
            (identical(other.byCountryReason, _this.byCountryReason) ||
                other.byCountryReason == _this.byCountryReason) &&
            const DeepCollectionEquality().equals(
              other.byDeliveryZone,
              _this.byDeliveryZone,
            ) &&
            const DeepCollectionEquality().equals(other.byOs, _this.byOs) &&
            const DeepCollectionEquality().equals(other.bySdk, _this.bySdk));
  }

  @override
  int get hashCode {
    final _this = this as Segments;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.byBrowser),
      const DeepCollectionEquality().hash(_this.byCountry),
      _this.byCountryReason,
      const DeepCollectionEquality().hash(_this.byDeliveryZone),
      const DeepCollectionEquality().hash(_this.byOs),
      const DeepCollectionEquality().hash(_this.bySdk),
    );
  }

  @override
  String toString() {
    final _this = this as Segments;
    return 'Segments(byBrowser: ${_this.byBrowser}, byCountry: ${_this.byCountry}, byCountryReason: ${_this.byCountryReason}, byDeliveryZone: ${_this.byDeliveryZone}, byOs: ${_this.byOs}, bySdk: ${_this.bySdk})';
  }
}

/// @nodoc
abstract mixin class $SegmentsCopyWith<$Res> {
  factory $SegmentsCopyWith(Segments value, $Res Function(Segments) _then) =
      _$SegmentsCopyWithImpl;
  @useResult
  $Res call({
    List<BroadcastSegment> byBrowser,
    List<BroadcastSegment> byCountry,
    String byCountryReason,
    List<DeliveryZoneSegment> byDeliveryZone,
    List<BroadcastSegment> byOs,
    List<BroadcastSegment> bySdk,
  });
}

/// @nodoc
class _$SegmentsCopyWithImpl<$Res> implements $SegmentsCopyWith<$Res> {
  _$SegmentsCopyWithImpl(this._self, this._then);

  final Segments _self;
  final $Res Function(Segments) _then;

  /// Create a copy of Segments
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? byBrowser = null,
    Object? byCountry = null,
    Object? byCountryReason = null,
    Object? byDeliveryZone = null,
    Object? byOs = null,
    Object? bySdk = null,
  }) {
    return _then(
      Segments(
        byBrowser: null == byBrowser
            ? _self.byBrowser
            : byBrowser // ignore: cast_nullable_to_non_nullable
                  as List<BroadcastSegment>,
        byCountry: null == byCountry
            ? _self.byCountry
            : byCountry // ignore: cast_nullable_to_non_nullable
                  as List<BroadcastSegment>,
        byCountryReason: null == byCountryReason
            ? _self.byCountryReason
            : byCountryReason // ignore: cast_nullable_to_non_nullable
                  as String,
        byDeliveryZone: null == byDeliveryZone
            ? _self.byDeliveryZone
            : byDeliveryZone // ignore: cast_nullable_to_non_nullable
                  as List<DeliveryZoneSegment>,
        byOs: null == byOs
            ? _self.byOs
            : byOs // ignore: cast_nullable_to_non_nullable
                  as List<BroadcastSegment>,
        bySdk: null == bySdk
            ? _self.bySdk
            : bySdk // ignore: cast_nullable_to_non_nullable
                  as List<BroadcastSegment>,
      ),
    );
  }
}
