// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientEvent {
  /// Create a copy of ClientEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ClientEventCopyWith<ClientEvent> get copyWith =>
      _$ClientEventCopyWithImpl<ClientEvent>(this as ClientEvent, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ClientEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ClientEvent &&
            (identical(other.callSessionId, _this.callSessionId) ||
                other.callSessionId == _this.callSessionId) &&
            (identical(
                  other.cameraPermissionStatus,
                  _this.cameraPermissionStatus,
                ) ||
                other.cameraPermissionStatus == _this.cameraPermissionStatus) &&
            (identical(
                  other.coordinatorConnectId,
                  _this.coordinatorConnectId,
                ) ||
                other.coordinatorConnectId == _this.coordinatorConnectId) &&
            (identical(other.elapsedTime, _this.elapsedTime) ||
                other.elapsedTime == _this.elapsedTime) &&
            (identical(other.eventType, _this.eventType) ||
                other.eventType == _this.eventType) &&
            (identical(other.iceState, _this.iceState) ||
                other.iceState == _this.iceState) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.joinAttemptId, _this.joinAttemptId) ||
                other.joinAttemptId == _this.joinAttemptId) &&
            (identical(other.joinReason, _this.joinReason) ||
                other.joinReason == _this.joinReason) &&
            (identical(other.leaveInitiator, _this.leaveInitiator) ||
                other.leaveInitiator == _this.leaveInitiator) &&
            (identical(other.leaveReason, _this.leaveReason) ||
                other.leaveReason == _this.leaveReason) &&
            (identical(
                  other.microphonePermissionStatus,
                  _this.microphonePermissionStatus,
                ) ||
                other.microphonePermissionStatus ==
                    _this.microphonePermissionStatus) &&
            (identical(other.outcome, _this.outcome) ||
                other.outcome == _this.outcome) &&
            (identical(other.peerConnection, _this.peerConnection) ||
                other.peerConnection == _this.peerConnection) &&
            (identical(
                  other.previouslyConnectedTimestamp,
                  _this.previouslyConnectedTimestamp,
                ) ||
                other.previouslyConnectedTimestamp ==
                    _this.previouslyConnectedTimestamp) &&
            (identical(other.retryCountAttempt, _this.retryCountAttempt) ||
                other.retryCountAttempt == _this.retryCountAttempt) &&
            (identical(other.retryFailureCode, _this.retryFailureCode) ||
                other.retryFailureCode == _this.retryFailureCode) &&
            (identical(other.retryFailureReason, _this.retryFailureReason) ||
                other.retryFailureReason == _this.retryFailureReason) &&
            (identical(other.screenShareStatus, _this.screenShareStatus) ||
                other.screenShareStatus == _this.screenShareStatus) &&
            (identical(other.sdkVersion, _this.sdkVersion) ||
                other.sdkVersion == _this.sdkVersion) &&
            (identical(other.sfuId, _this.sfuId) ||
                other.sfuId == _this.sfuId) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.stage, _this.stage) ||
                other.stage == _this.stage) &&
            (identical(other.stageId, _this.stageId) ||
                other.stageId == _this.stageId) &&
            (identical(other.timestamp, _this.timestamp) ||
                other.timestamp == _this.timestamp) &&
            (identical(other.trackId, _this.trackId) ||
                other.trackId == _this.trackId) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.userAgent, _this.userAgent) ||
                other.userAgent == _this.userAgent) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(
                  other.wasPreviouslyConnected,
                  _this.wasPreviouslyConnected,
                ) ||
                other.wasPreviouslyConnected == _this.wasPreviouslyConnected));
  }

  @override
  int get hashCode {
    final _this = this as ClientEvent;
    return Object.hashAll([
      runtimeType,
      _this.callSessionId,
      _this.cameraPermissionStatus,
      _this.coordinatorConnectId,
      _this.elapsedTime,
      _this.eventType,
      _this.iceState,
      _this.id,
      _this.joinAttemptId,
      _this.joinReason,
      _this.leaveInitiator,
      _this.leaveReason,
      _this.microphonePermissionStatus,
      _this.outcome,
      _this.peerConnection,
      _this.previouslyConnectedTimestamp,
      _this.retryCountAttempt,
      _this.retryFailureCode,
      _this.retryFailureReason,
      _this.screenShareStatus,
      _this.sdkVersion,
      _this.sfuId,
      _this.source,
      _this.stage,
      _this.stageId,
      _this.timestamp,
      _this.trackId,
      _this.type,
      _this.userAgent,
      _this.userId,
      _this.wasPreviouslyConnected,
    ]);
  }

  @override
  String toString() {
    final _this = this as ClientEvent;
    return 'ClientEvent(callSessionId: ${_this.callSessionId}, cameraPermissionStatus: ${_this.cameraPermissionStatus}, coordinatorConnectId: ${_this.coordinatorConnectId}, elapsedTime: ${_this.elapsedTime}, eventType: ${_this.eventType}, iceState: ${_this.iceState}, id: ${_this.id}, joinAttemptId: ${_this.joinAttemptId}, joinReason: ${_this.joinReason}, leaveInitiator: ${_this.leaveInitiator}, leaveReason: ${_this.leaveReason}, microphonePermissionStatus: ${_this.microphonePermissionStatus}, outcome: ${_this.outcome}, peerConnection: ${_this.peerConnection}, previouslyConnectedTimestamp: ${_this.previouslyConnectedTimestamp}, retryCountAttempt: ${_this.retryCountAttempt}, retryFailureCode: ${_this.retryFailureCode}, retryFailureReason: ${_this.retryFailureReason}, screenShareStatus: ${_this.screenShareStatus}, sdkVersion: ${_this.sdkVersion}, sfuId: ${_this.sfuId}, source: ${_this.source}, stage: ${_this.stage}, stageId: ${_this.stageId}, timestamp: ${_this.timestamp}, trackId: ${_this.trackId}, type: ${_this.type}, userAgent: ${_this.userAgent}, userId: ${_this.userId}, wasPreviouslyConnected: ${_this.wasPreviouslyConnected})';
  }
}

