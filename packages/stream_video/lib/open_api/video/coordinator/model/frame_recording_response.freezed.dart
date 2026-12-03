// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'frame_recording_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FrameRecordingResponse {
  /// Create a copy of FrameRecordingResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FrameRecordingResponseCopyWith<FrameRecordingResponse> get copyWith =>
      _$FrameRecordingResponseCopyWithImpl<FrameRecordingResponse>(
        this as FrameRecordingResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FrameRecordingResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FrameRecordingResponse &&
            (identical(other.status, _this.status) ||
                other.status == _this.status));
  }

  @override
  int get hashCode {
    final _this = this as FrameRecordingResponse;
    return Object.hash(runtimeType, _this.status);
  }

  @override
  String toString() {
    final _this = this as FrameRecordingResponse;
    return 'FrameRecordingResponse(status: ${_this.status})';
  }
}

/// @nodoc
abstract mixin class $FrameRecordingResponseCopyWith<$Res> {
  factory $FrameRecordingResponseCopyWith(
    FrameRecordingResponse value,
    $Res Function(FrameRecordingResponse) _then,
  ) = _$FrameRecordingResponseCopyWithImpl;
  @useResult
  $Res call({String status});
}

/// @nodoc
class _$FrameRecordingResponseCopyWithImpl<$Res>
    implements $FrameRecordingResponseCopyWith<$Res> {
  _$FrameRecordingResponseCopyWithImpl(this._self, this._then);

  final FrameRecordingResponse _self;
  final $Res Function(FrameRecordingResponse) _then;

  /// Create a copy of FrameRecordingResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? status = null}) {
    return _then(
      FrameRecordingResponse(
        status: null == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
