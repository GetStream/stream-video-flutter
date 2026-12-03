// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'events.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppUpdatedEvent {
  /// Create a copy of AppUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AppUpdatedEventCopyWith<AppUpdatedEvent> get copyWith =>
      _$AppUpdatedEventCopyWithImpl<AppUpdatedEvent>(
        this as AppUpdatedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AppUpdatedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AppUpdatedEvent &&
            (identical(other.app, _this.app) || other.app == _this.app) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as AppUpdatedEvent;
    return Object.hash(
      runtimeType,
      _this.app,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.receivedAt,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as AppUpdatedEvent;
    return 'AppUpdatedEvent(app: ${_this.app}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, receivedAt: ${_this.receivedAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $AppUpdatedEventCopyWith<$Res> {
  factory $AppUpdatedEventCopyWith(
    AppUpdatedEvent value,
    $Res Function(AppUpdatedEvent) _then,
  ) = _$AppUpdatedEventCopyWithImpl;
  @useResult
  $Res call({
    AppEventResponse app,
    DateTime createdAt,
    Map<String, Object?> custom,
    DateTime? receivedAt,
    String type,
  });
}

/// @nodoc
class _$AppUpdatedEventCopyWithImpl<$Res>
    implements $AppUpdatedEventCopyWith<$Res> {
  _$AppUpdatedEventCopyWithImpl(this._self, this._then);

  final AppUpdatedEvent _self;
  final $Res Function(AppUpdatedEvent) _then;

  /// Create a copy of AppUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? app = null,
    Object? createdAt = null,
    Object? custom = null,
    Object? receivedAt = freezed,
    Object? type = null,
  }) {
    return _then(
      AppUpdatedEvent(
        app: null == app
            ? _self.app
            : app // ignore: cast_nullable_to_non_nullable
                  as AppEventResponse,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$BlockedUserEvent {
  /// Create a copy of BlockedUserEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BlockedUserEventCopyWith<BlockedUserEvent> get copyWith =>
      _$BlockedUserEventCopyWithImpl<BlockedUserEvent>(
        this as BlockedUserEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as BlockedUserEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BlockedUserEvent &&
            (identical(other.blockedByUser, _this.blockedByUser) ||
                other.blockedByUser == _this.blockedByUser) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as BlockedUserEvent;
    return Object.hash(
      runtimeType,
      _this.blockedByUser,
      _this.callCid,
      _this.createdAt,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as BlockedUserEvent;
    return 'BlockedUserEvent(blockedByUser: ${_this.blockedByUser}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $BlockedUserEventCopyWith<$Res> {
  factory $BlockedUserEventCopyWith(
    BlockedUserEvent value,
    $Res Function(BlockedUserEvent) _then,
  ) = _$BlockedUserEventCopyWithImpl;
  @useResult
  $Res call({
    UserResponse? blockedByUser,
    String callCid,
    DateTime createdAt,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$BlockedUserEventCopyWithImpl<$Res>
    implements $BlockedUserEventCopyWith<$Res> {
  _$BlockedUserEventCopyWithImpl(this._self, this._then);

  final BlockedUserEvent _self;
  final $Res Function(BlockedUserEvent) _then;

  /// Create a copy of BlockedUserEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? blockedByUser = freezed,
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      BlockedUserEvent(
        blockedByUser: freezed == blockedByUser
            ? _self.blockedByUser
            : blockedByUser // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$CallAcceptedEvent {
  /// Create a copy of CallAcceptedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallAcceptedEventCopyWith<CallAcceptedEvent> get copyWith =>
      _$CallAcceptedEventCopyWithImpl<CallAcceptedEvent>(
        this as CallAcceptedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallAcceptedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallAcceptedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CallAcceptedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CallAcceptedEvent;
    return 'CallAcceptedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CallAcceptedEventCopyWith<$Res> {
  factory $CallAcceptedEventCopyWith(
    CallAcceptedEvent value,
    $Res Function(CallAcceptedEvent) _then,
  ) = _$CallAcceptedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$CallAcceptedEventCopyWithImpl<$Res>
    implements $CallAcceptedEventCopyWith<$Res> {
  _$CallAcceptedEventCopyWithImpl(this._self, this._then);

  final CallAcceptedEvent _self;
  final $Res Function(CallAcceptedEvent) _then;

  /// Create a copy of CallAcceptedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      CallAcceptedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$CallClosedCaptionsFailedEvent {
  /// Create a copy of CallClosedCaptionsFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallClosedCaptionsFailedEventCopyWith<CallClosedCaptionsFailedEvent>
  get copyWith =>
      _$CallClosedCaptionsFailedEventCopyWithImpl<
        CallClosedCaptionsFailedEvent
      >(this as CallClosedCaptionsFailedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallClosedCaptionsFailedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallClosedCaptionsFailedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallClosedCaptionsFailedEvent;
    return Object.hash(runtimeType, _this.callCid, _this.createdAt, _this.type);
  }

  @override
  String toString() {
    final _this = this as CallClosedCaptionsFailedEvent;
    return 'CallClosedCaptionsFailedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallClosedCaptionsFailedEventCopyWith<$Res> {
  factory $CallClosedCaptionsFailedEventCopyWith(
    CallClosedCaptionsFailedEvent value,
    $Res Function(CallClosedCaptionsFailedEvent) _then,
  ) = _$CallClosedCaptionsFailedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String type});
}

/// @nodoc
class _$CallClosedCaptionsFailedEventCopyWithImpl<$Res>
    implements $CallClosedCaptionsFailedEventCopyWith<$Res> {
  _$CallClosedCaptionsFailedEventCopyWithImpl(this._self, this._then);

  final CallClosedCaptionsFailedEvent _self;
  final $Res Function(CallClosedCaptionsFailedEvent) _then;

  /// Create a copy of CallClosedCaptionsFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
  }) {
    return _then(
      CallClosedCaptionsFailedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallClosedCaptionsStartedEvent {
  /// Create a copy of CallClosedCaptionsStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallClosedCaptionsStartedEventCopyWith<CallClosedCaptionsStartedEvent>
  get copyWith =>
      _$CallClosedCaptionsStartedEventCopyWithImpl<
        CallClosedCaptionsStartedEvent
      >(this as CallClosedCaptionsStartedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallClosedCaptionsStartedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallClosedCaptionsStartedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallClosedCaptionsStartedEvent;
    return Object.hash(runtimeType, _this.callCid, _this.createdAt, _this.type);
  }

  @override
  String toString() {
    final _this = this as CallClosedCaptionsStartedEvent;
    return 'CallClosedCaptionsStartedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallClosedCaptionsStartedEventCopyWith<$Res> {
  factory $CallClosedCaptionsStartedEventCopyWith(
    CallClosedCaptionsStartedEvent value,
    $Res Function(CallClosedCaptionsStartedEvent) _then,
  ) = _$CallClosedCaptionsStartedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String type});
}

/// @nodoc
class _$CallClosedCaptionsStartedEventCopyWithImpl<$Res>
    implements $CallClosedCaptionsStartedEventCopyWith<$Res> {
  _$CallClosedCaptionsStartedEventCopyWithImpl(this._self, this._then);

  final CallClosedCaptionsStartedEvent _self;
  final $Res Function(CallClosedCaptionsStartedEvent) _then;

  /// Create a copy of CallClosedCaptionsStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
  }) {
    return _then(
      CallClosedCaptionsStartedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallClosedCaptionsStoppedEvent {
  /// Create a copy of CallClosedCaptionsStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallClosedCaptionsStoppedEventCopyWith<CallClosedCaptionsStoppedEvent>
  get copyWith =>
      _$CallClosedCaptionsStoppedEventCopyWithImpl<
        CallClosedCaptionsStoppedEvent
      >(this as CallClosedCaptionsStoppedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallClosedCaptionsStoppedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallClosedCaptionsStoppedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallClosedCaptionsStoppedEvent;
    return Object.hash(runtimeType, _this.callCid, _this.createdAt, _this.type);
  }

  @override
  String toString() {
    final _this = this as CallClosedCaptionsStoppedEvent;
    return 'CallClosedCaptionsStoppedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallClosedCaptionsStoppedEventCopyWith<$Res> {
  factory $CallClosedCaptionsStoppedEventCopyWith(
    CallClosedCaptionsStoppedEvent value,
    $Res Function(CallClosedCaptionsStoppedEvent) _then,
  ) = _$CallClosedCaptionsStoppedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String type});
}

/// @nodoc
class _$CallClosedCaptionsStoppedEventCopyWithImpl<$Res>
    implements $CallClosedCaptionsStoppedEventCopyWith<$Res> {
  _$CallClosedCaptionsStoppedEventCopyWithImpl(this._self, this._then);

  final CallClosedCaptionsStoppedEvent _self;
  final $Res Function(CallClosedCaptionsStoppedEvent) _then;

  /// Create a copy of CallClosedCaptionsStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
  }) {
    return _then(
      CallClosedCaptionsStoppedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallCreatedEvent {
  /// Create a copy of CallCreatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallCreatedEventCopyWith<CallCreatedEvent> get copyWith =>
      _$CallCreatedEventCopyWithImpl<CallCreatedEvent>(
        this as CallCreatedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallCreatedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallCreatedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallCreatedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.members),
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallCreatedEvent;
    return 'CallCreatedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, members: ${_this.members}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallCreatedEventCopyWith<$Res> {
  factory $CallCreatedEventCopyWith(
    CallCreatedEvent value,
    $Res Function(CallCreatedEvent) _then,
  ) = _$CallCreatedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    List<MemberResponse> members,
    String type,
  });
}

/// @nodoc
class _$CallCreatedEventCopyWithImpl<$Res>
    implements $CallCreatedEventCopyWith<$Res> {
  _$CallCreatedEventCopyWithImpl(this._self, this._then);

  final CallCreatedEvent _self;
  final $Res Function(CallCreatedEvent) _then;

  /// Create a copy of CallCreatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? members = null,
    Object? type = null,
  }) {
    return _then(
      CallCreatedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallDataEvent {
  /// Create a copy of CallDataEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallDataEventCopyWith<CallDataEvent> get copyWith =>
      _$CallDataEventCopyWithImpl<CallDataEvent>(
        this as CallDataEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallDataEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallDataEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.data, _this.data) &&
            (identical(other.seq, _this.seq) || other.seq == _this.seq) &&
            (identical(other.topic, _this.topic) ||
                other.topic == _this.topic) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as CallDataEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.data),
      _this.seq,
      _this.topic,
      _this.type,
      _this.userId,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as CallDataEvent;
    return 'CallDataEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, data: ${_this.data}, seq: ${_this.seq}, topic: ${_this.topic}, type: ${_this.type}, userId: ${_this.userId}, userSessionId: ${_this.userSessionId})';
  }
}

/// @nodoc
abstract mixin class $CallDataEventCopyWith<$Res> {
  factory $CallDataEventCopyWith(
    CallDataEvent value,
    $Res Function(CallDataEvent) _then,
  ) = _$CallDataEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    Map<String, Object?> data,
    int seq,
    String topic,
    String type,
    String userId,
    String userSessionId,
  });
}

/// @nodoc
class _$CallDataEventCopyWithImpl<$Res>
    implements $CallDataEventCopyWith<$Res> {
  _$CallDataEventCopyWithImpl(this._self, this._then);

  final CallDataEvent _self;
  final $Res Function(CallDataEvent) _then;

  /// Create a copy of CallDataEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? data = null,
    Object? seq = null,
    Object? topic = null,
    Object? type = null,
    Object? userId = null,
    Object? userSessionId = null,
  }) {
    return _then(
      CallDataEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        data: null == data
            ? _self.data
            : data // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        seq: null == seq
            ? _self.seq
            : seq // ignore: cast_nullable_to_non_nullable
                  as int,
        topic: null == topic
            ? _self.topic
            : topic // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
        userSessionId: null == userSessionId
            ? _self.userSessionId
            : userSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallDeletedEvent {
  /// Create a copy of CallDeletedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallDeletedEventCopyWith<CallDeletedEvent> get copyWith =>
      _$CallDeletedEventCopyWithImpl<CallDeletedEvent>(
        this as CallDeletedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallDeletedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallDeletedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallDeletedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallDeletedEvent;
    return 'CallDeletedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallDeletedEventCopyWith<$Res> {
  factory $CallDeletedEventCopyWith(
    CallDeletedEvent value,
    $Res Function(CallDeletedEvent) _then,
  ) = _$CallDeletedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String type,
  });
}

/// @nodoc
class _$CallDeletedEventCopyWithImpl<$Res>
    implements $CallDeletedEventCopyWith<$Res> {
  _$CallDeletedEventCopyWithImpl(this._self, this._then);

  final CallDeletedEvent _self;
  final $Res Function(CallDeletedEvent) _then;

  /// Create a copy of CallDeletedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
  }) {
    return _then(
      CallDeletedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallDTMFEvent {
  /// Create a copy of CallDTMFEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallDTMFEventCopyWith<CallDTMFEvent> get copyWith =>
      _$CallDTMFEventCopyWithImpl<CallDTMFEvent>(
        this as CallDTMFEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallDTMFEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallDTMFEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.digit, _this.digit) ||
                other.digit == _this.digit) &&
            (identical(other.durationMs, _this.durationMs) ||
                other.durationMs == _this.durationMs) &&
            (identical(other.seqNumber, _this.seqNumber) ||
                other.seqNumber == _this.seqNumber) &&
            (identical(other.timestamp, _this.timestamp) ||
                other.timestamp == _this.timestamp) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CallDTMFEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.digit,
      _this.durationMs,
      _this.seqNumber,
      _this.timestamp,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CallDTMFEvent;
    return 'CallDTMFEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, digit: ${_this.digit}, durationMs: ${_this.durationMs}, seqNumber: ${_this.seqNumber}, timestamp: ${_this.timestamp}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CallDTMFEventCopyWith<$Res> {
  factory $CallDTMFEventCopyWith(
    CallDTMFEvent value,
    $Res Function(CallDTMFEvent) _then,
  ) = _$CallDTMFEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    String digit,
    int durationMs,
    int seqNumber,
    DateTime timestamp,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$CallDTMFEventCopyWithImpl<$Res>
    implements $CallDTMFEventCopyWith<$Res> {
  _$CallDTMFEventCopyWithImpl(this._self, this._then);

  final CallDTMFEvent _self;
  final $Res Function(CallDTMFEvent) _then;

  /// Create a copy of CallDTMFEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? digit = null,
    Object? durationMs = null,
    Object? seqNumber = null,
    Object? timestamp = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      CallDTMFEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        digit: null == digit
            ? _self.digit
            : digit // ignore: cast_nullable_to_non_nullable
                  as String,
        durationMs: null == durationMs
            ? _self.durationMs
            : durationMs // ignore: cast_nullable_to_non_nullable
                  as int,
        seqNumber: null == seqNumber
            ? _self.seqNumber
            : seqNumber // ignore: cast_nullable_to_non_nullable
                  as int,
        timestamp: null == timestamp
            ? _self.timestamp
            : timestamp // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$CallEndedEvent {
  /// Create a copy of CallEndedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallEndedEventCopyWith<CallEndedEvent> get copyWith =>
      _$CallEndedEventCopyWithImpl<CallEndedEvent>(
        this as CallEndedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallEndedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallEndedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CallEndedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.members),
      _this.reason,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CallEndedEvent;
    return 'CallEndedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, members: ${_this.members}, reason: ${_this.reason}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CallEndedEventCopyWith<$Res> {
  factory $CallEndedEventCopyWith(
    CallEndedEvent value,
    $Res Function(CallEndedEvent) _then,
  ) = _$CallEndedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    List<MemberResponse>? members,
    String? reason,
    String type,
    UserResponse? user,
  });
}

/// @nodoc
class _$CallEndedEventCopyWithImpl<$Res>
    implements $CallEndedEventCopyWith<$Res> {
  _$CallEndedEventCopyWithImpl(this._self, this._then);

  final CallEndedEvent _self;
  final $Res Function(CallEndedEvent) _then;

  /// Create a copy of CallEndedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? members = freezed,
    Object? reason = freezed,
    Object? type = null,
    Object? user = freezed,
  }) {
    return _then(
      CallEndedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        members: freezed == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>?,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: freezed == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
      ),
    );
  }
}

/// @nodoc
mixin _$CallFrameRecordingFailedEvent {
  /// Create a copy of CallFrameRecordingFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallFrameRecordingFailedEventCopyWith<CallFrameRecordingFailedEvent>
  get copyWith =>
      _$CallFrameRecordingFailedEventCopyWithImpl<
        CallFrameRecordingFailedEvent
      >(this as CallFrameRecordingFailedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallFrameRecordingFailedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallFrameRecordingFailedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallFrameRecordingFailedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.egressId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallFrameRecordingFailedEvent;
    return 'CallFrameRecordingFailedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallFrameRecordingFailedEventCopyWith<$Res> {
  factory $CallFrameRecordingFailedEventCopyWith(
    CallFrameRecordingFailedEvent value,
    $Res Function(CallFrameRecordingFailedEvent) _then,
  ) = _$CallFrameRecordingFailedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String egressId,
    String type,
  });
}

/// @nodoc
class _$CallFrameRecordingFailedEventCopyWithImpl<$Res>
    implements $CallFrameRecordingFailedEventCopyWith<$Res> {
  _$CallFrameRecordingFailedEventCopyWithImpl(this._self, this._then);

  final CallFrameRecordingFailedEvent _self;
  final $Res Function(CallFrameRecordingFailedEvent) _then;

  /// Create a copy of CallFrameRecordingFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? type = null,
  }) {
    return _then(
      CallFrameRecordingFailedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallFrameRecordingFrameReadyEvent {
  /// Create a copy of CallFrameRecordingFrameReadyEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallFrameRecordingFrameReadyEventCopyWith<CallFrameRecordingFrameReadyEvent>
  get copyWith =>
      _$CallFrameRecordingFrameReadyEventCopyWithImpl<
        CallFrameRecordingFrameReadyEvent
      >(this as CallFrameRecordingFrameReadyEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallFrameRecordingFrameReadyEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallFrameRecordingFrameReadyEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.capturedAt, _this.capturedAt) ||
                other.capturedAt == _this.capturedAt) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.trackType, _this.trackType) ||
                other.trackType == _this.trackType) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.url, _this.url) || other.url == _this.url) &&
            const DeepCollectionEquality().equals(other.users, _this.users));
  }

  @override
  int get hashCode {
    final _this = this as CallFrameRecordingFrameReadyEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.capturedAt,
      _this.createdAt,
      _this.egressId,
      _this.sessionId,
      _this.trackType,
      _this.type,
      _this.url,
      const DeepCollectionEquality().hash(_this.users),
    );
  }

  @override
  String toString() {
    final _this = this as CallFrameRecordingFrameReadyEvent;
    return 'CallFrameRecordingFrameReadyEvent(callCid: ${_this.callCid}, capturedAt: ${_this.capturedAt}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, sessionId: ${_this.sessionId}, trackType: ${_this.trackType}, type: ${_this.type}, url: ${_this.url}, users: ${_this.users})';
  }
}

