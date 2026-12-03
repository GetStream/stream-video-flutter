// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_or_create_call_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetOrCreateCallResponse {
  /// Create a copy of GetOrCreateCallResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetOrCreateCallResponseCopyWith<GetOrCreateCallResponse> get copyWith =>
      _$GetOrCreateCallResponseCopyWithImpl<GetOrCreateCallResponse>(
        this as GetOrCreateCallResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as GetOrCreateCallResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetOrCreateCallResponse &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.created, _this.created) ||
                other.created == _this.created) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.membership, _this.membership) ||
                other.membership == _this.membership) &&
            const DeepCollectionEquality().equals(
              other.ownCapabilities,
              _this.ownCapabilities,
            ));
  }

  @override
  int get hashCode {
    final _this = this as GetOrCreateCallResponse;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.created,
      _this.duration,
      const DeepCollectionEquality().hash(_this.members),
      _this.membership,
      const DeepCollectionEquality().hash(_this.ownCapabilities),
    );
  }

  @override
  String toString() {
    final _this = this as GetOrCreateCallResponse;
    return 'GetOrCreateCallResponse(call: ${_this.call}, created: ${_this.created}, duration: ${_this.duration}, members: ${_this.members}, membership: ${_this.membership}, ownCapabilities: ${_this.ownCapabilities})';
  }
}

/// @nodoc
abstract mixin class $GetOrCreateCallResponseCopyWith<$Res> {
  factory $GetOrCreateCallResponseCopyWith(
    GetOrCreateCallResponse value,
    $Res Function(GetOrCreateCallResponse) _then,
  ) = _$GetOrCreateCallResponseCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    bool created,
    String duration,
    List<MemberResponse> members,
    MemberResponse? membership,
    List<OwnCapability> ownCapabilities,
  });
}

/// @nodoc
class _$GetOrCreateCallResponseCopyWithImpl<$Res>
    implements $GetOrCreateCallResponseCopyWith<$Res> {
  _$GetOrCreateCallResponseCopyWithImpl(this._self, this._then);

  final GetOrCreateCallResponse _self;
  final $Res Function(GetOrCreateCallResponse) _then;

  /// Create a copy of GetOrCreateCallResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? created = null,
    Object? duration = null,
    Object? members = null,
    Object? membership = freezed,
    Object? ownCapabilities = null,
  }) {
    return _then(
      GetOrCreateCallResponse(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        created: null == created
            ? _self.created
            : created // ignore: cast_nullable_to_non_nullable
                  as bool,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>,
        membership: freezed == membership
            ? _self.membership
            : membership // ignore: cast_nullable_to_non_nullable
                  as MemberResponse?,
        ownCapabilities: null == ownCapabilities
            ? _self.ownCapabilities
            : ownCapabilities // ignore: cast_nullable_to_non_nullable
                  as List<OwnCapability>,
      ),
    );
  }
}
