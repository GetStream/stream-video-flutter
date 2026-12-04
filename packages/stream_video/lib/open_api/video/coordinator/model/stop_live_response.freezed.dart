// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stop_live_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StopLiveResponse {
  /// Create a copy of StopLiveResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StopLiveResponseCopyWith<StopLiveResponse> get copyWith =>
      _$StopLiveResponseCopyWithImpl<StopLiveResponse>(
        this as StopLiveResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as StopLiveResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StopLiveResponse &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration));
  }

  @override
  int get hashCode {
    final _this = this as StopLiveResponse;
    return Object.hash(runtimeType, _this.call, _this.duration);
  }

  @override
  String toString() {
    final _this = this as StopLiveResponse;
    return 'StopLiveResponse(call: ${_this.call}, duration: ${_this.duration})';
  }
}

/// @nodoc
abstract mixin class $StopLiveResponseCopyWith<$Res> {
  factory $StopLiveResponseCopyWith(
    StopLiveResponse value,
    $Res Function(StopLiveResponse) _then,
  ) = _$StopLiveResponseCopyWithImpl;
  @useResult
  $Res call({CallResponse call, String duration});
}

/// @nodoc
class _$StopLiveResponseCopyWithImpl<$Res>
    implements $StopLiveResponseCopyWith<$Res> {
  _$StopLiveResponseCopyWithImpl(this._self, this._then);

  final StopLiveResponse _self;
  final $Res Function(StopLiveResponse) _then;

  /// Create a copy of StopLiveResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? call = null, Object? duration = null}) {
    return _then(
      StopLiveResponse(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
