// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ingress_source_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IngressSourceRequest {
  /// Create a copy of IngressSourceRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IngressSourceRequestCopyWith<IngressSourceRequest> get copyWith =>
      _$IngressSourceRequestCopyWithImpl<IngressSourceRequest>(
        this as IngressSourceRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as IngressSourceRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IngressSourceRequest &&
            (identical(other.fps, _this.fps) || other.fps == _this.fps) &&
            (identical(other.height, _this.height) ||
                other.height == _this.height) &&
            (identical(other.width, _this.width) ||
                other.width == _this.width));
  }

  @override
  int get hashCode {
    final _this = this as IngressSourceRequest;
    return Object.hash(runtimeType, _this.fps, _this.height, _this.width);
  }

  @override
  String toString() {
    final _this = this as IngressSourceRequest;
    return 'IngressSourceRequest(fps: ${_this.fps}, height: ${_this.height}, width: ${_this.width})';
  }
}

/// @nodoc
abstract mixin class $IngressSourceRequestCopyWith<$Res> {
  factory $IngressSourceRequestCopyWith(
    IngressSourceRequest value,
    $Res Function(IngressSourceRequest) _then,
  ) = _$IngressSourceRequestCopyWithImpl;
  @useResult
  $Res call({int fps, int height, int width});
}

/// @nodoc
class _$IngressSourceRequestCopyWithImpl<$Res>
    implements $IngressSourceRequestCopyWith<$Res> {
  _$IngressSourceRequestCopyWithImpl(this._self, this._then);

  final IngressSourceRequest _self;
  final $Res Function(IngressSourceRequest) _then;

  /// Create a copy of IngressSourceRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? fps = null, Object? height = null, Object? width = null}) {
    return _then(
      IngressSourceRequest(
        fps: null == fps
            ? _self.fps
            : fps // ignore: cast_nullable_to_non_nullable
                  as int,
        height: null == height
            ? _self.height
            : height // ignore: cast_nullable_to_non_nullable
                  as int,
        width: null == width
            ? _self.width
            : width // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