/// @nodoc
abstract mixin class $CallFrameRecordingFrameReadyEventCopyWith<$Res> {
  factory $CallFrameRecordingFrameReadyEventCopyWith(
    CallFrameRecordingFrameReadyEvent value,
    $Res Function(CallFrameRecordingFrameReadyEvent) _then,
  ) = _$CallFrameRecordingFrameReadyEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime capturedAt,
    DateTime createdAt,
    String egressId,
    String sessionId,
    String trackType,
    String type,
    String url,
    Map<String, UserResponse> users,
  });
}

/// @nodoc
class _$CallFrameRecordingFrameReadyEventCopyWithImpl<$Res>
    implements $CallFrameRecordingFrameReadyEventCopyWith<$Res> {
  _$CallFrameRecordingFrameReadyEventCopyWithImpl(this._self, this._then);

  final CallFrameRecordingFrameReadyEvent _self;
  final $Res Function(CallFrameRecordingFrameReadyEvent) _then;

  /// Create a copy of CallFrameRecordingFrameReadyEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? capturedAt = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? sessionId = null,
    Object? trackType = null,
    Object? type = null,
    Object? url = null,
    Object? users = null,
  }) {
    return _then(
      CallFrameRecordingFrameReadyEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        capturedAt: null == capturedAt
            ? _self.capturedAt
            : capturedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        trackType: null == trackType
            ? _self.trackType
            : trackType // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        url: null == url
            ? _self.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String,
        users: null == users
            ? _self.users
            : users // ignore: cast_nullable_to_non_nullable
                  as Map<String, UserResponse>,
      ),
    );
  }
}

/// @nodoc
mixin _$CallFrameRecordingStartedEvent {
  /// Create a copy of CallFrameRecordingStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallFrameRecordingStartedEventCopyWith<CallFrameRecordingStartedEvent>
  get copyWith =>
      _$CallFrameRecordingStartedEventCopyWithImpl<
        CallFrameRecordingStartedEvent
      >(this as CallFrameRecordingStartedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallFrameRecordingStartedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallFrameRecordingStartedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallFrameRecordingStartedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.egressId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallFrameRecordingStartedEvent;
    return 'CallFrameRecordingStartedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallFrameRecordingStartedEventCopyWith<$Res> {
  factory $CallFrameRecordingStartedEventCopyWith(
    CallFrameRecordingStartedEvent value,
    $Res Function(CallFrameRecordingStartedEvent) _then,
  ) = _$CallFrameRecordingStartedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String egressId,
    String type,
  });
}

/// @nodoc
class _$CallFrameRecordingStartedEventCopyWithImpl<$Res>
    implements $CallFrameRecordingStartedEventCopyWith<$Res> {
  _$CallFrameRecordingStartedEventCopyWithImpl(this._self, this._then);

  final CallFrameRecordingStartedEvent _self;
  final $Res Function(CallFrameRecordingStartedEvent) _then;

  /// Create a copy of CallFrameRecordingStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? type = null,
  }) {
    return _then(
      CallFrameRecordingStartedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallFrameRecordingStoppedEvent {
  /// Create a copy of CallFrameRecordingStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallFrameRecordingStoppedEventCopyWith<CallFrameRecordingStoppedEvent>
  get copyWith =>
      _$CallFrameRecordingStoppedEventCopyWithImpl<
        CallFrameRecordingStoppedEvent
      >(this as CallFrameRecordingStoppedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallFrameRecordingStoppedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallFrameRecordingStoppedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallFrameRecordingStoppedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.egressId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallFrameRecordingStoppedEvent;
    return 'CallFrameRecordingStoppedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallFrameRecordingStoppedEventCopyWith<$Res> {
  factory $CallFrameRecordingStoppedEventCopyWith(
    CallFrameRecordingStoppedEvent value,
    $Res Function(CallFrameRecordingStoppedEvent) _then,
  ) = _$CallFrameRecordingStoppedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String egressId,
    String type,
  });
}

/// @nodoc
class _$CallFrameRecordingStoppedEventCopyWithImpl<$Res>
    implements $CallFrameRecordingStoppedEventCopyWith<$Res> {
  _$CallFrameRecordingStoppedEventCopyWithImpl(this._self, this._then);

  final CallFrameRecordingStoppedEvent _self;
  final $Res Function(CallFrameRecordingStoppedEvent) _then;

  /// Create a copy of CallFrameRecordingStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? type = null,
  }) {
    return _then(
      CallFrameRecordingStoppedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallHLSBroadcastingFailedEvent {
  /// Create a copy of CallHLSBroadcastingFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallHLSBroadcastingFailedEventCopyWith<CallHLSBroadcastingFailedEvent>
  get copyWith =>
      _$CallHLSBroadcastingFailedEventCopyWithImpl<
        CallHLSBroadcastingFailedEvent
      >(this as CallHLSBroadcastingFailedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallHLSBroadcastingFailedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallHLSBroadcastingFailedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallHLSBroadcastingFailedEvent;
    return Object.hash(runtimeType, _this.callCid, _this.createdAt, _this.type);
  }

  @override
  String toString() {
    final _this = this as CallHLSBroadcastingFailedEvent;
    return 'CallHLSBroadcastingFailedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallHLSBroadcastingFailedEventCopyWith<$Res> {
  factory $CallHLSBroadcastingFailedEventCopyWith(
    CallHLSBroadcastingFailedEvent value,
    $Res Function(CallHLSBroadcastingFailedEvent) _then,
  ) = _$CallHLSBroadcastingFailedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String type});
}

/// @nodoc
class _$CallHLSBroadcastingFailedEventCopyWithImpl<$Res>
    implements $CallHLSBroadcastingFailedEventCopyWith<$Res> {
  _$CallHLSBroadcastingFailedEventCopyWithImpl(this._self, this._then);

  final CallHLSBroadcastingFailedEvent _self;
  final $Res Function(CallHLSBroadcastingFailedEvent) _then;

  /// Create a copy of CallHLSBroadcastingFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
  }) {
    return _then(
      CallHLSBroadcastingFailedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallHLSBroadcastingStartedEvent {
  /// Create a copy of CallHLSBroadcastingStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallHLSBroadcastingStartedEventCopyWith<CallHLSBroadcastingStartedEvent>
  get copyWith =>
      _$CallHLSBroadcastingStartedEventCopyWithImpl<
        CallHLSBroadcastingStartedEvent
      >(this as CallHLSBroadcastingStartedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallHLSBroadcastingStartedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallHLSBroadcastingStartedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.hlsPlaylistUrl, _this.hlsPlaylistUrl) ||
                other.hlsPlaylistUrl == _this.hlsPlaylistUrl) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallHLSBroadcastingStartedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.hlsPlaylistUrl,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallHLSBroadcastingStartedEvent;
    return 'CallHLSBroadcastingStartedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, hlsPlaylistUrl: ${_this.hlsPlaylistUrl}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallHLSBroadcastingStartedEventCopyWith<$Res> {
  factory $CallHLSBroadcastingStartedEventCopyWith(
    CallHLSBroadcastingStartedEvent value,
    $Res Function(CallHLSBroadcastingStartedEvent) _then,
  ) = _$CallHLSBroadcastingStartedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String hlsPlaylistUrl,
    String type,
  });
}

/// @nodoc
class _$CallHLSBroadcastingStartedEventCopyWithImpl<$Res>
    implements $CallHLSBroadcastingStartedEventCopyWith<$Res> {
  _$CallHLSBroadcastingStartedEventCopyWithImpl(this._self, this._then);

  final CallHLSBroadcastingStartedEvent _self;
  final $Res Function(CallHLSBroadcastingStartedEvent) _then;

  /// Create a copy of CallHLSBroadcastingStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? hlsPlaylistUrl = null,
    Object? type = null,
  }) {
    return _then(
      CallHLSBroadcastingStartedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        hlsPlaylistUrl: null == hlsPlaylistUrl
            ? _self.hlsPlaylistUrl
            : hlsPlaylistUrl // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallHLSBroadcastingStoppedEvent {
  /// Create a copy of CallHLSBroadcastingStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallHLSBroadcastingStoppedEventCopyWith<CallHLSBroadcastingStoppedEvent>
  get copyWith =>
      _$CallHLSBroadcastingStoppedEventCopyWithImpl<
        CallHLSBroadcastingStoppedEvent
      >(this as CallHLSBroadcastingStoppedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallHLSBroadcastingStoppedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallHLSBroadcastingStoppedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallHLSBroadcastingStoppedEvent;
    return Object.hash(runtimeType, _this.callCid, _this.createdAt, _this.type);
  }

  @override
  String toString() {
    final _this = this as CallHLSBroadcastingStoppedEvent;
    return 'CallHLSBroadcastingStoppedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallHLSBroadcastingStoppedEventCopyWith<$Res> {
  factory $CallHLSBroadcastingStoppedEventCopyWith(
    CallHLSBroadcastingStoppedEvent value,
    $Res Function(CallHLSBroadcastingStoppedEvent) _then,
  ) = _$CallHLSBroadcastingStoppedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String type});
}

/// @nodoc
class _$CallHLSBroadcastingStoppedEventCopyWithImpl<$Res>
    implements $CallHLSBroadcastingStoppedEventCopyWith<$Res> {
  _$CallHLSBroadcastingStoppedEventCopyWithImpl(this._self, this._then);

  final CallHLSBroadcastingStoppedEvent _self;
  final $Res Function(CallHLSBroadcastingStoppedEvent) _then;

  /// Create a copy of CallHLSBroadcastingStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
  }) {
    return _then(
      CallHLSBroadcastingStoppedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallLiveStartedEvent {
  /// Create a copy of CallLiveStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallLiveStartedEventCopyWith<CallLiveStartedEvent> get copyWith =>
      _$CallLiveStartedEventCopyWithImpl<CallLiveStartedEvent>(
        this as CallLiveStartedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallLiveStartedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallLiveStartedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallLiveStartedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallLiveStartedEvent;
    return 'CallLiveStartedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallLiveStartedEventCopyWith<$Res> {
  factory $CallLiveStartedEventCopyWith(
    CallLiveStartedEvent value,
    $Res Function(CallLiveStartedEvent) _then,
  ) = _$CallLiveStartedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String type,
  });
}

/// @nodoc
class _$CallLiveStartedEventCopyWithImpl<$Res>
    implements $CallLiveStartedEventCopyWith<$Res> {
  _$CallLiveStartedEventCopyWithImpl(this._self, this._then);

  final CallLiveStartedEvent _self;
  final $Res Function(CallLiveStartedEvent) _then;

  /// Create a copy of CallLiveStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
  }) {
    return _then(
      CallLiveStartedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallMemberAddedEvent {
  /// Create a copy of CallMemberAddedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallMemberAddedEventCopyWith<CallMemberAddedEvent> get copyWith =>
      _$CallMemberAddedEventCopyWithImpl<CallMemberAddedEvent>(
        this as CallMemberAddedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallMemberAddedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallMemberAddedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallMemberAddedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.members),
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallMemberAddedEvent;
    return 'CallMemberAddedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, members: ${_this.members}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallMemberAddedEventCopyWith<$Res> {
  factory $CallMemberAddedEventCopyWith(
    CallMemberAddedEvent value,
    $Res Function(CallMemberAddedEvent) _then,
  ) = _$CallMemberAddedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    List<MemberResponse> members,
    String type,
  });
}

