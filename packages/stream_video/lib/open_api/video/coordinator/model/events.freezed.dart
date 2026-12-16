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
mixin _$BlockedUserEvent {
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
mixin _$CallAcceptedEvent {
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
mixin _$CallClosedCaptionsFailedEvent {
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
mixin _$CallClosedCaptionsStartedEvent {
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
mixin _$CallClosedCaptionsStoppedEvent {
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
mixin _$CallCreatedEvent {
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
mixin _$CallDataEvent {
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
mixin _$CallDeletedEvent {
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
mixin _$CallDTMFEvent {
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
mixin _$CallEndedEvent {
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
mixin _$CallFrameRecordingFailedEvent {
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
mixin _$CallFrameRecordingFrameReadyEvent {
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
mixin _$CallFrameRecordingStartedEvent {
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
mixin _$CallFrameRecordingStoppedEvent {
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
mixin _$CallHLSBroadcastingFailedEvent {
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
mixin _$CallHLSBroadcastingStartedEvent {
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
mixin _$CallHLSBroadcastingStoppedEvent {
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
mixin _$CallLiveStartedEvent {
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
mixin _$CallMemberAddedEvent {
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
mixin _$CallMemberRemovedEvent {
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
mixin _$CallMemberUpdatedEvent {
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
mixin _$CallMemberUpdatedPermissionEvent {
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
mixin _$CallMissedEvent {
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
mixin _$CallModerationBlurEvent {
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
mixin _$CallModerationWarningEvent {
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
mixin _$CallNotificationEvent {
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
mixin _$CallReactionEvent {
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
mixin _$CallRecordingFailedEvent {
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
mixin _$CallRecordingReadyEvent {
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
mixin _$CallRecordingStartedEvent {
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
mixin _$CallRecordingStoppedEvent {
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
mixin _$CallRejectedEvent {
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
mixin _$CallRingEvent {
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
mixin _$CallRtmpBroadcastFailedEvent {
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
mixin _$CallRtmpBroadcastStartedEvent {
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
mixin _$CallRtmpBroadcastStoppedEvent {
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
mixin _$CallSessionEndedEvent {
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
mixin _$CallSessionParticipantCountsUpdatedEvent {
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
mixin _$CallSessionParticipantJoinedEvent {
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
mixin _$CallSessionParticipantLeftEvent {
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
mixin _$CallSessionStartedEvent {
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
mixin _$CallStatsReportReadyEvent {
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
mixin _$CallTranscriptionFailedEvent {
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
mixin _$CallTranscriptionReadyEvent {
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
mixin _$CallTranscriptionStartedEvent {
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
mixin _$CallTranscriptionStoppedEvent {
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
mixin _$CallUpdatedEvent {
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
mixin _$CallUserFeedbackSubmittedEvent {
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
mixin _$CallUserMutedEvent {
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
mixin _$ClosedCaptionEvent {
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
mixin _$CustomVideoEvent {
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
mixin _$IngressErrorEvent {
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
mixin _$IngressStartedEvent {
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
mixin _$IngressStoppedEvent {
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
mixin _$KickedUserEvent {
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
mixin _$PermissionRequestEvent {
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
mixin _$UnblockedUserEvent {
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
mixin _$UpdatedCallPermissionsEvent {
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
mixin _$UserBannedEvent {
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
mixin _$UserDeactivatedEvent {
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
mixin _$UserDeletedEvent {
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
mixin _$UserPresenceChangedEvent {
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
mixin _$UserReactivatedEvent {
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
mixin _$UserUnbannedEvent {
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
mixin _$UserUpdatedEvent {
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
