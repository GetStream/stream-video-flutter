// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'individual_recording_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IndividualRecordingSettingsResponse {
  /// Create a copy of IndividualRecordingSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IndividualRecordingSettingsResponseCopyWith<
    IndividualRecordingSettingsResponse
  >
  get copyWith =>
      _$IndividualRecordingSettingsResponseCopyWithImpl<
        IndividualRecordingSettingsResponse
      >(this as IndividualRecordingSettingsResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as IndividualRecordingSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IndividualRecordingSettingsResponse &&
            (identical(other.mode, _this.mode) || other.mode == _this.mode) &&
            const DeepCollectionEquality().equals(
              other.outputTypes,
              _this.outputTypes,
            ));
  }

  @override
  int get hashCode {
    final _this = this as IndividualRecordingSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.mode,
      const DeepCollectionEquality().hash(_this.outputTypes),
    );
  }

  @override
  String toString() {
    final _this = this as IndividualRecordingSettingsResponse;
    return 'IndividualRecordingSettingsResponse(mode: ${_this.mode}, outputTypes: ${_this.outputTypes})';
  }
}

/// @nodoc
abstract mixin class $IndividualRecordingSettingsResponseCopyWith<$Res> {
  factory $IndividualRecordingSettingsResponseCopyWith(
    IndividualRecordingSettingsResponse value,
    $Res Function(IndividualRecordingSettingsResponse) _then,
  ) = _$IndividualRecordingSettingsResponseCopyWithImpl;
  @useResult
  $Res call({FeatureActivationMode mode, List<String>? outputTypes});
}

/// @nodoc
class _$IndividualRecordingSettingsResponseCopyWithImpl<$Res>
    implements $IndividualRecordingSettingsResponseCopyWith<$Res> {
  _$IndividualRecordingSettingsResponseCopyWithImpl(this._self, this._then);

  final IndividualRecordingSettingsResponse _self;
  final $Res Function(IndividualRecordingSettingsResponse) _then;

  /// Create a copy of IndividualRecordingSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? mode = null, Object? outputTypes = freezed}) {
    return _then(
      IndividualRecordingSettingsResponse(
        mode: null == mode
            ? _self.mode
            : mode // ignore: cast_nullable_to_non_nullable
                  as FeatureActivationMode,
        outputTypes: freezed == outputTypes
            ? _self.outputTypes
            : outputTypes // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
      ),
    );
  }
}
