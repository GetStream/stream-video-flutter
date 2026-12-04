// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_call_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetCallReportResponse {
  /// Create a copy of GetCallReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetCallReportResponseCopyWith<GetCallReportResponse> get copyWith =>
      _$GetCallReportResponseCopyWithImpl<GetCallReportResponse>(
        this as GetCallReportResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as GetCallReportResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetCallReportResponse &&
            (identical(other.chatActivity, _this.chatActivity) ||
                other.chatActivity == _this.chatActivity) &&
            (identical(other.digest, _this.digest) ||
                other.digest == _this.digest) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.report, _this.report) ||
                other.report == _this.report) &&
            (identical(other.session, _this.session) ||
                other.session == _this.session) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            const DeepCollectionEquality().equals(
              other.videoReactions,
              _this.videoReactions,
            ));
  }

  @override
  int get hashCode {
    final _this = this as GetCallReportResponse;
    return Object.hash(
      runtimeType,
      _this.chatActivity,
      _this.digest,
      _this.duration,
      _this.report,
      _this.session,
      _this.sessionId,
      const DeepCollectionEquality().hash(_this.videoReactions),
    );
  }

  @override
  String toString() {
    final _this = this as GetCallReportResponse;
    return 'GetCallReportResponse(chatActivity: ${_this.chatActivity}, digest: ${_this.digest}, duration: ${_this.duration}, report: ${_this.report}, session: ${_this.session}, sessionId: ${_this.sessionId}, videoReactions: ${_this.videoReactions})';
  }
}

/// @nodoc
abstract mixin class $GetCallReportResponseCopyWith<$Res> {
  factory $GetCallReportResponseCopyWith(
    GetCallReportResponse value,
    $Res Function(GetCallReportResponse) _then,
  ) = _$GetCallReportResponseCopyWithImpl;
  @useResult
  $Res call({
    ChatActivityStatsResponse? chatActivity,
    BroadcastDigest? digest,
    String duration,
    ReportResponse report,
    CallSessionResponse? session,
    String sessionId,
    List<VideoReactionsResponse>? videoReactions,
  });
}

/// @nodoc
class _$GetCallReportResponseCopyWithImpl<$Res>
    implements $GetCallReportResponseCopyWith<$Res> {
  _$GetCallReportResponseCopyWithImpl(this._self, this._then);

  final GetCallReportResponse _self;
  final $Res Function(GetCallReportResponse) _then;

  /// Create a copy of GetCallReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatActivity = freezed,
    Object? digest = freezed,
    Object? duration = null,
    Object? report = null,
    Object? session = freezed,
    Object? sessionId = null,
    Object? videoReactions = freezed,
  }) {
    return _then(
      GetCallReportResponse(
        chatActivity: freezed == chatActivity
            ? _self.chatActivity
            : chatActivity // ignore: cast_nullable_to_non_nullable
                  as ChatActivityStatsResponse?,
        digest: freezed == digest
            ? _self.digest
            : digest // ignore: cast_nullable_to_non_nullable
                  as BroadcastDigest?,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        report: null == report
            ? _self.report
            : report // ignore: cast_nullable_to_non_nullable
                  as ReportResponse,
        session: freezed == session
            ? _self.session
            : session // ignore: cast_nullable_to_non_nullable
                  as CallSessionResponse?,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        videoReactions: freezed == videoReactions
            ? _self.videoReactions
            : videoReactions // ignore: cast_nullable_to_non_nullable
                  as List<VideoReactionsResponse>?,
      ),
    );
  }
}
