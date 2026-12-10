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
