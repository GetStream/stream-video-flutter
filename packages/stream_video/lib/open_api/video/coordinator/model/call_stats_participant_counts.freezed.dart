// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_stats_participant_counts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStatsParticipantCounts {
  @override
  bool operator ==(Object other) {
    final _this = this as CallStatsParticipantCounts;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStatsParticipantCounts &&
            (identical(other.averageJitterMs, _this.averageJitterMs) ||
                other.averageJitterMs == _this.averageJitterMs) &&
            (identical(other.averageLatencyMs, _this.averageLatencyMs) ||
                other.averageLatencyMs == _this.averageLatencyMs) &&
            (identical(other.avgUserRating, _this.avgUserRating) ||
                other.avgUserRating == _this.avgUserRating) &&
            (identical(other.callEventCount, _this.callEventCount) ||
                other.callEventCount == _this.callEventCount) &&
            (identical(other.cqScore, _this.cqScore) ||
                other.cqScore == _this.cqScore) &&
            (identical(other.liveSessions, _this.liveSessions) ||
                other.liveSessions == _this.liveSessions) &&
            (identical(
                  other.maxFreezesDurationMs,
                  _this.maxFreezesDurationMs,
                ) ||
                other.maxFreezesDurationMs == _this.maxFreezesDurationMs) &&
            (identical(other.minUserRating, _this.minUserRating) ||
                other.minUserRating == _this.minUserRating) &&
            (identical(other.participants, _this.participants) ||
                other.participants == _this.participants) &&
            (identical(
                  other.peakConcurrentSessions,
                  _this.peakConcurrentSessions,
                ) ||
                other.peakConcurrentSessions == _this.peakConcurrentSessions) &&
            (identical(other.peakConcurrentUsers, _this.peakConcurrentUsers) ||
                other.peakConcurrentUsers == _this.peakConcurrentUsers) &&
            (identical(other.publishers, _this.publishers) ||
                other.publishers == _this.publishers) &&
            (identical(other.sessions, _this.sessions) ||
                other.sessions == _this.sessions) &&
            (identical(other.sfusUsed, _this.sfusUsed) ||
                other.sfusUsed == _this.sfusUsed) &&
            (identical(
                  other.totalParticipantDuration,
                  _this.totalParticipantDuration,
                ) ||
                other.totalParticipantDuration ==
                    _this.totalParticipantDuration));
  }

  @override
  int get hashCode {
    final _this = this as CallStatsParticipantCounts;
    return Object.hash(
      runtimeType,
      _this.averageJitterMs,
      _this.averageLatencyMs,
      _this.avgUserRating,
      _this.callEventCount,
      _this.cqScore,
      _this.liveSessions,
      _this.maxFreezesDurationMs,
      _this.minUserRating,
      _this.participants,
      _this.peakConcurrentSessions,
      _this.peakConcurrentUsers,
      _this.publishers,
      _this.sessions,
      _this.sfusUsed,
      _this.totalParticipantDuration,
    );
  }

  @override
  String toString() {
    final _this = this as CallStatsParticipantCounts;
    return 'CallStatsParticipantCounts(averageJitterMs: ${_this.averageJitterMs}, averageLatencyMs: ${_this.averageLatencyMs}, avgUserRating: ${_this.avgUserRating}, callEventCount: ${_this.callEventCount}, cqScore: ${_this.cqScore}, liveSessions: ${_this.liveSessions}, maxFreezesDurationMs: ${_this.maxFreezesDurationMs}, minUserRating: ${_this.minUserRating}, participants: ${_this.participants}, peakConcurrentSessions: ${_this.peakConcurrentSessions}, peakConcurrentUsers: ${_this.peakConcurrentUsers}, publishers: ${_this.publishers}, sessions: ${_this.sessions}, sfusUsed: ${_this.sfusUsed}, totalParticipantDuration: ${_this.totalParticipantDuration})';
  }
}