/// @nodoc
abstract mixin class $ClientEventCopyWith<$Res> {
  factory $ClientEventCopyWith(
    ClientEvent value,
    $Res Function(ClientEvent) _then,
  ) = _$ClientEventCopyWithImpl;
  @useResult
  $Res call({
    String? callSessionId,
    String? cameraPermissionStatus,
    String? coordinatorConnectId,
    int? elapsedTime,
    String? eventType,
    String? iceState,
    String? id,
    String? joinAttemptId,
    String? joinReason,
    String? leaveInitiator,
    String? leaveReason,
    String? microphonePermissionStatus,
    String? outcome,
    String? peerConnection,
    DateTime? previouslyConnectedTimestamp,
    int? retryCountAttempt,
    String? retryFailureCode,
    String? retryFailureReason,
    String? screenShareStatus,
    String? sdkVersion,
    String? sfuId,
    String? source,
    String? stage,
    String? stageId,
    DateTime? timestamp,
    String? trackId,
    String? type,
    String? userAgent,
    String? userId,
    bool? wasPreviouslyConnected,
  });
}

/// @nodoc
class _$ClientEventCopyWithImpl<$Res> implements $ClientEventCopyWith<$Res> {
  _$ClientEventCopyWithImpl(this._self, this._then);

  final ClientEvent _self;
  final $Res Function(ClientEvent) _then;

