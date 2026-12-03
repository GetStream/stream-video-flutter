// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stop_transcription_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StopTranscriptionRequest {
  /// Create a copy of StopTranscriptionRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StopTranscriptionRequestCopyWith<StopTranscriptionRequest> get copyWith =>
      _$StopTranscriptionRequestCopyWithImpl<StopTranscriptionRequest>(
        this as StopTranscriptionRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as StopTranscriptionRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StopTranscriptionRequest &&
            (identical(other.stopClosedCaptions, _this.stopClosedCaptions) ||
                other.stopClosedCaptions == _this.stopClosedCaptions));
  }

  @override
  int get hashCode {
    final _this = this as StopTranscriptionRequest;
    return Object.hash(runtimeType, _this.stopClosedCaptions);
  }

  @override
  String toString() {
    final _this = this as StopTranscriptionRequest;
    return 'StopTranscriptionRequest(stopClosedCaptions: ${_this.stopClosedCaptions})';
  }
}

/// @nodoc
abstract mixin class $StopTranscriptionRequestCopyWith<$Res> {
  factory $StopTranscriptionRequestCopyWith(
    StopTranscriptionRequest value,
    $Res Function(StopTranscriptionRequest) _then,
  ) = _$StopTranscriptionRequestCopyWithImpl;
  @useResult
  $Res call({bool? stopClosedCaptions});
}

/// @nodoc
class _$StopTranscriptionRequestCopyWithImpl<$Res>
    implements $StopTranscriptionRequestCopyWith<$Res> {
  _$StopTranscriptionRequestCopyWithImpl(this._self, this._then);

  final StopTranscriptionRequest _self;
  final $Res Function(StopTranscriptionRequest) _then;

  /// Create a copy of StopTranscriptionRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? stopClosedCaptions = freezed}) {
    return _then(
      StopTranscriptionRequest(
        stopClosedCaptions: freezed == stopClosedCaptions
            ? _self.stopClosedCaptions
            : stopClosedCaptions // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
