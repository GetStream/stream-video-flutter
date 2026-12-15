// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ingress_video_encoding_options_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IngressVideoEncodingOptionsRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as IngressVideoEncodingOptionsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IngressVideoEncodingOptionsRequest &&
            const DeepCollectionEquality().equals(other.layers, _this.layers) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source));
  }

  @override
  int get hashCode {
    final _this = this as IngressVideoEncodingOptionsRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.layers),
      _this.source,
    );
  }

  @override
  String toString() {
    final _this = this as IngressVideoEncodingOptionsRequest;
    return 'IngressVideoEncodingOptionsRequest(layers: ${_this.layers}, source: ${_this.source})';
  }
}
