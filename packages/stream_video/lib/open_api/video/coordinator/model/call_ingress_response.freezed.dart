// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_ingress_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallIngressResponse {
  /// Create a copy of CallIngressResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallIngressResponseCopyWith<CallIngressResponse> get copyWith =>
      _$CallIngressResponseCopyWithImpl<CallIngressResponse>(
        this as CallIngressResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallIngressResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallIngressResponse &&
            (identical(other.rtmp, _this.rtmp) || other.rtmp == _this.rtmp) &&
            (identical(other.srt, _this.srt) || other.srt == _this.srt) &&
            (identical(other.whip, _this.whip) || other.whip == _this.whip));
  }

  @override
  int get hashCode {
    final _this = this as CallIngressResponse;
    return Object.hash(runtimeType, _this.rtmp, _this.srt, _this.whip);
  }

  @override
  String toString() {
    final _this = this as CallIngressResponse;
    return 'CallIngressResponse(rtmp: ${_this.rtmp}, srt: ${_this.srt}, whip: ${_this.whip})';
  }
}

/// @nodoc
abstract mixin class $CallIngressResponseCopyWith<$Res> {
  factory $CallIngressResponseCopyWith(
    CallIngressResponse value,
    $Res Function(CallIngressResponse) _then,
  ) = _$CallIngressResponseCopyWithImpl;
  @useResult
  $Res call({RTMPIngress rtmp, SRTIngress srt, WHIPIngress whip});
}

/// @nodoc
class _$CallIngressResponseCopyWithImpl<$Res>
    implements $CallIngressResponseCopyWith<$Res> {
  _$CallIngressResponseCopyWithImpl(this._self, this._then);

  final CallIngressResponse _self;
  final $Res Function(CallIngressResponse) _then;

  /// Create a copy of CallIngressResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? rtmp = null, Object? srt = null, Object? whip = null}) {
    return _then(
      CallIngressResponse(
        rtmp: null == rtmp
            ? _self.rtmp
            : rtmp // ignore: cast_nullable_to_non_nullable
                  as RTMPIngress,
        srt: null == srt
            ? _self.srt
            : srt // ignore: cast_nullable_to_non_nullable
                  as SRTIngress,
        whip: null == whip
            ? _self.whip
            : whip // ignore: cast_nullable_to_non_nullable
                  as WHIPIngress,
      ),
    );
  }
}
