// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'go_live_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GoLiveRequest {
  /// Create a copy of GoLiveRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GoLiveRequestCopyWith<GoLiveRequest> get copyWith =>
      _$GoLiveRequestCopyWithImpl<GoLiveRequest>(
        this as GoLiveRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as GoLiveRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GoLiveRequest &&
            (identical(
                  other.recordingStorageName,
                  _this.recordingStorageName,
                ) ||
                other.recordingStorageName == _this.recordingStorageName) &&
            (identical(other.startClosedCaption, _this.startClosedCaption) ||
                other.startClosedCaption == _this.startClosedCaption) &&
            (identical(
                  other.startCompositeRecording,
                  _this.startCompositeRecording,
                ) ||
                other.startCompositeRecording ==
                    _this.startCompositeRecording) &&
            (identical(other.startHls, _this.startHls) ||
                other.startHls == _this.startHls) &&
            (identical(
                  other.startIndividualRecording,
                  _this.startIndividualRecording,
                ) ||
                other.startIndividualRecording ==
                    _this.startIndividualRecording) &&
            (identical(other.startRawRecording, _this.startRawRecording) ||
                other.startRawRecording == _this.startRawRecording) &&
            (identical(other.startRecording, _this.startRecording) ||
                other.startRecording == _this.startRecording) &&
            (identical(other.startTranscription, _this.startTranscription) ||
                other.startTranscription == _this.startTranscription) &&
            (identical(
                  other.transcriptionStorageName,
                  _this.transcriptionStorageName,
                ) ||
                other.transcriptionStorageName ==
                    _this.transcriptionStorageName));
  }

  @override
  int get hashCode {
    final _this = this as GoLiveRequest;
    return Object.hash(
      runtimeType,
      _this.recordingStorageName,
      _this.startClosedCaption,
      _this.startCompositeRecording,
      _this.startHls,
      _this.startIndividualRecording,
      _this.startRawRecording,
      _this.startRecording,
      _this.startTranscription,
      _this.transcriptionStorageName,
    );
  }

  @override
  String toString() {
    final _this = this as GoLiveRequest;
    return 'GoLiveRequest(recordingStorageName: ${_this.recordingStorageName}, startClosedCaption: ${_this.startClosedCaption}, startCompositeRecording: ${_this.startCompositeRecording}, startHls: ${_this.startHls}, startIndividualRecording: ${_this.startIndividualRecording}, startRawRecording: ${_this.startRawRecording}, startRecording: ${_this.startRecording}, startTranscription: ${_this.startTranscription}, transcriptionStorageName: ${_this.transcriptionStorageName})';
  }
}

/// @nodoc
abstract mixin class $GoLiveRequestCopyWith<$Res> {
  factory $GoLiveRequestCopyWith(
    GoLiveRequest value,
    $Res Function(GoLiveRequest) _then,
  ) = _$GoLiveRequestCopyWithImpl;
  @useResult
  $Res call({
    String? recordingStorageName,
    bool? startClosedCaption,
    bool? startCompositeRecording,
    bool? startHls,
    bool? startIndividualRecording,
    bool? startRawRecording,
    bool? startRecording,
    bool? startTranscription,
    String? transcriptionStorageName,
  });
}

/// @nodoc
class _$GoLiveRequestCopyWithImpl<$Res>
    implements $GoLiveRequestCopyWith<$Res> {
  _$GoLiveRequestCopyWithImpl(this._self, this._then);

  final GoLiveRequest _self;
  final $Res Function(GoLiveRequest) _then;

  /// Create a copy of GoLiveRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? recordingStorageName = freezed,
    Object? startClosedCaption = freezed,
    Object? startCompositeRecording = freezed,
    Object? startHls = freezed,
    Object? startIndividualRecording = freezed,
    Object? startRawRecording = freezed,
    Object? startRecording = freezed,
    Object? startTranscription = freezed,
    Object? transcriptionStorageName = freezed,
  }) {
    return _then(
      GoLiveRequest(
        recordingStorageName: freezed == recordingStorageName
            ? _self.recordingStorageName
            : recordingStorageName // ignore: cast_nullable_to_non_nullable
                  as String?,
        startClosedCaption: freezed == startClosedCaption
            ? _self.startClosedCaption
            : startClosedCaption // ignore: cast_nullable_to_non_nullable
                  as bool?,
        startCompositeRecording: freezed == startCompositeRecording
            ? _self.startCompositeRecording
            : startCompositeRecording // ignore: cast_nullable_to_non_nullable
                  as bool?,
        startHls: freezed == startHls
            ? _self.startHls
            : startHls // ignore: cast_nullable_to_non_nullable
                  as bool?,
        startIndividualRecording: freezed == startIndividualRecording
            ? _self.startIndividualRecording
            : startIndividualRecording // ignore: cast_nullable_to_non_nullable
                  as bool?,
        startRawRecording: freezed == startRawRecording
            ? _self.startRawRecording
            : startRawRecording // ignore: cast_nullable_to_non_nullable
                  as bool?,
        startRecording: freezed == startRecording
            ? _self.startRecording
            : startRecording // ignore: cast_nullable_to_non_nullable
                  as bool?,
        startTranscription: freezed == startTranscription
            ? _self.startTranscription
            : startTranscription // ignore: cast_nullable_to_non_nullable
                  as bool?,
        transcriptionStorageName: freezed == transcriptionStorageName
            ? _self.transcriptionStorageName
            : transcriptionStorageName // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
