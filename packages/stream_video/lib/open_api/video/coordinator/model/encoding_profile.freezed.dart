// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'encoding_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EncodingProfile {
  /// Create a copy of EncodingProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EncodingProfileCopyWith<EncodingProfile> get copyWith =>
      _$EncodingProfileCopyWithImpl<EncodingProfile>(
        this as EncodingProfile,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as EncodingProfile;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EncodingProfile &&
            (identical(other.avgSendKbps, _this.avgSendKbps) ||
                other.avgSendKbps == _this.avgSendKbps) &&
            (identical(other.codec, _this.codec) ||
                other.codec == _this.codec) &&
            (identical(other.encoderImpl, _this.encoderImpl) ||
                other.encoderImpl == _this.encoderImpl) &&
            (identical(other.fpsP10, _this.fpsP10) ||
                other.fpsP10 == _this.fpsP10) &&
            (identical(other.fpsP50, _this.fpsP50) ||
                other.fpsP50 == _this.fpsP50) &&
            (identical(other.getstatsSnapshots, _this.getstatsSnapshots) ||
                other.getstatsSnapshots == _this.getstatsSnapshots) &&
            (identical(other.hardwareEncode, _this.hardwareEncode) ||
                other.hardwareEncode == _this.hardwareEncode) &&
            (identical(other.ladderType, _this.ladderType) ||
                other.ladderType == _this.ladderType) &&
            (identical(other.powerEfficient, _this.powerEfficient) ||
                other.powerEfficient == _this.powerEfficient) &&
            const DeepCollectionEquality().equals(
              other.qualityLimitationDurationsS,
              _this.qualityLimitationDurationsS,
            ) &&
            const DeepCollectionEquality().equals(
              other.qualityLimitationSamples,
              _this.qualityLimitationSamples,
            ) &&
            (identical(other.resolution, _this.resolution) ||
                other.resolution == _this.resolution) &&
            (identical(other.simulcastLayers, _this.simulcastLayers) ||
                other.simulcastLayers == _this.simulcastLayers) &&
            (identical(other.sourceFile, _this.sourceFile) ||
                other.sourceFile == _this.sourceFile) &&
            const DeepCollectionEquality().equals(
              other.svcModes,
              _this.svcModes,
            ));
  }

  @override
  int get hashCode {
    final _this = this as EncodingProfile;
    return Object.hash(
      runtimeType,
      _this.avgSendKbps,
      _this.codec,
      _this.encoderImpl,
      _this.fpsP10,
      _this.fpsP50,
      _this.getstatsSnapshots,
      _this.hardwareEncode,
      _this.ladderType,
      _this.powerEfficient,
      const DeepCollectionEquality().hash(_this.qualityLimitationDurationsS),
      const DeepCollectionEquality().hash(_this.qualityLimitationSamples),
      _this.resolution,
      _this.simulcastLayers,
      _this.sourceFile,
      const DeepCollectionEquality().hash(_this.svcModes),
    );
  }

  @override
  String toString() {
    final _this = this as EncodingProfile;
    return 'EncodingProfile(avgSendKbps: ${_this.avgSendKbps}, codec: ${_this.codec}, encoderImpl: ${_this.encoderImpl}, fpsP10: ${_this.fpsP10}, fpsP50: ${_this.fpsP50}, getstatsSnapshots: ${_this.getstatsSnapshots}, hardwareEncode: ${_this.hardwareEncode}, ladderType: ${_this.ladderType}, powerEfficient: ${_this.powerEfficient}, qualityLimitationDurationsS: ${_this.qualityLimitationDurationsS}, qualityLimitationSamples: ${_this.qualityLimitationSamples}, resolution: ${_this.resolution}, simulcastLayers: ${_this.simulcastLayers}, sourceFile: ${_this.sourceFile}, svcModes: ${_this.svcModes})';
  }
}

