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
