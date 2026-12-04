// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_call_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JoinCallRequest {
  /// Create a copy of JoinCallRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $JoinCallRequestCopyWith<JoinCallRequest> get copyWith =>
      _$JoinCallRequestCopyWithImpl<JoinCallRequest>(
        this as JoinCallRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as JoinCallRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is JoinCallRequest &&
            (identical(other.create, _this.create) ||
                other.create == _this.create) &&
            (identical(other.data, _this.data) || other.data == _this.data) &&
            (identical(other.e2ee, _this.e2ee) || other.e2ee == _this.e2ee) &&
            (identical(
                  other.hintHighScaleLivestreamPublisher,
                  _this.hintHighScaleLivestreamPublisher,
                ) ||
                other.hintHighScaleLivestreamPublisher ==
                    _this.hintHighScaleLivestreamPublisher) &&
            (identical(other.location, _this.location) ||
                other.location == _this.location) &&
            (identical(other.membersLimit, _this.membersLimit) ||
                other.membersLimit == _this.membersLimit) &&
            (identical(other.migratingFrom, _this.migratingFrom) ||
                other.migratingFrom == _this.migratingFrom) &&
            const DeepCollectionEquality().equals(
              other.migratingFromList,
              _this.migratingFromList,
            ) &&
            (identical(other.notify, _this.notify) ||
                other.notify == _this.notify) &&
            const DeepCollectionEquality().equals(
              other.playbackCapabilities,
              _this.playbackCapabilities,
            ) &&
            (identical(other.prefer, _this.prefer) ||
                other.prefer == _this.prefer) &&
            (identical(other.ring, _this.ring) || other.ring == _this.ring) &&
            (identical(other.unifiedSessionId, _this.unifiedSessionId) ||
                other.unifiedSessionId == _this.unifiedSessionId) &&
            (identical(other.video, _this.video) ||
                other.video == _this.video));
  }

  @override
  int get hashCode {
    final _this = this as JoinCallRequest;
    return Object.hash(
      runtimeType,
      _this.create,
      _this.data,
      _this.e2ee,
      _this.hintHighScaleLivestreamPublisher,
      _this.location,
      _this.membersLimit,
      _this.migratingFrom,
      const DeepCollectionEquality().hash(_this.migratingFromList),
      _this.notify,
      const DeepCollectionEquality().hash(_this.playbackCapabilities),
      _this.prefer,
      _this.ring,
      _this.unifiedSessionId,
      _this.video,
    );
  }

  @override
  String toString() {
    final _this = this as JoinCallRequest;
    return 'JoinCallRequest(create: ${_this.create}, data: ${_this.data}, e2ee: ${_this.e2ee}, hintHighScaleLivestreamPublisher: ${_this.hintHighScaleLivestreamPublisher}, location: ${_this.location}, membersLimit: ${_this.membersLimit}, migratingFrom: ${_this.migratingFrom}, migratingFromList: ${_this.migratingFromList}, notify: ${_this.notify}, playbackCapabilities: ${_this.playbackCapabilities}, prefer: ${_this.prefer}, ring: ${_this.ring}, unifiedSessionId: ${_this.unifiedSessionId}, video: ${_this.video})';
  }
}

/// @nodoc
abstract mixin class $JoinCallRequestCopyWith<$Res> {
  factory $JoinCallRequestCopyWith(
    JoinCallRequest value,
    $Res Function(JoinCallRequest) _then,
  ) = _$JoinCallRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? create,
    CallRequest? data,
    bool? e2ee,
    bool? hintHighScaleLivestreamPublisher,
    String location,
    int? membersLimit,
    String? migratingFrom,
    List<String>? migratingFromList,
    bool? notify,
    List<JoinCallRequestPlaybackCapabilities>? playbackCapabilities,
    JoinCallRequestPrefer? prefer,
    bool? ring,
    String? unifiedSessionId,
    bool? video,
  });
}

/// @nodoc
class _$JoinCallRequestCopyWithImpl<$Res>
    implements $JoinCallRequestCopyWith<$Res> {
  _$JoinCallRequestCopyWithImpl(this._self, this._then);

  final JoinCallRequest _self;
  final $Res Function(JoinCallRequest) _then;

  /// Create a copy of JoinCallRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? create = freezed,
    Object? data = freezed,
    Object? e2ee = freezed,
    Object? hintHighScaleLivestreamPublisher = freezed,
    Object? location = null,
    Object? membersLimit = freezed,
    Object? migratingFrom = freezed,
    Object? migratingFromList = freezed,
    Object? notify = freezed,
    Object? playbackCapabilities = freezed,
    Object? prefer = freezed,
    Object? ring = freezed,
    Object? unifiedSessionId = freezed,
    Object? video = freezed,
  }) {
    return _then(
      JoinCallRequest(
        create: freezed == create
            ? _self.create
            : create // ignore: cast_nullable_to_non_nullable
                  as bool?,
        data: freezed == data
            ? _self.data
            : data // ignore: cast_nullable_to_non_nullable
                  as CallRequest?,
        e2ee: freezed == e2ee
            ? _self.e2ee
            : e2ee // ignore: cast_nullable_to_non_nullable
                  as bool?,
        hintHighScaleLivestreamPublisher:
            freezed == hintHighScaleLivestreamPublisher
            ? _self.hintHighScaleLivestreamPublisher
            : hintHighScaleLivestreamPublisher // ignore: cast_nullable_to_non_nullable
                  as bool?,
        location: null == location
            ? _self.location
            : location // ignore: cast_nullable_to_non_nullable
                  as String,
        membersLimit: freezed == membersLimit
            ? _self.membersLimit
            : membersLimit // ignore: cast_nullable_to_non_nullable
                  as int?,
        migratingFrom: freezed == migratingFrom
            ? _self.migratingFrom
            : migratingFrom // ignore: cast_nullable_to_non_nullable
                  as String?,
        migratingFromList: freezed == migratingFromList
            ? _self.migratingFromList
            : migratingFromList // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        notify: freezed == notify
            ? _self.notify
            : notify // ignore: cast_nullable_to_non_nullable
                  as bool?,
        playbackCapabilities: freezed == playbackCapabilities
            ? _self.playbackCapabilities
            : playbackCapabilities // ignore: cast_nullable_to_non_nullable
                  as List<JoinCallRequestPlaybackCapabilities>?,
        prefer: freezed == prefer
            ? _self.prefer
            : prefer // ignore: cast_nullable_to_non_nullable
                  as JoinCallRequestPrefer?,
        ring: freezed == ring
            ? _self.ring
            : ring // ignore: cast_nullable_to_non_nullable
                  as bool?,
        unifiedSessionId: freezed == unifiedSessionId
            ? _self.unifiedSessionId
            : unifiedSessionId // ignore: cast_nullable_to_non_nullable
                  as String?,
        video: freezed == video
            ? _self.video
            : video // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
