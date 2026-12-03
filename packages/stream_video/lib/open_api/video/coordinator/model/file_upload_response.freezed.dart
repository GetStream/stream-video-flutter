// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'file_upload_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FileUploadResponse {
  /// Create a copy of FileUploadResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FileUploadResponseCopyWith<FileUploadResponse> get copyWith =>
      _$FileUploadResponseCopyWithImpl<FileUploadResponse>(
        this as FileUploadResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FileUploadResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FileUploadResponse &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.file, _this.file) || other.file == _this.file) &&
            (identical(other.thumbUrl, _this.thumbUrl) ||
                other.thumbUrl == _this.thumbUrl));
  }

  @override
  int get hashCode {
    final _this = this as FileUploadResponse;
    return Object.hash(runtimeType, _this.duration, _this.file, _this.thumbUrl);
  }

  @override
  String toString() {
    final _this = this as FileUploadResponse;
    return 'FileUploadResponse(duration: ${_this.duration}, file: ${_this.file}, thumbUrl: ${_this.thumbUrl})';
  }
}

/// @nodoc
abstract mixin class $FileUploadResponseCopyWith<$Res> {
  factory $FileUploadResponseCopyWith(
    FileUploadResponse value,
    $Res Function(FileUploadResponse) _then,
  ) = _$FileUploadResponseCopyWithImpl;
  @useResult
  $Res call({String duration, String? file, String? thumbUrl});
}

/// @nodoc
class _$FileUploadResponseCopyWithImpl<$Res>
    implements $FileUploadResponseCopyWith<$Res> {
  _$FileUploadResponseCopyWithImpl(this._self, this._then);

  final FileUploadResponse _self;
  final $Res Function(FileUploadResponse) _then;

  /// Create a copy of FileUploadResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? duration = null,
    Object? file = freezed,
    Object? thumbUrl = freezed,
  }) {
    return _then(
      FileUploadResponse(
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        file: freezed == file
            ? _self.file
            : file // ignore: cast_nullable_to_non_nullable
                  as String?,
        thumbUrl: freezed == thumbUrl
            ? _self.thumbUrl
            : thumbUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