  /// Create a copy of ClientEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callSessionId = freezed,
    Object? cameraPermissionStatus = freezed,
    Object? coordinatorConnectId = freezed,
    Object? elapsedTime = freezed,
    Object? eventType = freezed,
    Object? iceState = freezed,
    Object? id = freezed,
    Object? joinAttemptId = freezed,
    Object? joinReason = freezed,
    Object? leaveInitiator = freezed,
    Object? leaveReason = freezed,
    Object? microphonePermissionStatus = freezed,
    Object? outcome = freezed,
    Object? peerConnection = freezed,
    Object? previouslyConnectedTimestamp = freezed,
    Object? retryCountAttempt = freezed,
    Object? retryFailureCode = freezed,
    Object? retryFailureReason = freezed,
    Object? screenShareStatus = freezed,
    Object? sdkVersion = freezed,
    Object? sfuId = freezed,
    Object? source = freezed,
    Object? stage = freezed,
    Object? stageId = freezed,
    Object? timestamp = freezed,
    Object? trackId = freezed,
    Object? type = freezed,
    Object? userAgent = freezed,
    Object? userId = freezed,
    Object? wasPreviouslyConnected = freezed,
  }) {
    return _then(
      ClientEvent(
        callSessionId: freezed == callSessionId
            ? _self.callSessionId
            : callSessionId // ignore: cast_nullable_to_non_nullable
                  as String?,
        cameraPermissionStatus: freezed == cameraPermissionStatus
            ? _self.cameraPermissionStatus
            : cameraPermissionStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        coordinatorConnectId: freezed == coordinatorConnectId
            ? _self.coordinatorConnectId
            : coordinatorConnectId // ignore: cast_nullable_to_non_nullable
                  as String?,
        elapsedTime: freezed == elapsedTime
            ? _self.elapsedTime
            : elapsedTime // ignore: cast_nullable_to_non_nullable
                  as int?,
        eventType: freezed == eventType
            ? _self.eventType
            : eventType // ignore: cast_nullable_to_non_nullable
                  as String?,
        iceState: freezed == iceState
            ? _self.iceState
            : iceState // ignore: cast_nullable_to_non_nullable
                  as String?,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        joinAttemptId: freezed == joinAttemptId
            ? _self.joinAttemptId
            : joinAttemptId // ignore: cast_nullable_to_non_nullable
                  as String?,
        joinReason: freezed == joinReason
            ? _self.joinReason
            : joinReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        leaveInitiator: freezed == leaveInitiator
            ? _self.leaveInitiator
            : leaveInitiator // ignore: cast_nullable_to_non_nullable
                  as String?,
        leaveReason: freezed == leaveReason
            ? _self.leaveReason
            : leaveReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        microphonePermissionStatus: freezed == microphonePermissionStatus
            ? _self.microphonePermissionStatus
            : microphonePermissionStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        outcome: freezed == outcome
            ? _self.outcome
            : outcome // ignore: cast_nullable_to_non_nullable
                  as String?,
        peerConnection: freezed == peerConnection
            ? _self.peerConnection
            : peerConnection // ignore: cast_nullable_to_non_nullable
                  as String?,
        previouslyConnectedTimestamp: freezed == previouslyConnectedTimestamp
            ? _self.previouslyConnectedTimestamp
            : previouslyConnectedTimestamp // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        retryCountAttempt: freezed == retryCountAttempt
            ? _self.retryCountAttempt
            : retryCountAttempt // ignore: cast_nullable_to_non_nullable
                  as int?,
        retryFailureCode: freezed == retryFailureCode
            ? _self.retryFailureCode
            : retryFailureCode // ignore: cast_nullable_to_non_nullable
                  as String?,
        retryFailureReason: freezed == retryFailureReason
            ? _self.retryFailureReason
            : retryFailureReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        screenShareStatus: freezed == screenShareStatus
            ? _self.screenShareStatus
            : screenShareStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        sdkVersion: freezed == sdkVersion
            ? _self.sdkVersion
            : sdkVersion // ignore: cast_nullable_to_non_nullable
                  as String?,
        sfuId: freezed == sfuId
            ? _self.sfuId
            : sfuId // ignore: cast_nullable_to_non_nullable
                  as String?,
        source: freezed == source
            ? _self.source
            : source // ignore: cast_nullable_to_non_nullable
                  as String?,
        stage: freezed == stage
            ? _self.stage
            : stage // ignore: cast_nullable_to_non_nullable
                  as String?,
        stageId: freezed == stageId
            ? _self.stageId
            : stageId // ignore: cast_nullable_to_non_nullable
                  as String?,
        timestamp: freezed == timestamp
            ? _self.timestamp
            : timestamp // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        trackId: freezed == trackId
            ? _self.trackId
            : trackId // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: freezed == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String?,
        userAgent: freezed == userAgent
            ? _self.userAgent
            : userAgent // ignore: cast_nullable_to_non_nullable
                  as String?,
        userId: freezed == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String?,
        wasPreviouslyConnected: freezed == wasPreviouslyConnected
            ? _self.wasPreviouslyConnected
            : wasPreviouslyConnected // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
