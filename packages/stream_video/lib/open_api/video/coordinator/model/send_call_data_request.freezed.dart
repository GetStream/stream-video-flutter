// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_call_data_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SendCallDataRequest {
  /// Create a copy of SendCallDataRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SendCallDataRequestCopyWith<SendCallDataRequest> get copyWith =>
      _$SendCallDataRequestCopyWithImpl<SendCallDataRequest>(
        this as SendCallDataRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as SendCallDataRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SendCallDataRequest &&
            const DeepCollectionEquality().equals(other.data, _this.data) &&
            (identical(other.seq, _this.seq) || other.seq == _this.seq) &&
            (identical(other.topic, _this.topic) ||
                other.topic == _this.topic) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as SendCallDataRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.data),
      _this.seq,
      _this.topic,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as SendCallDataRequest;
    return 'SendCallDataRequest(data: ${_this.data}, seq: ${_this.seq}, topic: ${_this.topic}, userSessionId: ${_this.userSessionId})';
  }
}

/// @nodoc
abstract mixin class $SendCallDataRequestCopyWith<$Res> {
  factory $SendCallDataRequestCopyWith(
    SendCallDataRequest value,
    $Res Function(SendCallDataRequest) _then,
  ) = _$SendCallDataRequestCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?>? data,
    int seq,
    String topic,
    String userSessionId,
  });
}

/// @nodoc
class _$SendCallDataRequestCopyWithImpl<$Res>
    implements $SendCallDataRequestCopyWith<$Res> {
  _$SendCallDataRequestCopyWithImpl(this._self, this._then);

  final SendCallDataRequest _self;
  final $Res Function(SendCallDataRequest) _then;

  /// Create a copy of SendCallDataRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? data = freezed,
    Object? seq = null,
    Object? topic = null,
    Object? userSessionId = null,
  }) {
    return _then(
      SendCallDataRequest(
        data: freezed == data
            ? _self.data
            : data // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        seq: null == seq
            ? _self.seq
            : seq // ignore: cast_nullable_to_non_nullable
                  as int,
        topic: null == topic
            ? _self.topic
            : topic // ignore: cast_nullable_to_non_nullable
                  as String,
        userSessionId: null == userSessionId
            ? _self.userSessionId
            : userSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
