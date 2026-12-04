// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_call_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JoinCallResponse {
  /// Create a copy of JoinCallResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $JoinCallResponseCopyWith<JoinCallResponse> get copyWith =>
      _$JoinCallResponseCopyWithImpl<JoinCallResponse>(
        this as JoinCallResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as JoinCallResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is JoinCallResponse &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.created, _this.created) ||
                other.created == _this.created) &&
            (identical(other.credentials, _this.credentials) ||
                other.credentials == _this.credentials) &&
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
            ) &&
            (identical(other.playback, _this.playback) ||
                other.playback == _this.playback) &&
            (identical(other.statsOptions, _this.statsOptions) ||
                other.statsOptions == _this.statsOptions));
  }

  @override
  int get hashCode {
    final _this = this as JoinCallResponse;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.created,
      _this.credentials,
      _this.duration,
      const DeepCollectionEquality().hash(_this.members),
      _this.membership,
      const DeepCollectionEquality().hash(_this.ownCapabilities),
      _this.playback,
      _this.statsOptions,
    );
  }

  @override
  String toString() {
    final _this = this as JoinCallResponse;
    return 'JoinCallResponse(call: ${_this.call}, created: ${_this.created}, credentials: ${_this.credentials}, duration: ${_this.duration}, members: ${_this.members}, membership: ${_this.membership}, ownCapabilities: ${_this.ownCapabilities}, playback: ${_this.playback}, statsOptions: ${_this.statsOptions})';
  }
}

/// @nodoc
abstract mixin class $JoinCallResponseCopyWith<$Res> {
  factory $JoinCallResponseCopyWith(
    JoinCallResponse value,
    $Res Function(JoinCallResponse) _then,
  ) = _$JoinCallResponseCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    bool created,
    Credentials credentials,
    String duration,
    List<MemberResponse> members,
    MemberResponse? membership,
    List<OwnCapability> ownCapabilities,
    PlaybackResponse? playback,
    StatsOptions statsOptions,
  });
}

/// @nodoc
class _$JoinCallResponseCopyWithImpl<$Res>
    implements $JoinCallResponseCopyWith<$Res> {
  _$JoinCallResponseCopyWithImpl(this._self, this._then);

  final JoinCallResponse _self;
  final $Res Function(JoinCallResponse) _then;

  /// Create a copy of JoinCallResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? created = null,
    Object? credentials = null,
    Object? duration = null,
    Object? members = null,
    Object? membership = freezed,
    Object? ownCapabilities = null,
    Object? playback = freezed,
    Object? statsOptions = null,
  }) {
    return _then(
      JoinCallResponse(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        created: null == created
            ? _self.created
            : created // ignore: cast_nullable_to_non_nullable
                  as bool,
        credentials: null == credentials
            ? _self.credentials
            : credentials // ignore: cast_nullable_to_non_nullable
                  as Credentials,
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
        playback: freezed == playback
            ? _self.playback
            : playback // ignore: cast_nullable_to_non_nullable
                  as PlaybackResponse?,
        statsOptions: null == statsOptions
            ? _self.statsOptions
            : statsOptions // ignore: cast_nullable_to_non_nullable
                  as StatsOptions,
      ),
    );
  }
}