/// @nodoc
class _$CallMemberAddedEventCopyWithImpl<$Res>
    implements $CallMemberAddedEventCopyWith<$Res> {
  _$CallMemberAddedEventCopyWithImpl(this._self, this._then);

  final CallMemberAddedEvent _self;
  final $Res Function(CallMemberAddedEvent) _then;

  /// Create a copy of CallMemberAddedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? members = null,
    Object? type = null,
  }) {
    return _then(
      CallMemberAddedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallMemberRemovedEvent {
  /// Create a copy of CallMemberRemovedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallMemberRemovedEventCopyWith<CallMemberRemovedEvent> get copyWith =>
      _$CallMemberRemovedEventCopyWithImpl<CallMemberRemovedEvent>(
        this as CallMemberRemovedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallMemberRemovedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallMemberRemovedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallMemberRemovedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.members),
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallMemberRemovedEvent;
    return 'CallMemberRemovedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, members: ${_this.members}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallMemberRemovedEventCopyWith<$Res> {
  factory $CallMemberRemovedEventCopyWith(
    CallMemberRemovedEvent value,
    $Res Function(CallMemberRemovedEvent) _then,
  ) = _$CallMemberRemovedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    List<String> members,
    String type,
  });
}

/// @nodoc
class _$CallMemberRemovedEventCopyWithImpl<$Res>
    implements $CallMemberRemovedEventCopyWith<$Res> {
  _$CallMemberRemovedEventCopyWithImpl(this._self, this._then);

  final CallMemberRemovedEvent _self;
  final $Res Function(CallMemberRemovedEvent) _then;

  /// Create a copy of CallMemberRemovedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? members = null,
    Object? type = null,
  }) {
    return _then(
      CallMemberRemovedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallMemberUpdatedEvent {
  /// Create a copy of CallMemberUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallMemberUpdatedEventCopyWith<CallMemberUpdatedEvent> get copyWith =>
      _$CallMemberUpdatedEventCopyWithImpl<CallMemberUpdatedEvent>(
        this as CallMemberUpdatedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallMemberUpdatedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallMemberUpdatedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallMemberUpdatedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.members),
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallMemberUpdatedEvent;
    return 'CallMemberUpdatedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, members: ${_this.members}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallMemberUpdatedEventCopyWith<$Res> {
  factory $CallMemberUpdatedEventCopyWith(
    CallMemberUpdatedEvent value,
    $Res Function(CallMemberUpdatedEvent) _then,
  ) = _$CallMemberUpdatedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    List<MemberResponse> members,
    String type,
  });
}

/// @nodoc
class _$CallMemberUpdatedEventCopyWithImpl<$Res>
    implements $CallMemberUpdatedEventCopyWith<$Res> {
  _$CallMemberUpdatedEventCopyWithImpl(this._self, this._then);

  final CallMemberUpdatedEvent _self;
  final $Res Function(CallMemberUpdatedEvent) _then;

  /// Create a copy of CallMemberUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? members = null,
    Object? type = null,
  }) {
    return _then(
      CallMemberUpdatedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallMemberUpdatedPermissionEvent {
  /// Create a copy of CallMemberUpdatedPermissionEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallMemberUpdatedPermissionEventCopyWith<CallMemberUpdatedPermissionEvent>
  get copyWith =>
      _$CallMemberUpdatedPermissionEventCopyWithImpl<
        CallMemberUpdatedPermissionEvent
      >(this as CallMemberUpdatedPermissionEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallMemberUpdatedPermissionEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallMemberUpdatedPermissionEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            const DeepCollectionEquality().equals(
              other.capabilitiesByRole,
              _this.capabilitiesByRole,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallMemberUpdatedPermissionEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      const DeepCollectionEquality().hash(_this.capabilitiesByRole),
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.members),
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallMemberUpdatedPermissionEvent;
    return 'CallMemberUpdatedPermissionEvent(call: ${_this.call}, callCid: ${_this.callCid}, capabilitiesByRole: ${_this.capabilitiesByRole}, createdAt: ${_this.createdAt}, members: ${_this.members}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallMemberUpdatedPermissionEventCopyWith<$Res> {
  factory $CallMemberUpdatedPermissionEventCopyWith(
    CallMemberUpdatedPermissionEvent value,
    $Res Function(CallMemberUpdatedPermissionEvent) _then,
  ) = _$CallMemberUpdatedPermissionEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    Map<String, List<String>> capabilitiesByRole,
    DateTime createdAt,
    List<MemberResponse> members,
    String type,
  });
}

/// @nodoc
class _$CallMemberUpdatedPermissionEventCopyWithImpl<$Res>
    implements $CallMemberUpdatedPermissionEventCopyWith<$Res> {
  _$CallMemberUpdatedPermissionEventCopyWithImpl(this._self, this._then);

  final CallMemberUpdatedPermissionEvent _self;
  final $Res Function(CallMemberUpdatedPermissionEvent) _then;

  /// Create a copy of CallMemberUpdatedPermissionEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? capabilitiesByRole = null,
    Object? createdAt = null,
    Object? members = null,
    Object? type = null,
  }) {
    return _then(
      CallMemberUpdatedPermissionEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        capabilitiesByRole: null == capabilitiesByRole
            ? _self.capabilitiesByRole
            : capabilitiesByRole // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<String>>,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallMissedEvent {
  /// Create a copy of CallMissedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallMissedEventCopyWith<CallMissedEvent> get copyWith =>
      _$CallMissedEventCopyWithImpl<CallMissedEvent>(
        this as CallMissedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallMissedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallMissedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.notifyUser, _this.notifyUser) ||
                other.notifyUser == _this.notifyUser) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CallMissedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.members),
      _this.notifyUser,
      _this.sessionId,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CallMissedEvent;
    return 'CallMissedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, members: ${_this.members}, notifyUser: ${_this.notifyUser}, sessionId: ${_this.sessionId}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CallMissedEventCopyWith<$Res> {
  factory $CallMissedEventCopyWith(
    CallMissedEvent value,
    $Res Function(CallMissedEvent) _then,
  ) = _$CallMissedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    List<MemberResponse> members,
    bool notifyUser,
    String sessionId,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$CallMissedEventCopyWithImpl<$Res>
    implements $CallMissedEventCopyWith<$Res> {
  _$CallMissedEventCopyWithImpl(this._self, this._then);

  final CallMissedEvent _self;
  final $Res Function(CallMissedEvent) _then;

  /// Create a copy of CallMissedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? members = null,
    Object? notifyUser = null,
    Object? sessionId = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      CallMissedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>,
        notifyUser: null == notifyUser
            ? _self.notifyUser
            : notifyUser // ignore: cast_nullable_to_non_nullable
                  as bool,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$CallModerationBlurEvent {
  /// Create a copy of CallModerationBlurEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallModerationBlurEventCopyWith<CallModerationBlurEvent> get copyWith =>
      _$CallModerationBlurEventCopyWithImpl<CallModerationBlurEvent>(
        this as CallModerationBlurEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallModerationBlurEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallModerationBlurEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as CallModerationBlurEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.type,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as CallModerationBlurEvent;
    return 'CallModerationBlurEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, type: ${_this.type}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $CallModerationBlurEventCopyWith<$Res> {
  factory $CallModerationBlurEventCopyWith(
    CallModerationBlurEvent value,
    $Res Function(CallModerationBlurEvent) _then,
  ) = _$CallModerationBlurEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    Map<String, Object?> custom,
    String type,
    String userId,
  });
}

/// @nodoc
class _$CallModerationBlurEventCopyWithImpl<$Res>
    implements $CallModerationBlurEventCopyWith<$Res> {
  _$CallModerationBlurEventCopyWithImpl(this._self, this._then);

  final CallModerationBlurEvent _self;
  final $Res Function(CallModerationBlurEvent) _then;

  /// Create a copy of CallModerationBlurEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? custom = null,
    Object? type = null,
    Object? userId = null,
  }) {
    return _then(
      CallModerationBlurEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallModerationWarningEvent {
  /// Create a copy of CallModerationWarningEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallModerationWarningEventCopyWith<CallModerationWarningEvent>
  get copyWith =>
      _$CallModerationWarningEventCopyWithImpl<CallModerationWarningEvent>(
        this as CallModerationWarningEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallModerationWarningEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallModerationWarningEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as CallModerationWarningEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.message,
      _this.type,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as CallModerationWarningEvent;
    return 'CallModerationWarningEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, message: ${_this.message}, type: ${_this.type}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $CallModerationWarningEventCopyWith<$Res> {
  factory $CallModerationWarningEventCopyWith(
    CallModerationWarningEvent value,
    $Res Function(CallModerationWarningEvent) _then,
  ) = _$CallModerationWarningEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    Map<String, Object?> custom,
    String message,
    String type,
    String userId,
  });
}

/// @nodoc
class _$CallModerationWarningEventCopyWithImpl<$Res>
    implements $CallModerationWarningEventCopyWith<$Res> {
  _$CallModerationWarningEventCopyWithImpl(this._self, this._then);

  final CallModerationWarningEvent _self;
  final $Res Function(CallModerationWarningEvent) _then;

  /// Create a copy of CallModerationWarningEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? custom = null,
    Object? message = null,
    Object? type = null,
    Object? userId = null,
  }) {
    return _then(
      CallModerationWarningEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        message: null == message
            ? _self.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallNotificationEvent {
  /// Create a copy of CallNotificationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallNotificationEventCopyWith<CallNotificationEvent> get copyWith =>
      _$CallNotificationEventCopyWithImpl<CallNotificationEvent>(
        this as CallNotificationEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallNotificationEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallNotificationEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CallNotificationEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.members),
      _this.sessionId,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CallNotificationEvent;
    return 'CallNotificationEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, members: ${_this.members}, sessionId: ${_this.sessionId}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CallNotificationEventCopyWith<$Res> {
  factory $CallNotificationEventCopyWith(
    CallNotificationEvent value,
    $Res Function(CallNotificationEvent) _then,
  ) = _$CallNotificationEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    List<MemberResponse> members,
    String sessionId,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$CallNotificationEventCopyWithImpl<$Res>
    implements $CallNotificationEventCopyWith<$Res> {
  _$CallNotificationEventCopyWithImpl(this._self, this._then);

  final CallNotificationEvent _self;
  final $Res Function(CallNotificationEvent) _then;

  /// Create a copy of CallNotificationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? members = null,
    Object? sessionId = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      CallNotificationEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$CallReactionEvent {
  /// Create a copy of CallReactionEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallReactionEventCopyWith<CallReactionEvent> get copyWith =>
      _$CallReactionEventCopyWithImpl<CallReactionEvent>(
        this as CallReactionEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallReactionEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallReactionEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.reaction, _this.reaction) ||
                other.reaction == _this.reaction) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallReactionEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.reaction,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallReactionEvent;
    return 'CallReactionEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, reaction: ${_this.reaction}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallReactionEventCopyWith<$Res> {
  factory $CallReactionEventCopyWith(
    CallReactionEvent value,
    $Res Function(CallReactionEvent) _then,
  ) = _$CallReactionEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    VideoReactionResponse reaction,
    String type,
  });
}

/// @nodoc
class _$CallReactionEventCopyWithImpl<$Res>
    implements $CallReactionEventCopyWith<$Res> {
  _$CallReactionEventCopyWithImpl(this._self, this._then);

  final CallReactionEvent _self;
  final $Res Function(CallReactionEvent) _then;

  /// Create a copy of CallReactionEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? reaction = null,
    Object? type = null,
  }) {
    return _then(
      CallReactionEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        reaction: null == reaction
            ? _self.reaction
            : reaction // ignore: cast_nullable_to_non_nullable
                  as VideoReactionResponse,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallRecordingFailedEvent {
  /// Create a copy of CallRecordingFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallRecordingFailedEventCopyWith<CallRecordingFailedEvent> get copyWith =>
      _$CallRecordingFailedEventCopyWithImpl<CallRecordingFailedEvent>(
        this as CallRecordingFailedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallRecordingFailedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRecordingFailedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.recordingType, _this.recordingType) ||
                other.recordingType == _this.recordingType) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallRecordingFailedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.egressId,
      _this.recordingType,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallRecordingFailedEvent;
    return 'CallRecordingFailedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, recordingType: ${_this.recordingType}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallRecordingFailedEventCopyWith<$Res> {
  factory $CallRecordingFailedEventCopyWith(
    CallRecordingFailedEvent value,
    $Res Function(CallRecordingFailedEvent) _then,
  ) = _$CallRecordingFailedEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    String egressId,
    RecordingType recordingType,
    String type,
  });
}

/// @nodoc
class _$CallRecordingFailedEventCopyWithImpl<$Res>
    implements $CallRecordingFailedEventCopyWith<$Res> {
  _$CallRecordingFailedEventCopyWithImpl(this._self, this._then);

  final CallRecordingFailedEvent _self;
  final $Res Function(CallRecordingFailedEvent) _then;

  /// Create a copy of CallRecordingFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? recordingType = null,
    Object? type = null,
  }) {
    return _then(
      CallRecordingFailedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        recordingType: null == recordingType
            ? _self.recordingType
            : recordingType // ignore: cast_nullable_to_non_nullable
                  as RecordingType,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallRecordingReadyEvent {
  /// Create a copy of CallRecordingReadyEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallRecordingReadyEventCopyWith<CallRecordingReadyEvent> get copyWith =>
      _$CallRecordingReadyEventCopyWithImpl<CallRecordingReadyEvent>(
        this as CallRecordingReadyEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallRecordingReadyEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRecordingReadyEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.callRecording, _this.callRecording) ||
                other.callRecording == _this.callRecording) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.recordingType, _this.recordingType) ||
                other.recordingType == _this.recordingType) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallRecordingReadyEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.callRecording,
      _this.createdAt,
      _this.egressId,
      _this.recordingType,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallRecordingReadyEvent;
    return 'CallRecordingReadyEvent(callCid: ${_this.callCid}, callRecording: ${_this.callRecording}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, recordingType: ${_this.recordingType}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallRecordingReadyEventCopyWith<$Res> {
  factory $CallRecordingReadyEventCopyWith(
    CallRecordingReadyEvent value,
    $Res Function(CallRecordingReadyEvent) _then,
  ) = _$CallRecordingReadyEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    CallRecording callRecording,
    DateTime createdAt,
    String egressId,
    RecordingType recordingType,
    String type,
  });
}

/// @nodoc
class _$CallRecordingReadyEventCopyWithImpl<$Res>
    implements $CallRecordingReadyEventCopyWith<$Res> {
  _$CallRecordingReadyEventCopyWithImpl(this._self, this._then);

  final CallRecordingReadyEvent _self;
  final $Res Function(CallRecordingReadyEvent) _then;

  /// Create a copy of CallRecordingReadyEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? callRecording = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? recordingType = null,
    Object? type = null,
  }) {
    return _then(
      CallRecordingReadyEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        callRecording: null == callRecording
            ? _self.callRecording
            : callRecording // ignore: cast_nullable_to_non_nullable
                  as CallRecording,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        recordingType: null == recordingType
            ? _self.recordingType
            : recordingType // ignore: cast_nullable_to_non_nullable
                  as RecordingType,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallRecordingStartedEvent {
  /// Create a copy of CallRecordingStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallRecordingStartedEventCopyWith<CallRecordingStartedEvent> get copyWith =>
      _$CallRecordingStartedEventCopyWithImpl<CallRecordingStartedEvent>(
        this as CallRecordingStartedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallRecordingStartedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRecordingStartedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.recordingType, _this.recordingType) ||
                other.recordingType == _this.recordingType) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallRecordingStartedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.egressId,
      _this.recordingType,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallRecordingStartedEvent;
    return 'CallRecordingStartedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, recordingType: ${_this.recordingType}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallRecordingStartedEventCopyWith<$Res> {
  factory $CallRecordingStartedEventCopyWith(
    CallRecordingStartedEvent value,
    $Res Function(CallRecordingStartedEvent) _then,
  ) = _$CallRecordingStartedEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    String egressId,
    RecordingType recordingType,
    String type,
  });
}

