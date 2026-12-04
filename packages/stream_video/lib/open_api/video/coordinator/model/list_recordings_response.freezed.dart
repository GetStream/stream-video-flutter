// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'list_recordings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ListRecordingsResponse {
  /// Create a copy of ListRecordingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ListRecordingsResponseCopyWith<ListRecordingsResponse> get copyWith =>
      _$ListRecordingsResponseCopyWithImpl<ListRecordingsResponse>(
        this as ListRecordingsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ListRecordingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ListRecordingsResponse &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            const DeepCollectionEquality().equals(
              other.recordings,
              _this.recordings,
            ));
  }

  @override
  int get hashCode {
    final _this = this as ListRecordingsResponse;
    return Object.hash(
      runtimeType,
      _this.duration,
      const DeepCollectionEquality().hash(_this.recordings),
    );
  }

  @override
  String toString() {
    final _this = this as ListRecordingsResponse;
    return 'ListRecordingsResponse(duration: ${_this.duration}, recordings: ${_this.recordings})';
  }
}

/// @nodoc
abstract mixin class $ListRecordingsResponseCopyWith<$Res> {
  factory $ListRecordingsResponseCopyWith(
    ListRecordingsResponse value,
    $Res Function(ListRecordingsResponse) _then,
  ) = _$ListRecordingsResponseCopyWithImpl;
  @useResult
  $Res call({String duration, List<CallRecording> recordings});
}

/// @nodoc
class _$ListRecordingsResponseCopyWithImpl<$Res>
    implements $ListRecordingsResponseCopyWith<$Res> {
  _$ListRecordingsResponseCopyWithImpl(this._self, this._then);

  final ListRecordingsResponse _self;
  final $Res Function(ListRecordingsResponse) _then;

  /// Create a copy of ListRecordingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? duration = null, Object? recordings = null}) {
    return _then(
      ListRecordingsResponse(
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        recordings: null == recordings
            ? _self.recordings
            : recordings // ignore: cast_nullable_to_non_nullable
                  as List<CallRecording>,
      ),
    );
  }
}
