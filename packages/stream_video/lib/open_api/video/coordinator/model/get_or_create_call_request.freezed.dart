// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_or_create_call_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetOrCreateCallRequest {
  /// Create a copy of GetOrCreateCallRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetOrCreateCallRequestCopyWith<GetOrCreateCallRequest> get copyWith =>
      _$GetOrCreateCallRequestCopyWithImpl<GetOrCreateCallRequest>(
        this as GetOrCreateCallRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as GetOrCreateCallRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetOrCreateCallRequest &&
            (identical(other.data, _this.data) || other.data == _this.data) &&
            (identical(other.membersLimit, _this.membersLimit) ||
                other.membersLimit == _this.membersLimit) &&
            (identical(other.notify, _this.notify) ||
                other.notify == _this.notify) &&
            (identical(other.ring, _this.ring) || other.ring == _this.ring) &&
            (identical(other.video, _this.video) ||
                other.video == _this.video));
  }

  @override
  int get hashCode {
    final _this = this as GetOrCreateCallRequest;
    return Object.hash(
      runtimeType,
      _this.data,
      _this.membersLimit,
      _this.notify,
      _this.ring,
      _this.video,
    );
  }

  @override
  String toString() {
    final _this = this as GetOrCreateCallRequest;
    return 'GetOrCreateCallRequest(data: ${_this.data}, membersLimit: ${_this.membersLimit}, notify: ${_this.notify}, ring: ${_this.ring}, video: ${_this.video})';
  }
}

/// @nodoc
abstract mixin class $GetOrCreateCallRequestCopyWith<$Res> {
  factory $GetOrCreateCallRequestCopyWith(
    GetOrCreateCallRequest value,
    $Res Function(GetOrCreateCallRequest) _then,
  ) = _$GetOrCreateCallRequestCopyWithImpl;
  @useResult
  $Res call({
    CallRequest? data,
    int? membersLimit,
    bool? notify,
    bool? ring,
    bool? video,
  });
}

/// @nodoc
class _$GetOrCreateCallRequestCopyWithImpl<$Res>
    implements $GetOrCreateCallRequestCopyWith<$Res> {
  _$GetOrCreateCallRequestCopyWithImpl(this._self, this._then);

  final GetOrCreateCallRequest _self;
  final $Res Function(GetOrCreateCallRequest) _then;

  /// Create a copy of GetOrCreateCallRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? data = freezed,
    Object? membersLimit = freezed,
    Object? notify = freezed,
    Object? ring = freezed,
    Object? video = freezed,
  }) {
    return _then(
      GetOrCreateCallRequest(
        data: freezed == data
            ? _self.data
            : data // ignore: cast_nullable_to_non_nullable
                  as CallRequest?,
        membersLimit: freezed == membersLimit
            ? _self.membersLimit
            : membersLimit // ignore: cast_nullable_to_non_nullable
                  as int?,
        notify: freezed == notify
            ? _self.notify
            : notify // ignore: cast_nullable_to_non_nullable
                  as bool?,
        ring: freezed == ring
            ? _self.ring
            : ring // ignore: cast_nullable_to_non_nullable
                  as bool?,
        video: freezed == video
            ? _self.video
            : video // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