/// @nodoc
class _$CallRecordingStartedEventCopyWithImpl<$Res>
    implements $CallRecordingStartedEventCopyWith<$Res> {
  _$CallRecordingStartedEventCopyWithImpl(this._self, this._then);

  final CallRecordingStartedEvent _self;
  final $Res Function(CallRecordingStartedEvent) _then;

  /// Create a copy of CallRecordingStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? recordingType = null,
    Object? type = null,
  }) {
    return _then(
      CallRecordingStartedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        recordingType: null == recordingType
            ? _self.recordingType
            : recordingType // ignore: cast_nullable_to_non_nullable
                  as RecordingType,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallRecordingStoppedEvent {
  /// Create a copy of CallRecordingStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallRecordingStoppedEventCopyWith<CallRecordingStoppedEvent> get copyWith =>
      _$CallRecordingStoppedEventCopyWithImpl<CallRecordingStoppedEvent>(
        this as CallRecordingStoppedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallRecordingStoppedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRecordingStoppedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.recordingType, _this.recordingType) ||
                other.recordingType == _this.recordingType) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallRecordingStoppedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.egressId,
      _this.recordingType,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallRecordingStoppedEvent;
    return 'CallRecordingStoppedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, recordingType: ${_this.recordingType}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallRecordingStoppedEventCopyWith<$Res> {
  factory $CallRecordingStoppedEventCopyWith(
    CallRecordingStoppedEvent value,
    $Res Function(CallRecordingStoppedEvent) _then,
  ) = _$CallRecordingStoppedEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    String egressId,
    RecordingType recordingType,
    String type,
  });
}

/// @nodoc
class _$CallRecordingStoppedEventCopyWithImpl<$Res>
    implements $CallRecordingStoppedEventCopyWith<$Res> {
  _$CallRecordingStoppedEventCopyWithImpl(this._self, this._then);

  final CallRecordingStoppedEvent _self;
  final $Res Function(CallRecordingStoppedEvent) _then;

  /// Create a copy of CallRecordingStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? recordingType = null,
    Object? type = null,
  }) {
    return _then(
      CallRecordingStoppedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        recordingType: null == recordingType
            ? _self.recordingType
            : recordingType // ignore: cast_nullable_to_non_nullable
                  as RecordingType,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallRejectedEvent {
  /// Create a copy of CallRejectedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallRejectedEventCopyWith<CallRejectedEvent> get copyWith =>
      _$CallRejectedEventCopyWithImpl<CallRejectedEvent>(
        this as CallRejectedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallRejectedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRejectedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CallRejectedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.reason,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CallRejectedEvent;
    return 'CallRejectedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, reason: ${_this.reason}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CallRejectedEventCopyWith<$Res> {
  factory $CallRejectedEventCopyWith(
    CallRejectedEvent value,
    $Res Function(CallRejectedEvent) _then,
  ) = _$CallRejectedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String? reason,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$CallRejectedEventCopyWithImpl<$Res>
    implements $CallRejectedEventCopyWith<$Res> {
  _$CallRejectedEventCopyWithImpl(this._self, this._then);

  final CallRejectedEvent _self;
  final $Res Function(CallRejectedEvent) _then;

  /// Create a copy of CallRejectedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? reason = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      CallRejectedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$CallRingEvent {
  /// Create a copy of CallRingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallRingEventCopyWith<CallRingEvent> get copyWith =>
      _$CallRingEventCopyWithImpl<CallRingEvent>(
        this as CallRingEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallRingEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRingEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.members,
              _this.members,
            ) &&
            (identical(other.ringId, _this.ringId) ||
                other.ringId == _this.ringId) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.video, _this.video) ||
                other.video == _this.video));
  }

  @override
  int get hashCode {
    final _this = this as CallRingEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.members),
      _this.ringId,
      _this.sessionId,
      _this.type,
      _this.user,
      _this.video,
    );
  }

  @override
  String toString() {
    final _this = this as CallRingEvent;
    return 'CallRingEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, members: ${_this.members}, ringId: ${_this.ringId}, sessionId: ${_this.sessionId}, type: ${_this.type}, user: ${_this.user}, video: ${_this.video})';
  }
}

/// @nodoc
abstract mixin class $CallRingEventCopyWith<$Res> {
  factory $CallRingEventCopyWith(
    CallRingEvent value,
    $Res Function(CallRingEvent) _then,
  ) = _$CallRingEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    List<MemberResponse> members,
    String? ringId,
    String sessionId,
    String type,
    UserResponse user,
    bool video,
  });
}

/// @nodoc
class _$CallRingEventCopyWithImpl<$Res>
    implements $CallRingEventCopyWith<$Res> {
  _$CallRingEventCopyWithImpl(this._self, this._then);

  final CallRingEvent _self;
  final $Res Function(CallRingEvent) _then;

  /// Create a copy of CallRingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? members = null,
    Object? ringId = freezed,
    Object? sessionId = null,
    Object? type = null,
    Object? user = null,
    Object? video = null,
  }) {
    return _then(
      CallRingEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        members: null == members
            ? _self.members
            : members // ignore: cast_nullable_to_non_nullable
                  as List<MemberResponse>,
        ringId: freezed == ringId
            ? _self.ringId
            : ringId // ignore: cast_nullable_to_non_nullable
                  as String?,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
        video: null == video
            ? _self.video
            : video // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
mixin _$CallRtmpBroadcastFailedEvent {
  /// Create a copy of CallRtmpBroadcastFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallRtmpBroadcastFailedEventCopyWith<CallRtmpBroadcastFailedEvent>
  get copyWith =>
      _$CallRtmpBroadcastFailedEventCopyWithImpl<CallRtmpBroadcastFailedEvent>(
        this as CallRtmpBroadcastFailedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallRtmpBroadcastFailedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRtmpBroadcastFailedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallRtmpBroadcastFailedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.name,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallRtmpBroadcastFailedEvent;
    return 'CallRtmpBroadcastFailedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, name: ${_this.name}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallRtmpBroadcastFailedEventCopyWith<$Res> {
  factory $CallRtmpBroadcastFailedEventCopyWith(
    CallRtmpBroadcastFailedEvent value,
    $Res Function(CallRtmpBroadcastFailedEvent) _then,
  ) = _$CallRtmpBroadcastFailedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String name, String type});
}

/// @nodoc
class _$CallRtmpBroadcastFailedEventCopyWithImpl<$Res>
    implements $CallRtmpBroadcastFailedEventCopyWith<$Res> {
  _$CallRtmpBroadcastFailedEventCopyWithImpl(this._self, this._then);

  final CallRtmpBroadcastFailedEvent _self;
  final $Res Function(CallRtmpBroadcastFailedEvent) _then;

  /// Create a copy of CallRtmpBroadcastFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? name = null,
    Object? type = null,
  }) {
    return _then(
      CallRtmpBroadcastFailedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallRtmpBroadcastStartedEvent {
  /// Create a copy of CallRtmpBroadcastStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallRtmpBroadcastStartedEventCopyWith<CallRtmpBroadcastStartedEvent>
  get copyWith =>
      _$CallRtmpBroadcastStartedEventCopyWithImpl<
        CallRtmpBroadcastStartedEvent
      >(this as CallRtmpBroadcastStartedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallRtmpBroadcastStartedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRtmpBroadcastStartedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallRtmpBroadcastStartedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.name,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallRtmpBroadcastStartedEvent;
    return 'CallRtmpBroadcastStartedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, name: ${_this.name}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallRtmpBroadcastStartedEventCopyWith<$Res> {
  factory $CallRtmpBroadcastStartedEventCopyWith(
    CallRtmpBroadcastStartedEvent value,
    $Res Function(CallRtmpBroadcastStartedEvent) _then,
  ) = _$CallRtmpBroadcastStartedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String name, String type});
}

/// @nodoc
class _$CallRtmpBroadcastStartedEventCopyWithImpl<$Res>
    implements $CallRtmpBroadcastStartedEventCopyWith<$Res> {
  _$CallRtmpBroadcastStartedEventCopyWithImpl(this._self, this._then);

  final CallRtmpBroadcastStartedEvent _self;
  final $Res Function(CallRtmpBroadcastStartedEvent) _then;

  /// Create a copy of CallRtmpBroadcastStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? name = null,
    Object? type = null,
  }) {
    return _then(
      CallRtmpBroadcastStartedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallRtmpBroadcastStoppedEvent {
  /// Create a copy of CallRtmpBroadcastStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallRtmpBroadcastStoppedEventCopyWith<CallRtmpBroadcastStoppedEvent>
  get copyWith =>
      _$CallRtmpBroadcastStoppedEventCopyWithImpl<
        CallRtmpBroadcastStoppedEvent
      >(this as CallRtmpBroadcastStoppedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallRtmpBroadcastStoppedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallRtmpBroadcastStoppedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallRtmpBroadcastStoppedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.name,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallRtmpBroadcastStoppedEvent;
    return 'CallRtmpBroadcastStoppedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, name: ${_this.name}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallRtmpBroadcastStoppedEventCopyWith<$Res> {
  factory $CallRtmpBroadcastStoppedEventCopyWith(
    CallRtmpBroadcastStoppedEvent value,
    $Res Function(CallRtmpBroadcastStoppedEvent) _then,
  ) = _$CallRtmpBroadcastStoppedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String name, String type});
}

/// @nodoc
class _$CallRtmpBroadcastStoppedEventCopyWithImpl<$Res>
    implements $CallRtmpBroadcastStoppedEventCopyWith<$Res> {
  _$CallRtmpBroadcastStoppedEventCopyWithImpl(this._self, this._then);

  final CallRtmpBroadcastStoppedEvent _self;
  final $Res Function(CallRtmpBroadcastStoppedEvent) _then;

  /// Create a copy of CallRtmpBroadcastStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? name = null,
    Object? type = null,
  }) {
    return _then(
      CallRtmpBroadcastStoppedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallSessionEndedEvent {
  /// Create a copy of CallSessionEndedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallSessionEndedEventCopyWith<CallSessionEndedEvent> get copyWith =>
      _$CallSessionEndedEventCopyWithImpl<CallSessionEndedEvent>(
        this as CallSessionEndedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallSessionEndedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallSessionEndedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallSessionEndedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.sessionId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallSessionEndedEvent;
    return 'CallSessionEndedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, sessionId: ${_this.sessionId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallSessionEndedEventCopyWith<$Res> {
  factory $CallSessionEndedEventCopyWith(
    CallSessionEndedEvent value,
    $Res Function(CallSessionEndedEvent) _then,
  ) = _$CallSessionEndedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String sessionId,
    String type,
  });
}

/// @nodoc
class _$CallSessionEndedEventCopyWithImpl<$Res>
    implements $CallSessionEndedEventCopyWith<$Res> {
  _$CallSessionEndedEventCopyWithImpl(this._self, this._then);

  final CallSessionEndedEvent _self;
  final $Res Function(CallSessionEndedEvent) _then;

  /// Create a copy of CallSessionEndedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? sessionId = null,
    Object? type = null,
  }) {
    return _then(
      CallSessionEndedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallSessionParticipantCountsUpdatedEvent {
  /// Create a copy of CallSessionParticipantCountsUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallSessionParticipantCountsUpdatedEventCopyWith<
    CallSessionParticipantCountsUpdatedEvent
  >
  get copyWith =>
      _$CallSessionParticipantCountsUpdatedEventCopyWithImpl<
        CallSessionParticipantCountsUpdatedEvent
      >(this as CallSessionParticipantCountsUpdatedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallSessionParticipantCountsUpdatedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallSessionParticipantCountsUpdatedEvent &&
            (identical(
                  other.anonymousParticipantCount,
                  _this.anonymousParticipantCount,
                ) ||
                other.anonymousParticipantCount ==
                    _this.anonymousParticipantCount) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.participantsCountByRole,
              _this.participantsCountByRole,
            ) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallSessionParticipantCountsUpdatedEvent;
    return Object.hash(
      runtimeType,
      _this.anonymousParticipantCount,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.participantsCountByRole),
      _this.sessionId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallSessionParticipantCountsUpdatedEvent;
    return 'CallSessionParticipantCountsUpdatedEvent(anonymousParticipantCount: ${_this.anonymousParticipantCount}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, participantsCountByRole: ${_this.participantsCountByRole}, sessionId: ${_this.sessionId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallSessionParticipantCountsUpdatedEventCopyWith<$Res> {
  factory $CallSessionParticipantCountsUpdatedEventCopyWith(
    CallSessionParticipantCountsUpdatedEvent value,
    $Res Function(CallSessionParticipantCountsUpdatedEvent) _then,
  ) = _$CallSessionParticipantCountsUpdatedEventCopyWithImpl;
  @useResult
  $Res call({
    int anonymousParticipantCount,
    String callCid,
    DateTime createdAt,
    Map<String, int> participantsCountByRole,
    String sessionId,
    String type,
  });
}

/// @nodoc
class _$CallSessionParticipantCountsUpdatedEventCopyWithImpl<$Res>
    implements $CallSessionParticipantCountsUpdatedEventCopyWith<$Res> {
  _$CallSessionParticipantCountsUpdatedEventCopyWithImpl(
    this._self,
    this._then,
  );

  final CallSessionParticipantCountsUpdatedEvent _self;
  final $Res Function(CallSessionParticipantCountsUpdatedEvent) _then;

  /// Create a copy of CallSessionParticipantCountsUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? anonymousParticipantCount = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? participantsCountByRole = null,
    Object? sessionId = null,
    Object? type = null,
  }) {
    return _then(
      CallSessionParticipantCountsUpdatedEvent(
        anonymousParticipantCount: null == anonymousParticipantCount
            ? _self.anonymousParticipantCount
            : anonymousParticipantCount // ignore: cast_nullable_to_non_nullable
                  as int,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        participantsCountByRole: null == participantsCountByRole
            ? _self.participantsCountByRole
            : participantsCountByRole // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallSessionParticipantJoinedEvent {
  /// Create a copy of CallSessionParticipantJoinedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallSessionParticipantJoinedEventCopyWith<CallSessionParticipantJoinedEvent>
  get copyWith =>
      _$CallSessionParticipantJoinedEventCopyWithImpl<
        CallSessionParticipantJoinedEvent
      >(this as CallSessionParticipantJoinedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallSessionParticipantJoinedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallSessionParticipantJoinedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.participant, _this.participant) ||
                other.participant == _this.participant) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallSessionParticipantJoinedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.participant,
      _this.sessionId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallSessionParticipantJoinedEvent;
    return 'CallSessionParticipantJoinedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, participant: ${_this.participant}, sessionId: ${_this.sessionId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallSessionParticipantJoinedEventCopyWith<$Res> {
  factory $CallSessionParticipantJoinedEventCopyWith(
    CallSessionParticipantJoinedEvent value,
    $Res Function(CallSessionParticipantJoinedEvent) _then,
  ) = _$CallSessionParticipantJoinedEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    CallParticipantResponse participant,
    String sessionId,
    String type,
  });
}

