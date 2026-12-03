// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'raw_recording_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RawRecordingResponse {
  /// Create a copy of RawRecordingResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RawRecordingResponseCopyWith<RawRecordingResponse> get copyWith =>
      _$RawRecordingResponseCopyWithImpl<RawRecordingResponse>(
        this as RawRecordingResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as RawRecordingResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RawRecordingResponse &&
            (identical(other.status, _this.status) ||
                other.status == _this.status));
  }

  @override
  int get hashCode {
    final _this = this as RawRecordingResponse;
    return Object.hash(runtimeType, _this.status);
  }

  @override
  String toString() {
    final _this = this as RawRecordingResponse;
    return 'RawRecordingResponse(status: ${_this.status})';
  }
}

/// @nodoc
abstract mixin class $RawRecordingResponseCopyWith<$Res> {
  factory $RawRecordingResponseCopyWith(
    RawRecordingResponse value,
    $Res Function(RawRecordingResponse) _then,
  ) = _$RawRecordingResponseCopyWithImpl;
  @useResult
  $Res call({String status});
}

/// @nodoc
class _$RawRecordingResponseCopyWithImpl<$Res>
    implements $RawRecordingResponseCopyWith<$Res> {
  _$RawRecordingResponseCopyWithImpl(this._self, this._then);

  final RawRecordingResponse _self;
  final $Res Function(RawRecordingResponse) _then;

  /// Create a copy of RawRecordingResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? status = null}) {
    return _then(
      RawRecordingResponse(
        status: null == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