/// @nodoc
abstract mixin class $EncodingProfileCopyWith<$Res> {
  factory $EncodingProfileCopyWith(
    EncodingProfile value,
    $Res Function(EncodingProfile) _then,
  ) = _$EncodingProfileCopyWithImpl;
  @useResult
  $Res call({
    int? avgSendKbps,
    String? codec,
    String? encoderImpl,
    int? fpsP10,
    int? fpsP50,
    int getstatsSnapshots,
    bool? hardwareEncode,
    String? ladderType,
    bool? powerEfficient,
    Map<String, int> qualityLimitationDurationsS,
    Map<String, int> qualityLimitationSamples,
    String? resolution,
    int? simulcastLayers,
    String sourceFile,
    List<String> svcModes,
  });
}

/// @nodoc
class _$EncodingProfileCopyWithImpl<$Res>
    implements $EncodingProfileCopyWith<$Res> {
  _$EncodingProfileCopyWithImpl(this._self, this._then);

  final EncodingProfile _self;
  final $Res Function(EncodingProfile) _then;

  /// Create a copy of EncodingProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? avgSendKbps = freezed,
    Object? codec = freezed,
    Object? encoderImpl = freezed,
    Object? fpsP10 = freezed,
    Object? fpsP50 = freezed,
    Object? getstatsSnapshots = null,
    Object? hardwareEncode = freezed,
    Object? ladderType = freezed,
    Object? powerEfficient = freezed,
    Object? qualityLimitationDurationsS = null,
    Object? qualityLimitationSamples = null,
    Object? resolution = freezed,
    Object? simulcastLayers = freezed,
    Object? sourceFile = null,
    Object? svcModes = null,
  }) {
    return _then(
      EncodingProfile(
        avgSendKbps: freezed == avgSendKbps
            ? _self.avgSendKbps
            : avgSendKbps // ignore: cast_nullable_to_non_nullable
                  as int?,
        codec: freezed == codec
            ? _self.codec
            : codec // ignore: cast_nullable_to_non_nullable
                  as String?,
        encoderImpl: freezed == encoderImpl
            ? _self.encoderImpl
            : encoderImpl // ignore: cast_nullable_to_non_nullable
                  as String?,
        fpsP10: freezed == fpsP10
            ? _self.fpsP10
            : fpsP10 // ignore: cast_nullable_to_non_nullable
                  as int?,
        fpsP50: freezed == fpsP50
            ? _self.fpsP50
            : fpsP50 // ignore: cast_nullable_to_non_nullable
                  as int?,
        getstatsSnapshots: null == getstatsSnapshots
            ? _self.getstatsSnapshots
            : getstatsSnapshots // ignore: cast_nullable_to_non_nullable
                  as int,
        hardwareEncode: freezed == hardwareEncode
            ? _self.hardwareEncode
            : hardwareEncode // ignore: cast_nullable_to_non_nullable
                  as bool?,
        ladderType: freezed == ladderType
            ? _self.ladderType
            : ladderType // ignore: cast_nullable_to_non_nullable
                  as String?,
        powerEfficient: freezed == powerEfficient
            ? _self.powerEfficient
            : powerEfficient // ignore: cast_nullable_to_non_nullable
                  as bool?,
        qualityLimitationDurationsS: null == qualityLimitationDurationsS
            ? _self.qualityLimitationDurationsS
            : qualityLimitationDurationsS // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        qualityLimitationSamples: null == qualityLimitationSamples
            ? _self.qualityLimitationSamples
            : qualityLimitationSamples // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        resolution: freezed == resolution
            ? _self.resolution
            : resolution // ignore: cast_nullable_to_non_nullable
                  as String?,
        simulcastLayers: freezed == simulcastLayers
            ? _self.simulcastLayers
            : simulcastLayers // ignore: cast_nullable_to_non_nullable
                  as int?,
        sourceFile: null == sourceFile
            ? _self.sourceFile
            : sourceFile // ignore: cast_nullable_to_non_nullable
                  as String,
        svcModes: null == svcModes
            ? _self.svcModes
            : svcModes // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}