/// @nodoc
class _$CallSessionParticipantJoinedEventCopyWithImpl<$Res>
    implements $CallSessionParticipantJoinedEventCopyWith<$Res> {
  _$CallSessionParticipantJoinedEventCopyWithImpl(this._self, this._then);

  final CallSessionParticipantJoinedEvent _self;
  final $Res Function(CallSessionParticipantJoinedEvent) _then;

  /// Create a copy of CallSessionParticipantJoinedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? participant = null,
    Object? sessionId = null,
    Object? type = null,
  }) {
    return _then(
      CallSessionParticipantJoinedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        participant: null == participant
            ? _self.participant
            : participant // ignore: cast_nullable_to_non_nullable
                  as CallParticipantResponse,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallSessionParticipantLeftEvent {
  /// Create a copy of CallSessionParticipantLeftEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallSessionParticipantLeftEventCopyWith<CallSessionParticipantLeftEvent>
  get copyWith =>
      _$CallSessionParticipantLeftEventCopyWithImpl<
        CallSessionParticipantLeftEvent
      >(this as CallSessionParticipantLeftEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallSessionParticipantLeftEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallSessionParticipantLeftEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.durationSeconds, _this.durationSeconds) ||
                other.durationSeconds == _this.durationSeconds) &&
            (identical(other.participant, _this.participant) ||
                other.participant == _this.participant) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallSessionParticipantLeftEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.durationSeconds,
      _this.participant,
      _this.reason,
      _this.sessionId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallSessionParticipantLeftEvent;
    return 'CallSessionParticipantLeftEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, durationSeconds: ${_this.durationSeconds}, participant: ${_this.participant}, reason: ${_this.reason}, sessionId: ${_this.sessionId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallSessionParticipantLeftEventCopyWith<$Res> {
  factory $CallSessionParticipantLeftEventCopyWith(
    CallSessionParticipantLeftEvent value,
    $Res Function(CallSessionParticipantLeftEvent) _then,
  ) = _$CallSessionParticipantLeftEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    int durationSeconds,
    CallParticipantResponse participant,
    String? reason,
    String sessionId,
    String type,
  });
}

/// @nodoc
class _$CallSessionParticipantLeftEventCopyWithImpl<$Res>
    implements $CallSessionParticipantLeftEventCopyWith<$Res> {
  _$CallSessionParticipantLeftEventCopyWithImpl(this._self, this._then);

  final CallSessionParticipantLeftEvent _self;
  final $Res Function(CallSessionParticipantLeftEvent) _then;

  /// Create a copy of CallSessionParticipantLeftEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? durationSeconds = null,
    Object? participant = null,
    Object? reason = freezed,
    Object? sessionId = null,
    Object? type = null,
  }) {
    return _then(
      CallSessionParticipantLeftEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        durationSeconds: null == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        participant: null == participant
            ? _self.participant
            : participant // ignore: cast_nullable_to_non_nullable
                  as CallParticipantResponse,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallSessionStartedEvent {
  /// Create a copy of CallSessionStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallSessionStartedEventCopyWith<CallSessionStartedEvent> get copyWith =>
      _$CallSessionStartedEventCopyWithImpl<CallSessionStartedEvent>(
        this as CallSessionStartedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallSessionStartedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallSessionStartedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallSessionStartedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      _this.createdAt,
      _this.sessionId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallSessionStartedEvent;
    return 'CallSessionStartedEvent(call: ${_this.call}, callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, sessionId: ${_this.sessionId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallSessionStartedEventCopyWith<$Res> {
  factory $CallSessionStartedEventCopyWith(
    CallSessionStartedEvent value,
    $Res Function(CallSessionStartedEvent) _then,
  ) = _$CallSessionStartedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    DateTime createdAt,
    String sessionId,
    String type,
  });
}

/// @nodoc
class _$CallSessionStartedEventCopyWithImpl<$Res>
    implements $CallSessionStartedEventCopyWith<$Res> {
  _$CallSessionStartedEventCopyWithImpl(this._self, this._then);

  final CallSessionStartedEvent _self;
  final $Res Function(CallSessionStartedEvent) _then;

  /// Create a copy of CallSessionStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? createdAt = null,
    Object? sessionId = null,
    Object? type = null,
  }) {
    return _then(
      CallSessionStartedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallStatsReportReadyEvent {
  /// Create a copy of CallStatsReportReadyEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallStatsReportReadyEventCopyWith<CallStatsReportReadyEvent> get copyWith =>
      _$CallStatsReportReadyEventCopyWithImpl<CallStatsReportReadyEvent>(
        this as CallStatsReportReadyEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallStatsReportReadyEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStatsReportReadyEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.counts, _this.counts) ||
                other.counts == _this.counts) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallStatsReportReadyEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.counts,
      _this.createdAt,
      _this.sessionId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallStatsReportReadyEvent;
    return 'CallStatsReportReadyEvent(callCid: ${_this.callCid}, counts: ${_this.counts}, createdAt: ${_this.createdAt}, sessionId: ${_this.sessionId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallStatsReportReadyEventCopyWith<$Res> {
  factory $CallStatsReportReadyEventCopyWith(
    CallStatsReportReadyEvent value,
    $Res Function(CallStatsReportReadyEvent) _then,
  ) = _$CallStatsReportReadyEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    CallStatsParticipantCounts counts,
    DateTime createdAt,
    String sessionId,
    String type,
  });
}

/// @nodoc
class _$CallStatsReportReadyEventCopyWithImpl<$Res>
    implements $CallStatsReportReadyEventCopyWith<$Res> {
  _$CallStatsReportReadyEventCopyWithImpl(this._self, this._then);

  final CallStatsReportReadyEvent _self;
  final $Res Function(CallStatsReportReadyEvent) _then;

  /// Create a copy of CallStatsReportReadyEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? counts = null,
    Object? createdAt = null,
    Object? sessionId = null,
    Object? type = null,
  }) {
    return _then(
      CallStatsReportReadyEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        counts: null == counts
            ? _self.counts
            : counts // ignore: cast_nullable_to_non_nullable
                  as CallStatsParticipantCounts,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallTranscriptionFailedEvent {
  /// Create a copy of CallTranscriptionFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallTranscriptionFailedEventCopyWith<CallTranscriptionFailedEvent>
  get copyWith =>
      _$CallTranscriptionFailedEventCopyWithImpl<CallTranscriptionFailedEvent>(
        this as CallTranscriptionFailedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallTranscriptionFailedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallTranscriptionFailedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.error, _this.error) ||
                other.error == _this.error) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallTranscriptionFailedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.egressId,
      _this.error,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallTranscriptionFailedEvent;
    return 'CallTranscriptionFailedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, error: ${_this.error}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallTranscriptionFailedEventCopyWith<$Res> {
  factory $CallTranscriptionFailedEventCopyWith(
    CallTranscriptionFailedEvent value,
    $Res Function(CallTranscriptionFailedEvent) _then,
  ) = _$CallTranscriptionFailedEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    String egressId,
    String? error,
    String type,
  });
}

/// @nodoc
class _$CallTranscriptionFailedEventCopyWithImpl<$Res>
    implements $CallTranscriptionFailedEventCopyWith<$Res> {
  _$CallTranscriptionFailedEventCopyWithImpl(this._self, this._then);

  final CallTranscriptionFailedEvent _self;
  final $Res Function(CallTranscriptionFailedEvent) _then;

  /// Create a copy of CallTranscriptionFailedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? error = freezed,
    Object? type = null,
  }) {
    return _then(
      CallTranscriptionFailedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        error: freezed == error
            ? _self.error
            : error // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallTranscriptionReadyEvent {
  /// Create a copy of CallTranscriptionReadyEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallTranscriptionReadyEventCopyWith<CallTranscriptionReadyEvent>
  get copyWith =>
      _$CallTranscriptionReadyEventCopyWithImpl<CallTranscriptionReadyEvent>(
        this as CallTranscriptionReadyEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallTranscriptionReadyEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallTranscriptionReadyEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.callTranscription, _this.callTranscription) ||
                other.callTranscription == _this.callTranscription) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallTranscriptionReadyEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.callTranscription,
      _this.createdAt,
      _this.egressId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallTranscriptionReadyEvent;
    return 'CallTranscriptionReadyEvent(callCid: ${_this.callCid}, callTranscription: ${_this.callTranscription}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallTranscriptionReadyEventCopyWith<$Res> {
  factory $CallTranscriptionReadyEventCopyWith(
    CallTranscriptionReadyEvent value,
    $Res Function(CallTranscriptionReadyEvent) _then,
  ) = _$CallTranscriptionReadyEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    CallTranscription callTranscription,
    DateTime createdAt,
    String egressId,
    String type,
  });
}

/// @nodoc
class _$CallTranscriptionReadyEventCopyWithImpl<$Res>
    implements $CallTranscriptionReadyEventCopyWith<$Res> {
  _$CallTranscriptionReadyEventCopyWithImpl(this._self, this._then);

  final CallTranscriptionReadyEvent _self;
  final $Res Function(CallTranscriptionReadyEvent) _then;

  /// Create a copy of CallTranscriptionReadyEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? callTranscription = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? type = null,
  }) {
    return _then(
      CallTranscriptionReadyEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        callTranscription: null == callTranscription
            ? _self.callTranscription
            : callTranscription // ignore: cast_nullable_to_non_nullable
                  as CallTranscription,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallTranscriptionStartedEvent {
  /// Create a copy of CallTranscriptionStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallTranscriptionStartedEventCopyWith<CallTranscriptionStartedEvent>
  get copyWith =>
      _$CallTranscriptionStartedEventCopyWithImpl<
        CallTranscriptionStartedEvent
      >(this as CallTranscriptionStartedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallTranscriptionStartedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallTranscriptionStartedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallTranscriptionStartedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.egressId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallTranscriptionStartedEvent;
    return 'CallTranscriptionStartedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallTranscriptionStartedEventCopyWith<$Res> {
  factory $CallTranscriptionStartedEventCopyWith(
    CallTranscriptionStartedEvent value,
    $Res Function(CallTranscriptionStartedEvent) _then,
  ) = _$CallTranscriptionStartedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String egressId, String type});
}

/// @nodoc
class _$CallTranscriptionStartedEventCopyWithImpl<$Res>
    implements $CallTranscriptionStartedEventCopyWith<$Res> {
  _$CallTranscriptionStartedEventCopyWithImpl(this._self, this._then);

  final CallTranscriptionStartedEvent _self;
  final $Res Function(CallTranscriptionStartedEvent) _then;

  /// Create a copy of CallTranscriptionStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? type = null,
  }) {
    return _then(
      CallTranscriptionStartedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallTranscriptionStoppedEvent {
  /// Create a copy of CallTranscriptionStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallTranscriptionStoppedEventCopyWith<CallTranscriptionStoppedEvent>
  get copyWith =>
      _$CallTranscriptionStoppedEventCopyWithImpl<
        CallTranscriptionStoppedEvent
      >(this as CallTranscriptionStoppedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallTranscriptionStoppedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallTranscriptionStoppedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.egressId, _this.egressId) ||
                other.egressId == _this.egressId) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallTranscriptionStoppedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.egressId,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallTranscriptionStoppedEvent;
    return 'CallTranscriptionStoppedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, egressId: ${_this.egressId}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallTranscriptionStoppedEventCopyWith<$Res> {
  factory $CallTranscriptionStoppedEventCopyWith(
    CallTranscriptionStoppedEvent value,
    $Res Function(CallTranscriptionStoppedEvent) _then,
  ) = _$CallTranscriptionStoppedEventCopyWithImpl;
  @useResult
  $Res call({String callCid, DateTime createdAt, String egressId, String type});
}

/// @nodoc
class _$CallTranscriptionStoppedEventCopyWithImpl<$Res>
    implements $CallTranscriptionStoppedEventCopyWith<$Res> {
  _$CallTranscriptionStoppedEventCopyWithImpl(this._self, this._then);

  final CallTranscriptionStoppedEvent _self;
  final $Res Function(CallTranscriptionStoppedEvent) _then;

  /// Create a copy of CallTranscriptionStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? egressId = null,
    Object? type = null,
  }) {
    return _then(
      CallTranscriptionStoppedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        egressId: null == egressId
            ? _self.egressId
            : egressId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallUpdatedEvent {
  /// Create a copy of CallUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallUpdatedEventCopyWith<CallUpdatedEvent> get copyWith =>
      _$CallUpdatedEventCopyWithImpl<CallUpdatedEvent>(
        this as CallUpdatedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallUpdatedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallUpdatedEvent &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            const DeepCollectionEquality().equals(
              other.capabilitiesByRole,
              _this.capabilitiesByRole,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallUpdatedEvent;
    return Object.hash(
      runtimeType,
      _this.call,
      _this.callCid,
      const DeepCollectionEquality().hash(_this.capabilitiesByRole),
      _this.createdAt,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallUpdatedEvent;
    return 'CallUpdatedEvent(call: ${_this.call}, callCid: ${_this.callCid}, capabilitiesByRole: ${_this.capabilitiesByRole}, createdAt: ${_this.createdAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallUpdatedEventCopyWith<$Res> {
  factory $CallUpdatedEventCopyWith(
    CallUpdatedEvent value,
    $Res Function(CallUpdatedEvent) _then,
  ) = _$CallUpdatedEventCopyWithImpl;
  @useResult
  $Res call({
    CallResponse call,
    String callCid,
    Map<String, List<String>> capabilitiesByRole,
    DateTime createdAt,
    String type,
  });
}

/// @nodoc
class _$CallUpdatedEventCopyWithImpl<$Res>
    implements $CallUpdatedEventCopyWith<$Res> {
  _$CallUpdatedEventCopyWithImpl(this._self, this._then);

  final CallUpdatedEvent _self;
  final $Res Function(CallUpdatedEvent) _then;

  /// Create a copy of CallUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? call = null,
    Object? callCid = null,
    Object? capabilitiesByRole = null,
    Object? createdAt = null,
    Object? type = null,
  }) {
    return _then(
      CallUpdatedEvent(
        call: null == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as CallResponse,
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        capabilitiesByRole: null == capabilitiesByRole
            ? _self.capabilitiesByRole
            : capabilitiesByRole // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<String>>,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CallUserFeedbackSubmittedEvent {
  /// Create a copy of CallUserFeedbackSubmittedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallUserFeedbackSubmittedEventCopyWith<CallUserFeedbackSubmittedEvent>
  get copyWith =>
      _$CallUserFeedbackSubmittedEventCopyWithImpl<
        CallUserFeedbackSubmittedEvent
      >(this as CallUserFeedbackSubmittedEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallUserFeedbackSubmittedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallUserFeedbackSubmittedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.rating, _this.rating) ||
                other.rating == _this.rating) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.sdk, _this.sdk) || other.sdk == _this.sdk) &&
            (identical(other.sdkVersion, _this.sdkVersion) ||
                other.sdkVersion == _this.sdkVersion) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CallUserFeedbackSubmittedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.rating,
      _this.reason,
      _this.sdk,
      _this.sdkVersion,
      _this.sessionId,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CallUserFeedbackSubmittedEvent;
    return 'CallUserFeedbackSubmittedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, rating: ${_this.rating}, reason: ${_this.reason}, sdk: ${_this.sdk}, sdkVersion: ${_this.sdkVersion}, sessionId: ${_this.sessionId}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CallUserFeedbackSubmittedEventCopyWith<$Res> {
  factory $CallUserFeedbackSubmittedEventCopyWith(
    CallUserFeedbackSubmittedEvent value,
    $Res Function(CallUserFeedbackSubmittedEvent) _then,
  ) = _$CallUserFeedbackSubmittedEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    Map<String, Object?>? custom,
    int rating,
    String? reason,
    String? sdk,
    String? sdkVersion,
    String sessionId,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$CallUserFeedbackSubmittedEventCopyWithImpl<$Res>
    implements $CallUserFeedbackSubmittedEventCopyWith<$Res> {
  _$CallUserFeedbackSubmittedEventCopyWithImpl(this._self, this._then);

  final CallUserFeedbackSubmittedEvent _self;
  final $Res Function(CallUserFeedbackSubmittedEvent) _then;

  /// Create a copy of CallUserFeedbackSubmittedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? custom = freezed,
    Object? rating = null,
    Object? reason = freezed,
    Object? sdk = freezed,
    Object? sdkVersion = freezed,
    Object? sessionId = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      CallUserFeedbackSubmittedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        rating: null == rating
            ? _self.rating
            : rating // ignore: cast_nullable_to_non_nullable
                  as int,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        sdk: freezed == sdk
            ? _self.sdk
            : sdk // ignore: cast_nullable_to_non_nullable
                  as String?,
        sdkVersion: freezed == sdkVersion
            ? _self.sdkVersion
            : sdkVersion // ignore: cast_nullable_to_non_nullable
                  as String?,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$CallUserMutedEvent {
  /// Create a copy of CallUserMutedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallUserMutedEventCopyWith<CallUserMutedEvent> get copyWith =>
      _$CallUserMutedEventCopyWithImpl<CallUserMutedEvent>(
        this as CallUserMutedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallUserMutedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallUserMutedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.fromUserId, _this.fromUserId) ||
                other.fromUserId == _this.fromUserId) &&
            const DeepCollectionEquality().equals(
              other.mutedUserIds,
              _this.mutedUserIds,
            ) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as CallUserMutedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.fromUserId,
      const DeepCollectionEquality().hash(_this.mutedUserIds),
      _this.reason,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as CallUserMutedEvent;
    return 'CallUserMutedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, fromUserId: ${_this.fromUserId}, mutedUserIds: ${_this.mutedUserIds}, reason: ${_this.reason}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $CallUserMutedEventCopyWith<$Res> {
  factory $CallUserMutedEventCopyWith(
    CallUserMutedEvent value,
    $Res Function(CallUserMutedEvent) _then,
  ) = _$CallUserMutedEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    String fromUserId,
    List<String> mutedUserIds,
    String reason,
    String type,
  });
}

/// @nodoc
class _$CallUserMutedEventCopyWithImpl<$Res>
    implements $CallUserMutedEventCopyWith<$Res> {
  _$CallUserMutedEventCopyWithImpl(this._self, this._then);

  final CallUserMutedEvent _self;
  final $Res Function(CallUserMutedEvent) _then;

  /// Create a copy of CallUserMutedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? fromUserId = null,
    Object? mutedUserIds = null,
    Object? reason = null,
    Object? type = null,
  }) {
    return _then(
      CallUserMutedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        fromUserId: null == fromUserId
            ? _self.fromUserId
            : fromUserId // ignore: cast_nullable_to_non_nullable
                  as String,
        mutedUserIds: null == mutedUserIds
            ? _self.mutedUserIds
            : mutedUserIds // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        reason: null == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$ClosedCaptionEvent {
  /// Create a copy of ClosedCaptionEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ClosedCaptionEventCopyWith<ClosedCaptionEvent> get copyWith =>
      _$ClosedCaptionEventCopyWithImpl<ClosedCaptionEvent>(
        this as ClosedCaptionEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ClosedCaptionEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ClosedCaptionEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.closedCaption, _this.closedCaption) ||
                other.closedCaption == _this.closedCaption) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as ClosedCaptionEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.closedCaption,
      _this.createdAt,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as ClosedCaptionEvent;
    return 'ClosedCaptionEvent(callCid: ${_this.callCid}, closedCaption: ${_this.closedCaption}, createdAt: ${_this.createdAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $ClosedCaptionEventCopyWith<$Res> {
  factory $ClosedCaptionEventCopyWith(
    ClosedCaptionEvent value,
    $Res Function(ClosedCaptionEvent) _then,
  ) = _$ClosedCaptionEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    CallClosedCaption closedCaption,
    DateTime createdAt,
    String type,
  });
}

