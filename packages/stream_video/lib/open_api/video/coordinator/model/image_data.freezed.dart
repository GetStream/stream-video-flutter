// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'image_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ImageData {
  /// Create a copy of ImageData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ImageDataCopyWith<ImageData> get copyWith =>
      _$ImageDataCopyWithImpl<ImageData>(this as ImageData, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ImageData;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ImageData &&
            (identical(other.frames, _this.frames) ||
                other.frames == _this.frames) &&
            (identical(other.height, _this.height) ||
                other.height == _this.height) &&
            (identical(other.size, _this.size) || other.size == _this.size) &&
            (identical(other.url, _this.url) || other.url == _this.url) &&
            (identical(other.width, _this.width) ||
                other.width == _this.width));
  }

  @override
  int get hashCode {
    final _this = this as ImageData;
    return Object.hash(
      runtimeType,
      _this.frames,
      _this.height,
      _this.size,
      _this.url,
      _this.width,
    );
  }

  @override
  String toString() {
    final _this = this as ImageData;
    return 'ImageData(frames: ${_this.frames}, height: ${_this.height}, size: ${_this.size}, url: ${_this.url}, width: ${_this.width})';
  }
}

/// @nodoc
abstract mixin class $ImageDataCopyWith<$Res> {
  factory $ImageDataCopyWith(ImageData value, $Res Function(ImageData) _then) =
      _$ImageDataCopyWithImpl;
  @useResult
  $Res call({
    String frames,
    String height,
    String size,
    String url,
    String width,
  });
}

/// @nodoc
class _$ImageDataCopyWithImpl<$Res> implements $ImageDataCopyWith<$Res> {
  _$ImageDataCopyWithImpl(this._self, this._then);

  final ImageData _self;
  final $Res Function(ImageData) _then;

  /// Create a copy of ImageData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? frames = null,
    Object? height = null,
    Object? size = null,
    Object? url = null,
    Object? width = null,
  }) {
    return _then(
      ImageData(
        frames: null == frames
            ? _self.frames
            : frames // ignore: cast_nullable_to_non_nullable
                  as String,
        height: null == height
            ? _self.height
            : height // ignore: cast_nullable_to_non_nullable
                  as String,
        size: null == size
            ? _self.size
            : size // ignore: cast_nullable_to_non_nullable
                  as String,
        url: null == url
            ? _self.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String,
        width: null == width
            ? _self.width
            : width // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
