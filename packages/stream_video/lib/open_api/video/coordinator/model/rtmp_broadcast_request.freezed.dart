// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rtmp_broadcast_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RTMPBroadcastRequest {
  /// Create a copy of RTMPBroadcastRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RTMPBroadcastRequestCopyWith<RTMPBroadcastRequest> get copyWith =>
      _$RTMPBroadcastRequestCopyWithImpl<RTMPBroadcastRequest>(
        this as RTMPBroadcastRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as RTMPBroadcastRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RTMPBroadcastRequest &&
            (identical(other.layout, _this.layout) ||
                other.layout == _this.layout) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.quality, _this.quality) ||
                other.quality == _this.quality) &&
            (identical(other.streamKey, _this.streamKey) ||
                other.streamKey == _this.streamKey) &&
            (identical(other.streamUrl, _this.streamUrl) ||
                other.streamUrl == _this.streamUrl));
  }

  @override
  int get hashCode {
    final _this = this as RTMPBroadcastRequest;
    return Object.hash(
      runtimeType,
      _this.layout,
      _this.name,
      _this.quality,
      _this.streamKey,
      _this.streamUrl,
    );
  }

  @override
  String toString() {
    final _this = this as RTMPBroadcastRequest;
    return 'RTMPBroadcastRequest(layout: ${_this.layout}, name: ${_this.name}, quality: ${_this.quality}, streamKey: ${_this.streamKey}, streamUrl: ${_this.streamUrl})';
  }
}

/// @nodoc
abstract mixin class $RTMPBroadcastRequestCopyWith<$Res> {
  factory $RTMPBroadcastRequestCopyWith(
    RTMPBroadcastRequest value,
    $Res Function(RTMPBroadcastRequest) _then,
  ) = _$RTMPBroadcastRequestCopyWithImpl;
  @useResult
  $Res call({
    LayoutSettingsRequest? layout,
    String name,
    RTMPBroadcastRequestQuality? quality,
    String? streamKey,
    String streamUrl,
  });
}

/// @nodoc
class _$RTMPBroadcastRequestCopyWithImpl<$Res>
    implements $RTMPBroadcastRequestCopyWith<$Res> {
  _$RTMPBroadcastRequestCopyWithImpl(this._self, this._then);

  final RTMPBroadcastRequest _self;
  final $Res Function(RTMPBroadcastRequest) _then;

  /// Create a copy of RTMPBroadcastRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? layout = freezed,
    Object? name = null,
    Object? quality = freezed,
    Object? streamKey = freezed,
    Object? streamUrl = null,
  }) {
    return _then(
      RTMPBroadcastRequest(
        layout: freezed == layout
            ? _self.layout
            : layout // ignore: cast_nullable_to_non_nullable
                  as LayoutSettingsRequest?,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        quality: freezed == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as RTMPBroadcastRequestQuality?,
        streamKey: freezed == streamKey
            ? _self.streamKey
            : streamKey // ignore: cast_nullable_to_non_nullable
                  as String?,
        streamUrl: null == streamUrl
            ? _self.streamUrl
            : streamUrl // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