/// @nodoc
class _$ClosedCaptionEventCopyWithImpl<$Res>
    implements $ClosedCaptionEventCopyWith<$Res> {
  _$ClosedCaptionEventCopyWithImpl(this._self, this._then);

  final ClosedCaptionEvent _self;
  final $Res Function(ClosedCaptionEvent) _then;

  /// Create a copy of ClosedCaptionEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? closedCaption = null,
    Object? createdAt = null,
    Object? type = null,
  }) {
    return _then(
      ClosedCaptionEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        closedCaption: null == closedCaption
            ? _self.closedCaption
            : closedCaption // ignore: cast_nullable_to_non_nullable
                  as CallClosedCaption,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$CustomVideoEvent {
  /// Create a copy of CustomVideoEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CustomVideoEventCopyWith<CustomVideoEvent> get copyWith =>
      _$CustomVideoEventCopyWithImpl<CustomVideoEvent>(
        this as CustomVideoEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CustomVideoEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CustomVideoEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CustomVideoEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CustomVideoEvent;
    return 'CustomVideoEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CustomVideoEventCopyWith<$Res> {
  factory $CustomVideoEventCopyWith(
    CustomVideoEvent value,
    $Res Function(CustomVideoEvent) _then,
  ) = _$CustomVideoEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    Map<String, Object?> custom,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$CustomVideoEventCopyWithImpl<$Res>
    implements $CustomVideoEventCopyWith<$Res> {
  _$CustomVideoEventCopyWithImpl(this._self, this._then);

  final CustomVideoEvent _self;
  final $Res Function(CustomVideoEvent) _then;

  /// Create a copy of CustomVideoEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? custom = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      CustomVideoEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$IngressErrorEvent {
  /// Create a copy of IngressErrorEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IngressErrorEventCopyWith<IngressErrorEvent> get copyWith =>
      _$IngressErrorEventCopyWithImpl<IngressErrorEvent>(
        this as IngressErrorEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as IngressErrorEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IngressErrorEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.code, _this.code) || other.code == _this.code) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.error, _this.error) ||
                other.error == _this.error) &&
            (identical(other.ingressStreamId, _this.ingressStreamId) ||
                other.ingressStreamId == _this.ingressStreamId) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as IngressErrorEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.code,
      _this.createdAt,
      _this.error,
      _this.ingressStreamId,
      _this.type,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as IngressErrorEvent;
    return 'IngressErrorEvent(callCid: ${_this.callCid}, code: ${_this.code}, createdAt: ${_this.createdAt}, error: ${_this.error}, ingressStreamId: ${_this.ingressStreamId}, type: ${_this.type}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $IngressErrorEventCopyWith<$Res> {
  factory $IngressErrorEventCopyWith(
    IngressErrorEvent value,
    $Res Function(IngressErrorEvent) _then,
  ) = _$IngressErrorEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    String? code,
    DateTime createdAt,
    String error,
    String ingressStreamId,
    String type,
    String userId,
  });
}

/// @nodoc
class _$IngressErrorEventCopyWithImpl<$Res>
    implements $IngressErrorEventCopyWith<$Res> {
  _$IngressErrorEventCopyWithImpl(this._self, this._then);

  final IngressErrorEvent _self;
  final $Res Function(IngressErrorEvent) _then;

  /// Create a copy of IngressErrorEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? code = freezed,
    Object? createdAt = null,
    Object? error = null,
    Object? ingressStreamId = null,
    Object? type = null,
    Object? userId = null,
  }) {
    return _then(
      IngressErrorEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        code: freezed == code
            ? _self.code
            : code // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        error: null == error
            ? _self.error
            : error // ignore: cast_nullable_to_non_nullable
                  as String,
        ingressStreamId: null == ingressStreamId
            ? _self.ingressStreamId
            : ingressStreamId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$IngressStartedEvent {
  /// Create a copy of IngressStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IngressStartedEventCopyWith<IngressStartedEvent> get copyWith =>
      _$IngressStartedEventCopyWithImpl<IngressStartedEvent>(
        this as IngressStartedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as IngressStartedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IngressStartedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.clientIp, _this.clientIp) ||
                other.clientIp == _this.clientIp) &&
            (identical(other.clientName, _this.clientName) ||
                other.clientName == _this.clientName) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.ingressStreamId, _this.ingressStreamId) ||
                other.ingressStreamId == _this.ingressStreamId) &&
            (identical(other.publisherType, _this.publisherType) ||
                other.publisherType == _this.publisherType) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(other.version, _this.version) ||
                other.version == _this.version));
  }

  @override
  int get hashCode {
    final _this = this as IngressStartedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.clientIp,
      _this.clientName,
      _this.createdAt,
      _this.ingressStreamId,
      _this.publisherType,
      _this.type,
      _this.userId,
      _this.version,
    );
  }

  @override
  String toString() {
    final _this = this as IngressStartedEvent;
    return 'IngressStartedEvent(callCid: ${_this.callCid}, clientIp: ${_this.clientIp}, clientName: ${_this.clientName}, createdAt: ${_this.createdAt}, ingressStreamId: ${_this.ingressStreamId}, publisherType: ${_this.publisherType}, type: ${_this.type}, userId: ${_this.userId}, version: ${_this.version})';
  }
}

/// @nodoc
abstract mixin class $IngressStartedEventCopyWith<$Res> {
  factory $IngressStartedEventCopyWith(
    IngressStartedEvent value,
    $Res Function(IngressStartedEvent) _then,
  ) = _$IngressStartedEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    String? clientIp,
    String? clientName,
    DateTime createdAt,
    String ingressStreamId,
    String publisherType,
    String type,
    String userId,
    String? version,
  });
}

/// @nodoc
class _$IngressStartedEventCopyWithImpl<$Res>
    implements $IngressStartedEventCopyWith<$Res> {
  _$IngressStartedEventCopyWithImpl(this._self, this._then);

  final IngressStartedEvent _self;
  final $Res Function(IngressStartedEvent) _then;

  /// Create a copy of IngressStartedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? clientIp = freezed,
    Object? clientName = freezed,
    Object? createdAt = null,
    Object? ingressStreamId = null,
    Object? publisherType = null,
    Object? type = null,
    Object? userId = null,
    Object? version = freezed,
  }) {
    return _then(
      IngressStartedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        clientIp: freezed == clientIp
            ? _self.clientIp
            : clientIp // ignore: cast_nullable_to_non_nullable
                  as String?,
        clientName: freezed == clientName
            ? _self.clientName
            : clientName // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        ingressStreamId: null == ingressStreamId
            ? _self.ingressStreamId
            : ingressStreamId // ignore: cast_nullable_to_non_nullable
                  as String,
        publisherType: null == publisherType
            ? _self.publisherType
            : publisherType // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
        version: freezed == version
            ? _self.version
            : version // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
mixin _$IngressStoppedEvent {
  /// Create a copy of IngressStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IngressStoppedEventCopyWith<IngressStoppedEvent> get copyWith =>
      _$IngressStoppedEventCopyWithImpl<IngressStoppedEvent>(
        this as IngressStoppedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as IngressStoppedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IngressStoppedEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.ingressStreamId, _this.ingressStreamId) ||
                other.ingressStreamId == _this.ingressStreamId) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as IngressStoppedEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.ingressStreamId,
      _this.type,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as IngressStoppedEvent;
    return 'IngressStoppedEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, ingressStreamId: ${_this.ingressStreamId}, type: ${_this.type}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $IngressStoppedEventCopyWith<$Res> {
  factory $IngressStoppedEventCopyWith(
    IngressStoppedEvent value,
    $Res Function(IngressStoppedEvent) _then,
  ) = _$IngressStoppedEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    String ingressStreamId,
    String type,
    String userId,
  });
}

/// @nodoc
class _$IngressStoppedEventCopyWithImpl<$Res>
    implements $IngressStoppedEventCopyWith<$Res> {
  _$IngressStoppedEventCopyWithImpl(this._self, this._then);

  final IngressStoppedEvent _self;
  final $Res Function(IngressStoppedEvent) _then;

  /// Create a copy of IngressStoppedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? ingressStreamId = null,
    Object? type = null,
    Object? userId = null,
  }) {
    return _then(
      IngressStoppedEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        ingressStreamId: null == ingressStreamId
            ? _self.ingressStreamId
            : ingressStreamId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$KickedUserEvent {
  /// Create a copy of KickedUserEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $KickedUserEventCopyWith<KickedUserEvent> get copyWith =>
      _$KickedUserEventCopyWithImpl<KickedUserEvent>(
        this as KickedUserEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as KickedUserEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is KickedUserEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.kickedByUser, _this.kickedByUser) ||
                other.kickedByUser == _this.kickedByUser) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as KickedUserEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.kickedByUser,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as KickedUserEvent;
    return 'KickedUserEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, kickedByUser: ${_this.kickedByUser}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $KickedUserEventCopyWith<$Res> {
  factory $KickedUserEventCopyWith(
    KickedUserEvent value,
    $Res Function(KickedUserEvent) _then,
  ) = _$KickedUserEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    UserResponse? kickedByUser,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$KickedUserEventCopyWithImpl<$Res>
    implements $KickedUserEventCopyWith<$Res> {
  _$KickedUserEventCopyWithImpl(this._self, this._then);

  final KickedUserEvent _self;
  final $Res Function(KickedUserEvent) _then;

  /// Create a copy of KickedUserEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? kickedByUser = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      KickedUserEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        kickedByUser: freezed == kickedByUser
            ? _self.kickedByUser
            : kickedByUser // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$ModerationCustomActionEvent {
  /// Create a copy of ModerationCustomActionEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ModerationCustomActionEventCopyWith<ModerationCustomActionEvent>
  get copyWith =>
      _$ModerationCustomActionEventCopyWithImpl<ModerationCustomActionEvent>(
        this as ModerationCustomActionEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ModerationCustomActionEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ModerationCustomActionEvent &&
            (identical(other.actionId, _this.actionId) ||
                other.actionId == _this.actionId) &&
            const DeepCollectionEquality().equals(
              other.actionOptions,
              _this.actionOptions,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.reviewQueueItem, _this.reviewQueueItem) ||
                other.reviewQueueItem == _this.reviewQueueItem) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as ModerationCustomActionEvent;
    return Object.hash(
      runtimeType,
      _this.actionId,
      const DeepCollectionEquality().hash(_this.actionOptions),
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.message,
      _this.receivedAt,
      _this.reviewQueueItem,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as ModerationCustomActionEvent;
    return 'ModerationCustomActionEvent(actionId: ${_this.actionId}, actionOptions: ${_this.actionOptions}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, message: ${_this.message}, receivedAt: ${_this.receivedAt}, reviewQueueItem: ${_this.reviewQueueItem}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $ModerationCustomActionEventCopyWith<$Res> {
  factory $ModerationCustomActionEventCopyWith(
    ModerationCustomActionEvent value,
    $Res Function(ModerationCustomActionEvent) _then,
  ) = _$ModerationCustomActionEventCopyWithImpl;
  @useResult
  $Res call({
    String actionId,
    Map<String, Object?>? actionOptions,
    DateTime createdAt,
    Map<String, Object?> custom,
    MessageResponse? message,
    DateTime? receivedAt,
    ReviewQueueItemResponse reviewQueueItem,
    String type,
  });
}

/// @nodoc
class _$ModerationCustomActionEventCopyWithImpl<$Res>
    implements $ModerationCustomActionEventCopyWith<$Res> {
  _$ModerationCustomActionEventCopyWithImpl(this._self, this._then);

  final ModerationCustomActionEvent _self;
  final $Res Function(ModerationCustomActionEvent) _then;

  /// Create a copy of ModerationCustomActionEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? actionId = null,
    Object? actionOptions = freezed,
    Object? createdAt = null,
    Object? custom = null,
    Object? message = freezed,
    Object? receivedAt = freezed,
    Object? reviewQueueItem = null,
    Object? type = null,
  }) {
    return _then(
      ModerationCustomActionEvent(
        actionId: null == actionId
            ? _self.actionId
            : actionId // ignore: cast_nullable_to_non_nullable
                  as String,
        actionOptions: freezed == actionOptions
            ? _self.actionOptions
            : actionOptions // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        message: freezed == message
            ? _self.message
            : message // ignore: cast_nullable_to_non_nullable
                  as MessageResponse?,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        reviewQueueItem: null == reviewQueueItem
            ? _self.reviewQueueItem
            : reviewQueueItem // ignore: cast_nullable_to_non_nullable
                  as ReviewQueueItemResponse,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$ModerationFlaggedEvent {
  /// Create a copy of ModerationFlaggedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ModerationFlaggedEventCopyWith<ModerationFlaggedEvent> get copyWith =>
      _$ModerationFlaggedEventCopyWithImpl<ModerationFlaggedEvent>(
        this as ModerationFlaggedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ModerationFlaggedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ModerationFlaggedEvent &&
            (identical(other.contentType, _this.contentType) ||
                other.contentType == _this.contentType) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.objectId, _this.objectId) ||
                other.objectId == _this.objectId) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as ModerationFlaggedEvent;
    return Object.hash(
      runtimeType,
      _this.contentType,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.objectId,
      _this.receivedAt,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as ModerationFlaggedEvent;
    return 'ModerationFlaggedEvent(contentType: ${_this.contentType}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, objectId: ${_this.objectId}, receivedAt: ${_this.receivedAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $ModerationFlaggedEventCopyWith<$Res> {
  factory $ModerationFlaggedEventCopyWith(
    ModerationFlaggedEvent value,
    $Res Function(ModerationFlaggedEvent) _then,
  ) = _$ModerationFlaggedEventCopyWithImpl;
  @useResult
  $Res call({
    String contentType,
    DateTime createdAt,
    Map<String, Object?> custom,
    String objectId,
    DateTime? receivedAt,
    String type,
  });
}

/// @nodoc
class _$ModerationFlaggedEventCopyWithImpl<$Res>
    implements $ModerationFlaggedEventCopyWith<$Res> {
  _$ModerationFlaggedEventCopyWithImpl(this._self, this._then);

  final ModerationFlaggedEvent _self;
  final $Res Function(ModerationFlaggedEvent) _then;

  /// Create a copy of ModerationFlaggedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? contentType = null,
    Object? createdAt = null,
    Object? custom = null,
    Object? objectId = null,
    Object? receivedAt = freezed,
    Object? type = null,
  }) {
    return _then(
      ModerationFlaggedEvent(
        contentType: null == contentType
            ? _self.contentType
            : contentType // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        objectId: null == objectId
            ? _self.objectId
            : objectId // ignore: cast_nullable_to_non_nullable
                  as String,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$ModerationMarkReviewedEvent {
  /// Create a copy of ModerationMarkReviewedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ModerationMarkReviewedEventCopyWith<ModerationMarkReviewedEvent>
  get copyWith =>
      _$ModerationMarkReviewedEventCopyWithImpl<ModerationMarkReviewedEvent>(
        this as ModerationMarkReviewedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ModerationMarkReviewedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ModerationMarkReviewedEvent &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.item, _this.item) || other.item == _this.item) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as ModerationMarkReviewedEvent;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.item,
      _this.message,
      _this.receivedAt,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as ModerationMarkReviewedEvent;
    return 'ModerationMarkReviewedEvent(createdAt: ${_this.createdAt}, custom: ${_this.custom}, item: ${_this.item}, message: ${_this.message}, receivedAt: ${_this.receivedAt}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $ModerationMarkReviewedEventCopyWith<$Res> {
  factory $ModerationMarkReviewedEventCopyWith(
    ModerationMarkReviewedEvent value,
    $Res Function(ModerationMarkReviewedEvent) _then,
  ) = _$ModerationMarkReviewedEventCopyWithImpl;
  @useResult
  $Res call({
    DateTime createdAt,
    Map<String, Object?> custom,
    ReviewQueueItemResponse item,
    MessageResponse? message,
    DateTime? receivedAt,
    String type,
  });
}

/// @nodoc
class _$ModerationMarkReviewedEventCopyWithImpl<$Res>
    implements $ModerationMarkReviewedEventCopyWith<$Res> {
  _$ModerationMarkReviewedEventCopyWithImpl(this._self, this._then);

  final ModerationMarkReviewedEvent _self;
  final $Res Function(ModerationMarkReviewedEvent) _then;

  /// Create a copy of ModerationMarkReviewedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? createdAt = null,
    Object? custom = null,
    Object? item = null,
    Object? message = freezed,
    Object? receivedAt = freezed,
    Object? type = null,
  }) {
    return _then(
      ModerationMarkReviewedEvent(
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        item: null == item
            ? _self.item
            : item // ignore: cast_nullable_to_non_nullable
                  as ReviewQueueItemResponse,
        message: freezed == message
            ? _self.message
            : message // ignore: cast_nullable_to_non_nullable
                  as MessageResponse?,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$PermissionRequestEvent {
  /// Create a copy of PermissionRequestEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PermissionRequestEventCopyWith<PermissionRequestEvent> get copyWith =>
      _$PermissionRequestEventCopyWithImpl<PermissionRequestEvent>(
        this as PermissionRequestEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PermissionRequestEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PermissionRequestEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.permissions,
              _this.permissions,
            ) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as PermissionRequestEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.permissions),
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as PermissionRequestEvent;
    return 'PermissionRequestEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, permissions: ${_this.permissions}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $PermissionRequestEventCopyWith<$Res> {
  factory $PermissionRequestEventCopyWith(
    PermissionRequestEvent value,
    $Res Function(PermissionRequestEvent) _then,
  ) = _$PermissionRequestEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    List<String> permissions,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$PermissionRequestEventCopyWithImpl<$Res>
    implements $PermissionRequestEventCopyWith<$Res> {
  _$PermissionRequestEventCopyWithImpl(this._self, this._then);

  final PermissionRequestEvent _self;
  final $Res Function(PermissionRequestEvent) _then;

  /// Create a copy of PermissionRequestEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? permissions = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      PermissionRequestEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        permissions: null == permissions
            ? _self.permissions
            : permissions // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$UnblockedUserEvent {
  /// Create a copy of UnblockedUserEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UnblockedUserEventCopyWith<UnblockedUserEvent> get copyWith =>
      _$UnblockedUserEventCopyWithImpl<UnblockedUserEvent>(
        this as UnblockedUserEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UnblockedUserEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UnblockedUserEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UnblockedUserEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as UnblockedUserEvent;
    return 'UnblockedUserEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UnblockedUserEventCopyWith<$Res> {
  factory $UnblockedUserEventCopyWith(
    UnblockedUserEvent value,
    $Res Function(UnblockedUserEvent) _then,
  ) = _$UnblockedUserEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$UnblockedUserEventCopyWithImpl<$Res>
    implements $UnblockedUserEventCopyWith<$Res> {
  _$UnblockedUserEventCopyWithImpl(this._self, this._then);

  final UnblockedUserEvent _self;
  final $Res Function(UnblockedUserEvent) _then;

  /// Create a copy of UnblockedUserEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      UnblockedUserEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$UpdatedCallPermissionsEvent {
  /// Create a copy of UpdatedCallPermissionsEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdatedCallPermissionsEventCopyWith<UpdatedCallPermissionsEvent>
  get copyWith =>
      _$UpdatedCallPermissionsEventCopyWithImpl<UpdatedCallPermissionsEvent>(
        this as UpdatedCallPermissionsEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UpdatedCallPermissionsEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdatedCallPermissionsEvent &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(
              other.ownCapabilities,
              _this.ownCapabilities,
            ) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UpdatedCallPermissionsEvent;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.ownCapabilities),
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as UpdatedCallPermissionsEvent;
    return 'UpdatedCallPermissionsEvent(callCid: ${_this.callCid}, createdAt: ${_this.createdAt}, ownCapabilities: ${_this.ownCapabilities}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UpdatedCallPermissionsEventCopyWith<$Res> {
  factory $UpdatedCallPermissionsEventCopyWith(
    UpdatedCallPermissionsEvent value,
    $Res Function(UpdatedCallPermissionsEvent) _then,
  ) = _$UpdatedCallPermissionsEventCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    DateTime createdAt,
    List<OwnCapability> ownCapabilities,
    String type,
    UserResponse user,
  });
}

/// @nodoc
class _$UpdatedCallPermissionsEventCopyWithImpl<$Res>
    implements $UpdatedCallPermissionsEventCopyWith<$Res> {
  _$UpdatedCallPermissionsEventCopyWithImpl(this._self, this._then);

  final UpdatedCallPermissionsEvent _self;
  final $Res Function(UpdatedCallPermissionsEvent) _then;

  /// Create a copy of UpdatedCallPermissionsEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? createdAt = null,
    Object? ownCapabilities = null,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      UpdatedCallPermissionsEvent(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        ownCapabilities: null == ownCapabilities
            ? _self.ownCapabilities
            : ownCapabilities // ignore: cast_nullable_to_non_nullable
                  as List<OwnCapability>,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}

/// @nodoc
mixin _$UserBannedEvent {
  /// Create a copy of UserBannedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserBannedEventCopyWith<UserBannedEvent> get copyWith =>
      _$UserBannedEventCopyWithImpl<UserBannedEvent>(
        this as UserBannedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserBannedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserBannedEvent &&
            (identical(
                  other.banFromFutureChannels,
                  _this.banFromFutureChannels,
                ) ||
                other.banFromFutureChannels == _this.banFromFutureChannels) &&
            const DeepCollectionEquality().equals(
              other.channelCustom,
              _this.channelCustom,
            ) &&
            (identical(other.channelId, _this.channelId) ||
                other.channelId == _this.channelId) &&
            (identical(other.channelMemberCount, _this.channelMemberCount) ||
                other.channelMemberCount == _this.channelMemberCount) &&
            (identical(other.channelMessageCount, _this.channelMessageCount) ||
                other.channelMessageCount == _this.channelMessageCount) &&
            (identical(other.channelType, _this.channelType) ||
                other.channelType == _this.channelType) &&
            (identical(other.cid, _this.cid) || other.cid == _this.cid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.createdBy, _this.createdBy) ||
                other.createdBy == _this.createdBy) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.expiration, _this.expiration) ||
                other.expiration == _this.expiration) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.reviewQueueItemId, _this.reviewQueueItemId) ||
                other.reviewQueueItemId == _this.reviewQueueItemId) &&
            (identical(other.shadow, _this.shadow) ||
                other.shadow == _this.shadow) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.totalBans, _this.totalBans) ||
                other.totalBans == _this.totalBans) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UserBannedEvent;
    return Object.hashAll([
      runtimeType,
      _this.banFromFutureChannels,
      const DeepCollectionEquality().hash(_this.channelCustom),
      _this.channelId,
      _this.channelMemberCount,
      _this.channelMessageCount,
      _this.channelType,
      _this.cid,
      _this.createdAt,
      _this.createdBy,
      const DeepCollectionEquality().hash(_this.custom),
      _this.expiration,
      _this.reason,
      _this.receivedAt,
      _this.reviewQueueItemId,
      _this.shadow,
      _this.team,
      _this.totalBans,
      _this.type,
      _this.user,
    ]);
  }

  @override
  String toString() {
    final _this = this as UserBannedEvent;
    return 'UserBannedEvent(banFromFutureChannels: ${_this.banFromFutureChannels}, channelCustom: ${_this.channelCustom}, channelId: ${_this.channelId}, channelMemberCount: ${_this.channelMemberCount}, channelMessageCount: ${_this.channelMessageCount}, channelType: ${_this.channelType}, cid: ${_this.cid}, createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, custom: ${_this.custom}, expiration: ${_this.expiration}, reason: ${_this.reason}, receivedAt: ${_this.receivedAt}, reviewQueueItemId: ${_this.reviewQueueItemId}, shadow: ${_this.shadow}, team: ${_this.team}, totalBans: ${_this.totalBans}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UserBannedEventCopyWith<$Res> {
  factory $UserBannedEventCopyWith(
    UserBannedEvent value,
    $Res Function(UserBannedEvent) _then,
  ) = _$UserBannedEventCopyWithImpl;
  @useResult
  $Res call({
    bool? banFromFutureChannels,
    Map<String, Object?>? channelCustom,
    String? channelId,
    int? channelMemberCount,
    int? channelMessageCount,
    String? channelType,
    String? cid,
    DateTime createdAt,
    UserResponseCommonFields? createdBy,
    Map<String, Object?> custom,
    DateTime? expiration,
    String? reason,
    DateTime? receivedAt,
    String? reviewQueueItemId,
    bool? shadow,
    String? team,
    int? totalBans,
    String type,
    UserResponseCommonFields user,
  });
}

/// @nodoc
class _$UserBannedEventCopyWithImpl<$Res>
    implements $UserBannedEventCopyWith<$Res> {
  _$UserBannedEventCopyWithImpl(this._self, this._then);

  final UserBannedEvent _self;
  final $Res Function(UserBannedEvent) _then;

  /// Create a copy of UserBannedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? banFromFutureChannels = freezed,
    Object? channelCustom = freezed,
    Object? channelId = freezed,
    Object? channelMemberCount = freezed,
    Object? channelMessageCount = freezed,
    Object? channelType = freezed,
    Object? cid = freezed,
    Object? createdAt = null,
    Object? createdBy = freezed,
    Object? custom = null,
    Object? expiration = freezed,
    Object? reason = freezed,
    Object? receivedAt = freezed,
    Object? reviewQueueItemId = freezed,
    Object? shadow = freezed,
    Object? team = freezed,
    Object? totalBans = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      UserBannedEvent(
        banFromFutureChannels: freezed == banFromFutureChannels
            ? _self.banFromFutureChannels
            : banFromFutureChannels // ignore: cast_nullable_to_non_nullable
                  as bool?,
        channelCustom: freezed == channelCustom
            ? _self.channelCustom
            : channelCustom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        channelId: freezed == channelId
            ? _self.channelId
            : channelId // ignore: cast_nullable_to_non_nullable
                  as String?,
        channelMemberCount: freezed == channelMemberCount
            ? _self.channelMemberCount
            : channelMemberCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        channelMessageCount: freezed == channelMessageCount
            ? _self.channelMessageCount
            : channelMessageCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        channelType: freezed == channelType
            ? _self.channelType
            : channelType // ignore: cast_nullable_to_non_nullable
                  as String?,
        cid: freezed == cid
            ? _self.cid
            : cid // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdBy: freezed == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields?,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        expiration: freezed == expiration
            ? _self.expiration
            : expiration // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        reviewQueueItemId: freezed == reviewQueueItemId
            ? _self.reviewQueueItemId
            : reviewQueueItemId // ignore: cast_nullable_to_non_nullable
                  as String?,
        shadow: freezed == shadow
            ? _self.shadow
            : shadow // ignore: cast_nullable_to_non_nullable
                  as bool?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        totalBans: freezed == totalBans
            ? _self.totalBans
            : totalBans // ignore: cast_nullable_to_non_nullable
                  as int?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields,
      ),
    );
  }
}

/// @nodoc
mixin _$UserDeactivatedEvent {
  /// Create a copy of UserDeactivatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserDeactivatedEventCopyWith<UserDeactivatedEvent> get copyWith =>
      _$UserDeactivatedEventCopyWithImpl<UserDeactivatedEvent>(
        this as UserDeactivatedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserDeactivatedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserDeactivatedEvent &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.createdBy, _this.createdBy) ||
                other.createdBy == _this.createdBy) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UserDeactivatedEvent;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      _this.createdBy,
      const DeepCollectionEquality().hash(_this.custom),
      _this.receivedAt,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as UserDeactivatedEvent;
    return 'UserDeactivatedEvent(createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, custom: ${_this.custom}, receivedAt: ${_this.receivedAt}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UserDeactivatedEventCopyWith<$Res> {
  factory $UserDeactivatedEventCopyWith(
    UserDeactivatedEvent value,
    $Res Function(UserDeactivatedEvent) _then,
  ) = _$UserDeactivatedEventCopyWithImpl;
  @useResult
  $Res call({
    DateTime createdAt,
    UserResponseCommonFields? createdBy,
    Map<String, Object?> custom,
    DateTime? receivedAt,
    String type,
    UserResponseCommonFields user,
  });
}

/// @nodoc
class _$UserDeactivatedEventCopyWithImpl<$Res>
    implements $UserDeactivatedEventCopyWith<$Res> {
  _$UserDeactivatedEventCopyWithImpl(this._self, this._then);

  final UserDeactivatedEvent _self;
  final $Res Function(UserDeactivatedEvent) _then;

  /// Create a copy of UserDeactivatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? createdAt = null,
    Object? createdBy = freezed,
    Object? custom = null,
    Object? receivedAt = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      UserDeactivatedEvent(
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdBy: freezed == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields?,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields,
      ),
    );
  }
}

/// @nodoc
mixin _$UserDeletedEvent {
  /// Create a copy of UserDeletedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserDeletedEventCopyWith<UserDeletedEvent> get copyWith =>
      _$UserDeletedEventCopyWithImpl<UserDeletedEvent>(
        this as UserDeletedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserDeletedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserDeletedEvent &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deleteConversation, _this.deleteConversation) ||
                other.deleteConversation == _this.deleteConversation) &&
            (identical(
                  other.deleteConversationChannels,
                  _this.deleteConversationChannels,
                ) ||
                other.deleteConversationChannels ==
                    _this.deleteConversationChannels) &&
            (identical(other.deleteMessages, _this.deleteMessages) ||
                other.deleteMessages == _this.deleteMessages) &&
            (identical(other.deleteUser, _this.deleteUser) ||
                other.deleteUser == _this.deleteUser) &&
            (identical(other.hardDelete, _this.hardDelete) ||
                other.hardDelete == _this.hardDelete) &&
            (identical(other.markMessagesDeleted, _this.markMessagesDeleted) ||
                other.markMessagesDeleted == _this.markMessagesDeleted) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UserDeletedEvent;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deleteConversation,
      _this.deleteConversationChannels,
      _this.deleteMessages,
      _this.deleteUser,
      _this.hardDelete,
      _this.markMessagesDeleted,
      _this.receivedAt,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as UserDeletedEvent;
    return 'UserDeletedEvent(createdAt: ${_this.createdAt}, custom: ${_this.custom}, deleteConversation: ${_this.deleteConversation}, deleteConversationChannels: ${_this.deleteConversationChannels}, deleteMessages: ${_this.deleteMessages}, deleteUser: ${_this.deleteUser}, hardDelete: ${_this.hardDelete}, markMessagesDeleted: ${_this.markMessagesDeleted}, receivedAt: ${_this.receivedAt}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UserDeletedEventCopyWith<$Res> {
  factory $UserDeletedEventCopyWith(
    UserDeletedEvent value,
    $Res Function(UserDeletedEvent) _then,
  ) = _$UserDeletedEventCopyWithImpl;
  @useResult
  $Res call({
    DateTime createdAt,
    Map<String, Object?> custom,
    String deleteConversation,
    bool deleteConversationChannels,
    String deleteMessages,
    String deleteUser,
    bool hardDelete,
    bool markMessagesDeleted,
    DateTime? receivedAt,
    String type,
    UserResponseCommonFields user,
  });
}

/// @nodoc
class _$UserDeletedEventCopyWithImpl<$Res>
    implements $UserDeletedEventCopyWith<$Res> {
  _$UserDeletedEventCopyWithImpl(this._self, this._then);

  final UserDeletedEvent _self;
  final $Res Function(UserDeletedEvent) _then;

  /// Create a copy of UserDeletedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? createdAt = null,
    Object? custom = null,
    Object? deleteConversation = null,
    Object? deleteConversationChannels = null,
    Object? deleteMessages = null,
    Object? deleteUser = null,
    Object? hardDelete = null,
    Object? markMessagesDeleted = null,
    Object? receivedAt = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      UserDeletedEvent(
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        deleteConversation: null == deleteConversation
            ? _self.deleteConversation
            : deleteConversation // ignore: cast_nullable_to_non_nullable
                  as String,
        deleteConversationChannels: null == deleteConversationChannels
            ? _self.deleteConversationChannels
            : deleteConversationChannels // ignore: cast_nullable_to_non_nullable
                  as bool,
        deleteMessages: null == deleteMessages
            ? _self.deleteMessages
            : deleteMessages // ignore: cast_nullable_to_non_nullable
                  as String,
        deleteUser: null == deleteUser
            ? _self.deleteUser
            : deleteUser // ignore: cast_nullable_to_non_nullable
                  as String,
        hardDelete: null == hardDelete
            ? _self.hardDelete
            : hardDelete // ignore: cast_nullable_to_non_nullable
                  as bool,
        markMessagesDeleted: null == markMessagesDeleted
            ? _self.markMessagesDeleted
            : markMessagesDeleted // ignore: cast_nullable_to_non_nullable
                  as bool,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields,
      ),
    );
  }
}

/// @nodoc
mixin _$UserPresenceChangedEvent {
  /// Create a copy of UserPresenceChangedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserPresenceChangedEventCopyWith<UserPresenceChangedEvent> get copyWith =>
      _$UserPresenceChangedEventCopyWithImpl<UserPresenceChangedEvent>(
        this as UserPresenceChangedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserPresenceChangedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserPresenceChangedEvent &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UserPresenceChangedEvent;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.receivedAt,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as UserPresenceChangedEvent;
    return 'UserPresenceChangedEvent(createdAt: ${_this.createdAt}, custom: ${_this.custom}, receivedAt: ${_this.receivedAt}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UserPresenceChangedEventCopyWith<$Res> {
  factory $UserPresenceChangedEventCopyWith(
    UserPresenceChangedEvent value,
    $Res Function(UserPresenceChangedEvent) _then,
  ) = _$UserPresenceChangedEventCopyWithImpl;
  @useResult
  $Res call({
    DateTime createdAt,
    Map<String, Object?> custom,
    DateTime? receivedAt,
    String type,
    UserResponseCommonFields user,
  });
}

/// @nodoc
class _$UserPresenceChangedEventCopyWithImpl<$Res>
    implements $UserPresenceChangedEventCopyWith<$Res> {
  _$UserPresenceChangedEventCopyWithImpl(this._self, this._then);

  final UserPresenceChangedEvent _self;
  final $Res Function(UserPresenceChangedEvent) _then;

  /// Create a copy of UserPresenceChangedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? createdAt = null,
    Object? custom = null,
    Object? receivedAt = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      UserPresenceChangedEvent(
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields,
      ),
    );
  }
}

/// @nodoc
mixin _$UserReactivatedEvent {
  /// Create a copy of UserReactivatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserReactivatedEventCopyWith<UserReactivatedEvent> get copyWith =>
      _$UserReactivatedEventCopyWithImpl<UserReactivatedEvent>(
        this as UserReactivatedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserReactivatedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserReactivatedEvent &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.createdBy, _this.createdBy) ||
                other.createdBy == _this.createdBy) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UserReactivatedEvent;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      _this.createdBy,
      const DeepCollectionEquality().hash(_this.custom),
      _this.receivedAt,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as UserReactivatedEvent;
    return 'UserReactivatedEvent(createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, custom: ${_this.custom}, receivedAt: ${_this.receivedAt}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UserReactivatedEventCopyWith<$Res> {
  factory $UserReactivatedEventCopyWith(
    UserReactivatedEvent value,
    $Res Function(UserReactivatedEvent) _then,
  ) = _$UserReactivatedEventCopyWithImpl;
  @useResult
  $Res call({
    DateTime createdAt,
    UserResponseCommonFields? createdBy,
    Map<String, Object?> custom,
    DateTime? receivedAt,
    String type,
    UserResponseCommonFields user,
  });
}

/// @nodoc
class _$UserReactivatedEventCopyWithImpl<$Res>
    implements $UserReactivatedEventCopyWith<$Res> {
  _$UserReactivatedEventCopyWithImpl(this._self, this._then);

  final UserReactivatedEvent _self;
  final $Res Function(UserReactivatedEvent) _then;

  /// Create a copy of UserReactivatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? createdAt = null,
    Object? createdBy = freezed,
    Object? custom = null,
    Object? receivedAt = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      UserReactivatedEvent(
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdBy: freezed == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields?,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields,
      ),
    );
  }
}

/// @nodoc
mixin _$UserUnbannedEvent {
  /// Create a copy of UserUnbannedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserUnbannedEventCopyWith<UserUnbannedEvent> get copyWith =>
      _$UserUnbannedEventCopyWithImpl<UserUnbannedEvent>(
        this as UserUnbannedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserUnbannedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserUnbannedEvent &&
            const DeepCollectionEquality().equals(
              other.channelCustom,
              _this.channelCustom,
            ) &&
            (identical(other.channelId, _this.channelId) ||
                other.channelId == _this.channelId) &&
            (identical(other.channelMemberCount, _this.channelMemberCount) ||
                other.channelMemberCount == _this.channelMemberCount) &&
            (identical(other.channelMessageCount, _this.channelMessageCount) ||
                other.channelMessageCount == _this.channelMessageCount) &&
            (identical(other.channelType, _this.channelType) ||
                other.channelType == _this.channelType) &&
            (identical(other.cid, _this.cid) || other.cid == _this.cid) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.createdBy, _this.createdBy) ||
                other.createdBy == _this.createdBy) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.shadow, _this.shadow) ||
                other.shadow == _this.shadow) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UserUnbannedEvent;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.channelCustom),
      _this.channelId,
      _this.channelMemberCount,
      _this.channelMessageCount,
      _this.channelType,
      _this.cid,
      _this.createdAt,
      _this.createdBy,
      const DeepCollectionEquality().hash(_this.custom),
      _this.receivedAt,
      _this.shadow,
      _this.team,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as UserUnbannedEvent;
    return 'UserUnbannedEvent(channelCustom: ${_this.channelCustom}, channelId: ${_this.channelId}, channelMemberCount: ${_this.channelMemberCount}, channelMessageCount: ${_this.channelMessageCount}, channelType: ${_this.channelType}, cid: ${_this.cid}, createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, custom: ${_this.custom}, receivedAt: ${_this.receivedAt}, shadow: ${_this.shadow}, team: ${_this.team}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UserUnbannedEventCopyWith<$Res> {
  factory $UserUnbannedEventCopyWith(
    UserUnbannedEvent value,
    $Res Function(UserUnbannedEvent) _then,
  ) = _$UserUnbannedEventCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?>? channelCustom,
    String? channelId,
    int? channelMemberCount,
    int? channelMessageCount,
    String? channelType,
    String? cid,
    DateTime createdAt,
    UserResponseCommonFields? createdBy,
    Map<String, Object?> custom,
    DateTime? receivedAt,
    bool? shadow,
    String? team,
    String type,
    UserResponseCommonFields user,
  });
}

/// @nodoc
class _$UserUnbannedEventCopyWithImpl<$Res>
    implements $UserUnbannedEventCopyWith<$Res> {
  _$UserUnbannedEventCopyWithImpl(this._self, this._then);

  final UserUnbannedEvent _self;
  final $Res Function(UserUnbannedEvent) _then;

  /// Create a copy of UserUnbannedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channelCustom = freezed,
    Object? channelId = freezed,
    Object? channelMemberCount = freezed,
    Object? channelMessageCount = freezed,
    Object? channelType = freezed,
    Object? cid = freezed,
    Object? createdAt = null,
    Object? createdBy = freezed,
    Object? custom = null,
    Object? receivedAt = freezed,
    Object? shadow = freezed,
    Object? team = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      UserUnbannedEvent(
        channelCustom: freezed == channelCustom
            ? _self.channelCustom
            : channelCustom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        channelId: freezed == channelId
            ? _self.channelId
            : channelId // ignore: cast_nullable_to_non_nullable
                  as String?,
        channelMemberCount: freezed == channelMemberCount
            ? _self.channelMemberCount
            : channelMemberCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        channelMessageCount: freezed == channelMessageCount
            ? _self.channelMessageCount
            : channelMessageCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        channelType: freezed == channelType
            ? _self.channelType
            : channelType // ignore: cast_nullable_to_non_nullable
                  as String?,
        cid: freezed == cid
            ? _self.cid
            : cid // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdBy: freezed == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields?,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        shadow: freezed == shadow
            ? _self.shadow
            : shadow // ignore: cast_nullable_to_non_nullable
                  as bool?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponseCommonFields,
      ),
    );
  }
}

/// @nodoc
mixin _$UserUpdatedEvent {
  /// Create a copy of UserUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserUpdatedEventCopyWith<UserUpdatedEvent> get copyWith =>
      _$UserUpdatedEventCopyWithImpl<UserUpdatedEvent>(
        this as UserUpdatedEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserUpdatedEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserUpdatedEvent &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.receivedAt, _this.receivedAt) ||
                other.receivedAt == _this.receivedAt) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UserUpdatedEvent;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.receivedAt,
      _this.type,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as UserUpdatedEvent;
    return 'UserUpdatedEvent(createdAt: ${_this.createdAt}, custom: ${_this.custom}, receivedAt: ${_this.receivedAt}, type: ${_this.type}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UserUpdatedEventCopyWith<$Res> {
  factory $UserUpdatedEventCopyWith(
    UserUpdatedEvent value,
    $Res Function(UserUpdatedEvent) _then,
  ) = _$UserUpdatedEventCopyWithImpl;
  @useResult
  $Res call({
    DateTime createdAt,
    Map<String, Object?> custom,
    DateTime? receivedAt,
    String type,
    UserResponsePrivacyFields user,
  });
}

/// @nodoc
class _$UserUpdatedEventCopyWithImpl<$Res>
    implements $UserUpdatedEventCopyWith<$Res> {
  _$UserUpdatedEventCopyWithImpl(this._self, this._then);

  final UserUpdatedEvent _self;
  final $Res Function(UserUpdatedEvent) _then;

  /// Create a copy of UserUpdatedEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? createdAt = null,
    Object? custom = null,
    Object? receivedAt = freezed,
    Object? type = null,
    Object? user = null,
  }) {
    return _then(
      UserUpdatedEvent(
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        receivedAt: freezed == receivedAt
            ? _self.receivedAt
            : receivedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponsePrivacyFields,
      ),
    );
  }
}
