//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ApiClient {
  ApiClient({
    this.basePath = 'https://chat.stream-io-api.com',
    this.authentication,
  });

  final String basePath;
  final Authentication? authentication;

  var _client = Client();
  final _defaultHeaderMap = <String, String>{};

  /// Returns the current HTTP [Client] instance to use in this class.
  ///
  /// The return value is guaranteed to never be null.
  Client get client => _client;

  /// Requests to use a new HTTP [Client] in this class.
  set client(Client newClient) {
    _client = newClient;
  }

  Map<String, String> get defaultHeaderMap => _defaultHeaderMap;

  void addDefaultHeader(String key, String value) {
    _defaultHeaderMap[key] = value;
  }

  // We don't use a Map<String, String> for queryParams.
  // If collectionFormat is 'multi', a key might appear multiple times.
  Future<Response> invokeAPI(
    String path,
    String method,
    List<QueryParam> queryParams,
    Object? body,
    Map<String, String> headerParams,
    Map<String, String> formParams,
    String? contentType,
  ) async {
    await authentication?.applyToParams(queryParams, headerParams);

    headerParams.addAll(_defaultHeaderMap);
    if (contentType != null) {
      headerParams['Content-Type'] = contentType;
    }

    final urlEncodedQueryParams = queryParams.map((param) => '$param');
    final queryString = urlEncodedQueryParams.isNotEmpty
        ? '?${urlEncodedQueryParams.join('&')}'
        : '';
    final uri = Uri.parse('$basePath$path$queryString');

    try {
      // Special case for uploading a single file which isn't a 'multipart/form-data'.
      if (body is MultipartFile &&
          (contentType == null ||
              !contentType.toLowerCase().startsWith('multipart/form-data'))) {
        final request = StreamedRequest(method, uri);
        request.headers.addAll(headerParams);
        request.contentLength = body.length;
        body.finalize().listen(
              request.sink.add,
              onDone: request.sink.close,
              // ignore: avoid_types_on_closure_parameters
              onError: (Object error, StackTrace trace) => request.sink.close(),
              cancelOnError: true,
            );
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      if (body is MultipartRequest) {
        final request = MultipartRequest(method, uri);
        request.fields.addAll(body.fields);
        request.files.addAll(body.files);
        request.headers.addAll(body.headers);
        request.headers.addAll(headerParams);
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      final msgBody = contentType == 'application/x-www-form-urlencoded'
          ? formParams
          : await serializeAsync(body);
      final nullableHeaderParams = headerParams.isEmpty ? null : headerParams;

      switch (method) {
        case 'POST':
          return await _client.post(
            uri,
            headers: nullableHeaderParams,
            body: msgBody,
          );
        case 'PUT':
          return await _client.put(
            uri,
            headers: nullableHeaderParams,
            body: msgBody,
          );
        case 'DELETE':
          return await _client.delete(
            uri,
            headers: nullableHeaderParams,
            body: msgBody,
          );
        case 'PATCH':
          return await _client.patch(
            uri,
            headers: nullableHeaderParams,
            body: msgBody,
          );
        case 'HEAD':
          return await _client.head(
            uri,
            headers: nullableHeaderParams,
          );
        case 'GET':
          return await _client.get(
            uri,
            headers: nullableHeaderParams,
          );
      }
    } on SocketException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Socket operation failed: $method $path',
        error,
        trace,
      );
    } on TlsException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'TLS/SSL communication failed: $method $path',
        error,
        trace,
      );
    } on IOException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'I/O operation failed: $method $path',
        error,
        trace,
      );
    } on ClientException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'HTTP connection failed: $method $path',
        error,
        trace,
      );
    } on Exception catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Exception occurred: $method $path',
        error,
        trace,
      );
    }

    throw ApiException(
      HttpStatus.badRequest,
      'Invalid HTTP operation: $method $path',
    );
  }

  Future<dynamic> deserializeAsync(
    String value,
    String targetType, {
    bool growable = false,
  }) async =>
      // ignore: deprecated_member_use_from_same_package
      deserialize(value, targetType, growable: growable);

  @Deprecated(
      'Scheduled for removal in OpenAPI Generator 6.x. Use deserializeAsync() instead.')
  dynamic deserialize(
    String value,
    String targetType, {
    bool growable = false,
  }) {
    // Remove all spaces. Necessary for regular expressions as well.
    targetType =
        targetType.replaceAll(' ', ''); // ignore: parameter_assignments

    // If the expected target type is String, nothing to do...
    return targetType == 'String'
        ? value
        : fromJson(json.decode(value), targetType, growable: growable);
  }

  // ignore: deprecated_member_use_from_same_package
  Future<String> serializeAsync(Object? value) async => serialize(value);

  @Deprecated(
      'Scheduled for removal in OpenAPI Generator 6.x. Use serializeAsync() instead.')
  String serialize(Object? value) => value == null ? '' : json.encode(value);

  /// Returns a native instance of an OpenAPI class matching the [specified type][targetType].
  static dynamic fromJson(
    dynamic value,
    String targetType, {
    bool growable = false,
  }) {
    try {
      switch (targetType) {
        case 'String':
          return value is String ? value : value.toString();
        case 'int':
          return value is int ? value : int.parse('$value');
        case 'double':
          return value is double ? value : double.parse('$value');
        case 'bool':
          if (value is bool) {
            return value;
          }
          final valueString = '$value'.toLowerCase();
          return valueString == 'true' || valueString == '1';
        case 'DateTime':
          return value is DateTime ? value : DateTime.tryParse(value);
        case 'APIError':
          return APIError.fromJson(value);
        case 'AcceptCallRequest':
          return AcceptCallRequest.fromJson(value);
        case 'AcceptCallResponse':
          return AcceptCallResponse.fromJson(value);
        case 'AppEventResponse':
          return AppEventResponse.fromJson(value);
        case 'AppUpdatedEvent':
          return AppUpdatedEvent.fromJson(value);
        case 'AudioSettingsRequest':
          return AudioSettingsRequest.fromJson(value);
        case 'AudioSettingsResponse':
          return AudioSettingsResponse.fromJson(value);
        case 'BackstageSettingsRequest':
          return BackstageSettingsRequest.fromJson(value);
        case 'BackstageSettingsResponse':
          return BackstageSettingsResponse.fromJson(value);
        case 'BlockUserRequest':
          return BlockUserRequest.fromJson(value);
        case 'BlockUserResponse':
          return BlockUserResponse.fromJson(value);
        case 'BlockedUserEvent':
          return BlockedUserEvent.fromJson(value);
        case 'Bound':
          return Bound.fromJson(value);
        case 'BroadcastSettingsRequest':
          return BroadcastSettingsRequest.fromJson(value);
        case 'BroadcastSettingsResponse':
          return BroadcastSettingsResponse.fromJson(value);
        case 'CallAcceptedEvent':
          return CallAcceptedEvent.fromJson(value);
        case 'CallClosedCaption':
          return CallClosedCaption.fromJson(value);
        case 'CallClosedCaptionsFailedEvent':
          return CallClosedCaptionsFailedEvent.fromJson(value);
        case 'CallClosedCaptionsStartedEvent':
          return CallClosedCaptionsStartedEvent.fromJson(value);
        case 'CallClosedCaptionsStoppedEvent':
          return CallClosedCaptionsStoppedEvent.fromJson(value);
        case 'CallCreatedEvent':
          return CallCreatedEvent.fromJson(value);
        case 'CallDTMFEvent':
          return CallDTMFEvent.fromJson(value);
        case 'CallDeletedEvent':
          return CallDeletedEvent.fromJson(value);
        case 'CallDurationReport':
          return CallDurationReport.fromJson(value);
        case 'CallDurationReportResponse':
          return CallDurationReportResponse.fromJson(value);
        case 'CallEndedEvent':
          return CallEndedEvent.fromJson(value);
        case 'CallFrameRecordingFailedEvent':
          return CallFrameRecordingFailedEvent.fromJson(value);
        case 'CallFrameRecordingFrameReadyEvent':
          return CallFrameRecordingFrameReadyEvent.fromJson(value);
        case 'CallFrameRecordingStartedEvent':
          return CallFrameRecordingStartedEvent.fromJson(value);
        case 'CallFrameRecordingStoppedEvent':
          return CallFrameRecordingStoppedEvent.fromJson(value);
        case 'CallHLSBroadcastingFailedEvent':
          return CallHLSBroadcastingFailedEvent.fromJson(value);
        case 'CallHLSBroadcastingStartedEvent':
          return CallHLSBroadcastingStartedEvent.fromJson(value);
        case 'CallHLSBroadcastingStoppedEvent':
          return CallHLSBroadcastingStoppedEvent.fromJson(value);
        case 'CallIngressResponse':
          return CallIngressResponse.fromJson(value);
        case 'CallLevelEventPayload':
          return CallLevelEventPayload.fromJson(value);
        case 'CallLiveStartedEvent':
          return CallLiveStartedEvent.fromJson(value);
        case 'CallMemberAddedEvent':
          return CallMemberAddedEvent.fromJson(value);
        case 'CallMemberRemovedEvent':
          return CallMemberRemovedEvent.fromJson(value);
        case 'CallMemberUpdatedEvent':
          return CallMemberUpdatedEvent.fromJson(value);
        case 'CallMemberUpdatedPermissionEvent':
          return CallMemberUpdatedPermissionEvent.fromJson(value);
        case 'CallMissedEvent':
          return CallMissedEvent.fromJson(value);
        case 'CallModerationBlurEvent':
          return CallModerationBlurEvent.fromJson(value);
        case 'CallModerationWarningEvent':
          return CallModerationWarningEvent.fromJson(value);
        case 'CallNotificationEvent':
          return CallNotificationEvent.fromJson(value);
        case 'CallParticipantCountReport':
          return CallParticipantCountReport.fromJson(value);
        case 'CallParticipantCountReportResponse':
          return CallParticipantCountReportResponse.fromJson(value);
        case 'CallParticipantResponse':
          return CallParticipantResponse.fromJson(value);
        case 'CallParticipantTimeline':
          return CallParticipantTimeline.fromJson(value);
        case 'CallReactionEvent':
          return CallReactionEvent.fromJson(value);
        case 'CallRecording':
          return CallRecording.fromJson(value);
        case 'CallRecordingFailedEvent':
          return CallRecordingFailedEvent.fromJson(value);
        case 'CallRecordingReadyEvent':
          return CallRecordingReadyEvent.fromJson(value);
        case 'CallRecordingStartedEvent':
          return CallRecordingStartedEvent.fromJson(value);
        case 'CallRecordingStoppedEvent':
          return CallRecordingStoppedEvent.fromJson(value);
        case 'CallRejectedEvent':
          return CallRejectedEvent.fromJson(value);
        case 'CallReportResponse':
          return CallReportResponse.fromJson(value);
        case 'CallRequest':
          return CallRequest.fromJson(value);
        case 'CallResponse':
          return CallResponse.fromJson(value);
        case 'CallRingEvent':
          return CallRingEvent.fromJson(value);
        case 'CallRtmpBroadcastFailedEvent':
          return CallRtmpBroadcastFailedEvent.fromJson(value);
        case 'CallRtmpBroadcastStartedEvent':
          return CallRtmpBroadcastStartedEvent.fromJson(value);
        case 'CallRtmpBroadcastStoppedEvent':
          return CallRtmpBroadcastStoppedEvent.fromJson(value);
        case 'CallSessionEndedEvent':
          return CallSessionEndedEvent.fromJson(value);
        case 'CallSessionParticipantCountsUpdatedEvent':
          return CallSessionParticipantCountsUpdatedEvent.fromJson(value);
        case 'CallSessionParticipantJoinedEvent':
          return CallSessionParticipantJoinedEvent.fromJson(value);
        case 'CallSessionParticipantLeftEvent':
          return CallSessionParticipantLeftEvent.fromJson(value);
        case 'CallSessionResponse':
          return CallSessionResponse.fromJson(value);
        case 'CallSessionStartedEvent':
          return CallSessionStartedEvent.fromJson(value);
        case 'CallSettingsRequest':
          return CallSettingsRequest.fromJson(value);
        case 'CallSettingsResponse':
          return CallSettingsResponse.fromJson(value);
        case 'CallStateResponseFields':
          return CallStateResponseFields.fromJson(value);
        case 'CallStatsLocation':
          return CallStatsLocation.fromJson(value);
        case 'CallStatsMapLocation':
          return CallStatsMapLocation.fromJson(value);
        case 'CallStatsMapPublisher':
          return CallStatsMapPublisher.fromJson(value);
        case 'CallStatsMapPublishers':
          return CallStatsMapPublishers.fromJson(value);
        case 'CallStatsMapSFUs':
          return CallStatsMapSFUs.fromJson(value);
        case 'CallStatsMapSubscriber':
          return CallStatsMapSubscriber.fromJson(value);
        case 'CallStatsMapSubscribers':
          return CallStatsMapSubscribers.fromJson(value);
        case 'CallStatsParticipant':
          return CallStatsParticipant.fromJson(value);
        case 'CallStatsParticipantCounts':
          return CallStatsParticipantCounts.fromJson(value);
        case 'CallStatsParticipantSession':
          return CallStatsParticipantSession.fromJson(value);
        case 'CallStatsReportReadyEvent':
          return CallStatsReportReadyEvent.fromJson(value);
        case 'CallStatsReportSummaryResponse':
          return CallStatsReportSummaryResponse.fromJson(value);
        case 'CallTranscription':
          return CallTranscription.fromJson(value);
        case 'CallTranscriptionFailedEvent':
          return CallTranscriptionFailedEvent.fromJson(value);
        case 'CallTranscriptionReadyEvent':
          return CallTranscriptionReadyEvent.fromJson(value);
        case 'CallTranscriptionStartedEvent':
          return CallTranscriptionStartedEvent.fromJson(value);
        case 'CallTranscriptionStoppedEvent':
          return CallTranscriptionStoppedEvent.fromJson(value);
        case 'CallUpdatedEvent':
          return CallUpdatedEvent.fromJson(value);
        case 'CallUserFeedbackSubmittedEvent':
          return CallUserFeedbackSubmittedEvent.fromJson(value);
        case 'CallUserMutedEvent':
          return CallUserMutedEvent.fromJson(value);
        case 'CallsPerDayReport':
          return CallsPerDayReport.fromJson(value);
        case 'CallsPerDayReportResponse':
          return CallsPerDayReportResponse.fromJson(value);
        case 'ChatActivityStatsResponse':
          return ChatActivityStatsResponse.fromJson(value);
        case 'ChatPreferencesResponse':
          return ChatPreferencesResponse.fromJson(value);
        case 'ClosedCaptionEvent':
          return ClosedCaptionEvent.fromJson(value);
        case 'CollectUserFeedbackRequest':
          return CollectUserFeedbackRequest.fromJson(value);
        case 'CollectUserFeedbackResponse':
          return CollectUserFeedbackResponse.fromJson(value);
        case 'CompositeRecordingResponse':
          return CompositeRecordingResponse.fromJson(value);
        case 'ConnectUserDetailsRequest':
          return ConnectUserDetailsRequest.fromJson(value);
        case 'ConnectedEvent':
          return ConnectedEvent.fromJson(value);
        case 'ConnectionErrorEvent':
          return ConnectionErrorEvent.fromJson(value);
        case 'CoordinatesResponse':
          return CoordinatesResponse.fromJson(value);
        case 'CountByMinuteResponse':
          return CountByMinuteResponse.fromJson(value);
        case 'CreateDeviceRequest':
          return CreateDeviceRequest.fromJson(value);
        case 'CreateGuestRequest':
          return CreateGuestRequest.fromJson(value);
        case 'CreateGuestResponse':
          return CreateGuestResponse.fromJson(value);
        case 'Credentials':
          return Credentials.fromJson(value);
        case 'CustomVideoEvent':
          return CustomVideoEvent.fromJson(value);
        case 'DailyAggregateCallDurationReportResponse':
          return DailyAggregateCallDurationReportResponse.fromJson(value);
        case 'DailyAggregateCallParticipantCountReportResponse':
          return DailyAggregateCallParticipantCountReportResponse.fromJson(
              value);
        case 'DailyAggregateCallsPerDayReportResponse':
          return DailyAggregateCallsPerDayReportResponse.fromJson(value);
        case 'DailyAggregateQualityScoreReportResponse':
          return DailyAggregateQualityScoreReportResponse.fromJson(value);
        case 'DailyAggregateSDKUsageReportResponse':
          return DailyAggregateSDKUsageReportResponse.fromJson(value);
        case 'DailyAggregateUserFeedbackReportResponse':
          return DailyAggregateUserFeedbackReportResponse.fromJson(value);
        case 'DeleteCallRequest':
          return DeleteCallRequest.fromJson(value);
        case 'DeleteCallResponse':
          return DeleteCallResponse.fromJson(value);
        case 'DeleteRecordingResponse':
          return DeleteRecordingResponse.fromJson(value);
        case 'DeleteTranscriptionResponse':
          return DeleteTranscriptionResponse.fromJson(value);
        case 'DeviceResponse':
          return DeviceResponse.fromJson(value);
        case 'EdgeResponse':
          return EdgeResponse.fromJson(value);
        case 'EgressHLSResponse':
          return EgressHLSResponse.fromJson(value);
        case 'EgressRTMPResponse':
          return EgressRTMPResponse.fromJson(value);
        case 'EgressResponse':
          return EgressResponse.fromJson(value);
        case 'EndCallResponse':
          return EndCallResponse.fromJson(value);
        case 'EncryptionSettingsRequest':
          return EncryptionSettingsRequest.fromJson(value);
        case 'EncryptionSettingsResponse':
          return EncryptionSettingsResponse.fromJson(value);
        case 'FeedsPreferencesResponse':
          return FeedsPreferencesResponse.fromJson(value);
        case 'FileUploadConfig':
          return FileUploadConfig.fromJson(value);
        case 'FrameRecordingResponse':
          return FrameRecordingResponse.fromJson(value);
        case 'FrameRecordingSettingsRequest':
          return FrameRecordingSettingsRequest.fromJson(value);
        case 'FrameRecordingSettingsResponse':
          return FrameRecordingSettingsResponse.fromJson(value);
        case 'GeofenceSettingsRequest':
          return GeofenceSettingsRequest.fromJson(value);
        case 'GeofenceSettingsResponse':
          return GeofenceSettingsResponse.fromJson(value);
        case 'GetCallParticipantSessionMetricsResponse':
          return GetCallParticipantSessionMetricsResponse.fromJson(value);
        case 'GetCallReportResponse':
          return GetCallReportResponse.fromJson(value);
        case 'GetCallResponse':
          return GetCallResponse.fromJson(value);
        case 'GetCallSessionParticipantStatsDetailsResponse':
          return GetCallSessionParticipantStatsDetailsResponse.fromJson(value);
        case 'GetEdgesResponse':
          return GetEdgesResponse.fromJson(value);
        case 'GetOrCreateCallRequest':
          return GetOrCreateCallRequest.fromJson(value);
        case 'GetOrCreateCallResponse':
          return GetOrCreateCallResponse.fromJson(value);
        case 'GoLiveRequest':
          return GoLiveRequest.fromJson(value);
        case 'GoLiveResponse':
          return GoLiveResponse.fromJson(value);
        case 'GroupedStatsResponse':
          return GroupedStatsResponse.fromJson(value);
        case 'HLSSettingsRequest':
          return HLSSettingsRequest.fromJson(value);
        case 'HLSSettingsResponse':
          return HLSSettingsResponse.fromJson(value);
        case 'HealthCheckEvent':
          return HealthCheckEvent.fromJson(value);
        case 'ICEServerResponse':
          return ICEServerResponse.fromJson(value);
        case 'IndividualRecordingResponse':
          return IndividualRecordingResponse.fromJson(value);
        case 'IndividualRecordingSettingsRequest':
          return IndividualRecordingSettingsRequest.fromJson(value);
        case 'IndividualRecordingSettingsResponse':
          return IndividualRecordingSettingsResponse.fromJson(value);
        case 'IngressAudioEncodingOptionsRequest':
          return IngressAudioEncodingOptionsRequest.fromJson(value);
        case 'IngressAudioEncodingResponse':
          return IngressAudioEncodingResponse.fromJson(value);
        case 'IngressErrorEvent':
          return IngressErrorEvent.fromJson(value);
        case 'IngressSettingsRequest':
          return IngressSettingsRequest.fromJson(value);
        case 'IngressSettingsResponse':
          return IngressSettingsResponse.fromJson(value);
        case 'IngressSourceRequest':
          return IngressSourceRequest.fromJson(value);
        case 'IngressSourceResponse':
          return IngressSourceResponse.fromJson(value);
        case 'IngressStartedEvent':
          return IngressStartedEvent.fromJson(value);
        case 'IngressStoppedEvent':
          return IngressStoppedEvent.fromJson(value);
        case 'IngressVideoEncodingOptionsRequest':
          return IngressVideoEncodingOptionsRequest.fromJson(value);
        case 'IngressVideoEncodingResponse':
          return IngressVideoEncodingResponse.fromJson(value);
        case 'IngressVideoLayerRequest':
          return IngressVideoLayerRequest.fromJson(value);
        case 'IngressVideoLayerResponse':
          return IngressVideoLayerResponse.fromJson(value);
        case 'JoinCallRequest':
          return JoinCallRequest.fromJson(value);
        case 'JoinCallResponse':
          return JoinCallResponse.fromJson(value);
        case 'KickUserRequest':
          return KickUserRequest.fromJson(value);
        case 'KickUserResponse':
          return KickUserResponse.fromJson(value);
        case 'KickedUserEvent':
          return KickedUserEvent.fromJson(value);
        case 'LayoutSettingsRequest':
          return LayoutSettingsRequest.fromJson(value);
        case 'LimitsSettingsRequest':
          return LimitsSettingsRequest.fromJson(value);
        case 'LimitsSettingsResponse':
          return LimitsSettingsResponse.fromJson(value);
        case 'ListDevicesResponse':
          return ListDevicesResponse.fromJson(value);
        case 'ListRecordingsResponse':
          return ListRecordingsResponse.fromJson(value);
        case 'ListTranscriptionsResponse':
          return ListTranscriptionsResponse.fromJson(value);
        case 'LocationResponse':
          return LocationResponse.fromJson(value);
        case 'MemberRequest':
          return MemberRequest.fromJson(value);
        case 'MemberResponse':
          return MemberResponse.fromJson(value);
        case 'MessageStatsResponse':
          return MessageStatsResponse.fromJson(value);
        case 'MetricDescriptor':
          return MetricDescriptor.fromJson(value);
        case 'MetricThreshold':
          return MetricThreshold.fromJson(value);
        case 'MetricTimeSeries':
          return MetricTimeSeries.fromJson(value);
        case 'MuteUsersRequest':
          return MuteUsersRequest.fromJson(value);
        case 'MuteUsersResponse':
          return MuteUsersResponse.fromJson(value);
        case 'NetworkMetricsReportResponse':
          return NetworkMetricsReportResponse.fromJson(value);
        case 'NoiseCancellationSettings':
          return NoiseCancellationSettings.fromJson(value);
        case 'OwnCapability':
          return OwnCapabilityTypeTransformer().decode(value);
        case 'OwnUserResponse':
          return OwnUserResponse.fromJson(value);
        case 'ParticipantCountByMinuteResponse':
          return ParticipantCountByMinuteResponse.fromJson(value);
        case 'ParticipantCountOverTimeResponse':
          return ParticipantCountOverTimeResponse.fromJson(value);
        case 'ParticipantReportResponse':
          return ParticipantReportResponse.fromJson(value);
        case 'ParticipantSeriesPublisherStats':
          return ParticipantSeriesPublisherStats.fromJson(value);
        case 'ParticipantSeriesSubscriberStats':
          return ParticipantSeriesSubscriberStats.fromJson(value);
        case 'ParticipantSeriesSubscriptionTrackMetrics':
          return ParticipantSeriesSubscriptionTrackMetrics.fromJson(value);
        case 'ParticipantSeriesTimeframe':
          return ParticipantSeriesTimeframe.fromJson(value);
        case 'ParticipantSeriesTrackMetrics':
          return ParticipantSeriesTrackMetrics.fromJson(value);
        case 'ParticipantSeriesUserStats':
          return ParticipantSeriesUserStats.fromJson(value);
        case 'ParticipantSessionDetails':
          return ParticipantSessionDetails.fromJson(value);
        case 'PerSDKUsageReport':
          return PerSDKUsageReport.fromJson(value);
        case 'PermissionRequestEvent':
          return PermissionRequestEvent.fromJson(value);
        case 'PinRequest':
          return PinRequest.fromJson(value);
        case 'PinResponse':
          return PinResponse.fromJson(value);
        case 'PublishedTrackFlags':
          return PublishedTrackFlags.fromJson(value);
        case 'PublishedTrackMetrics':
          return PublishedTrackMetrics.fromJson(value);
        case 'PublisherStatsResponse':
          return PublisherStatsResponse.fromJson(value);
        case 'PushPreferencesResponse':
          return PushPreferencesResponse.fromJson(value);
        case 'QualityScoreReport':
          return QualityScoreReport.fromJson(value);
        case 'QualityScoreReportResponse':
          return QualityScoreReportResponse.fromJson(value);
        case 'QueryAggregateCallStatsRequest':
          return QueryAggregateCallStatsRequest.fromJson(value);
        case 'QueryAggregateCallStatsResponse':
          return QueryAggregateCallStatsResponse.fromJson(value);
        case 'QueryCallMembersRequest':
          return QueryCallMembersRequest.fromJson(value);
        case 'QueryCallMembersResponse':
          return QueryCallMembersResponse.fromJson(value);
        case 'QueryCallParticipantSessionsResponse':
          return QueryCallParticipantSessionsResponse.fromJson(value);
        case 'QueryCallParticipantsRequest':
          return QueryCallParticipantsRequest.fromJson(value);
        case 'QueryCallParticipantsResponse':
          return QueryCallParticipantsResponse.fromJson(value);
        case 'QueryCallSessionParticipantStatsResponse':
          return QueryCallSessionParticipantStatsResponse.fromJson(value);
        case 'QueryCallSessionParticipantStatsTimelineResponse':
          return QueryCallSessionParticipantStatsTimelineResponse.fromJson(
              value);
        case 'QueryCallStatsMapResponse':
          return QueryCallStatsMapResponse.fromJson(value);
        case 'QueryCallStatsRequest':
          return QueryCallStatsRequest.fromJson(value);
        case 'QueryCallStatsResponse':
          return QueryCallStatsResponse.fromJson(value);
        case 'QueryCallsRequest':
          return QueryCallsRequest.fromJson(value);
        case 'QueryCallsResponse':
          return QueryCallsResponse.fromJson(value);
        case 'RTMPBroadcastRequest':
          return RTMPBroadcastRequest.fromJson(value);
        case 'RTMPIngress':
          return RTMPIngress.fromJson(value);
        case 'RTMPSettingsRequest':
          return RTMPSettingsRequest.fromJson(value);
        case 'RTMPSettingsResponse':
          return RTMPSettingsResponse.fromJson(value);
        case 'RawRecordingResponse':
          return RawRecordingResponse.fromJson(value);
        case 'RawRecordingSettingsRequest':
          return RawRecordingSettingsRequest.fromJson(value);
        case 'RawRecordingSettingsResponse':
          return RawRecordingSettingsResponse.fromJson(value);
        case 'RecordSettingsRequest':
          return RecordSettingsRequest.fromJson(value);
        case 'RecordSettingsResponse':
          return RecordSettingsResponse.fromJson(value);
        case 'RejectCallRequest':
          return RejectCallRequest.fromJson(value);
        case 'RejectCallResponse':
          return RejectCallResponse.fromJson(value);
        case 'ReportByHistogramBucket':
          return ReportByHistogramBucket.fromJson(value);
        case 'ReportResponse':
          return ReportResponse.fromJson(value);
        case 'RequestPermissionRequest':
          return RequestPermissionRequest.fromJson(value);
        case 'RequestPermissionResponse':
          return RequestPermissionResponse.fromJson(value);
        //MANUAL_EDIT
        case 'DurationResponse':
          return DurationResponse.fromJson(value);
        case 'ResolutionMetricsTimeSeries':
          return ResolutionMetricsTimeSeries.fromJson(value);
        case 'ResolveSipAuthRequest':
          return ResolveSipAuthRequest.fromJson(value);
        case 'ResolveSipAuthResponse':
          return ResolveSipAuthResponse.fromJson(value);
        case 'ResolveSipInboundRequest':
          return ResolveSipInboundRequest.fromJson(value);
        case 'ResolveSipInboundResponse':
          return ResolveSipInboundResponse.fromJson(value);
        case 'RingCallRequest':
          return RingCallRequest.fromJson(value);
        case 'RingCallResponse':
          return RingCallResponse.fromJson(value);
        case 'RingSettingsRequest':
          return RingSettingsRequest.fromJson(value);
        case 'RingSettingsResponse':
          return RingSettingsResponse.fromJson(value);
        case 'SDKUsageReport':
          return SDKUsageReport.fromJson(value);
        case 'SDKUsageReportResponse':
          return SDKUsageReportResponse.fromJson(value);
        case 'SFULocationResponse':
          return SFULocationResponse.fromJson(value);
        case 'SFUResponse':
          return SFUResponse.fromJson(value);
        case 'SIPCallConfigsResponse':
          return SIPCallConfigsResponse.fromJson(value);
        case 'SIPCallerConfigsResponse':
          return SIPCallerConfigsResponse.fromJson(value);
        case 'SIPChallengeRequest':
          return SIPChallengeRequest.fromJson(value);
        case 'SIPDirectRoutingRuleCallConfigsResponse':
          return SIPDirectRoutingRuleCallConfigsResponse.fromJson(value);
        case 'SIPInboundRoutingRulePinConfigsResponse':
          return SIPInboundRoutingRulePinConfigsResponse.fromJson(value);
        case 'SIPInboundRoutingRuleResponse':
          return SIPInboundRoutingRuleResponse.fromJson(value);
        case 'SIPPinProtectionConfigsResponse':
          return SIPPinProtectionConfigsResponse.fromJson(value);
        case 'SIPTrunkResponse':
          return SIPTrunkResponse.fromJson(value);
        case 'SRTIngress':
          return SRTIngress.fromJson(value);
        case 'ScreensharingSettingsRequest':
          return ScreensharingSettingsRequest.fromJson(value);
        case 'ScreensharingSettingsResponse':
          return ScreensharingSettingsResponse.fromJson(value);
        case 'SendCallEventRequest':
          return SendCallEventRequest.fromJson(value);
        case 'SendCallEventResponse':
          return SendCallEventResponse.fromJson(value);
        case 'SendVideoReactionRequest':
          return SendVideoReactionRequest.fromJson(value);
        case 'SendVideoReactionResponse':
          return SendVideoReactionResponse.fromJson(value);
        case 'SessionClient':
          return SessionClient.fromJson(value);
        case 'SessionSettingsRequest':
          return SessionSettingsRequest.fromJson(value);
        case 'SessionSettingsResponse':
          return SessionSettingsResponse.fromJson(value);
        case 'SessionWarningResponse':
          return SessionWarningResponse.fromJson(value);
        case 'SipInboundCredentials':
          return SipInboundCredentials.fromJson(value);
        case 'SortParamRequest':
          return SortParamRequest.fromJson(value);
        case 'SpeechSegmentConfig':
          return SpeechSegmentConfig.fromJson(value);
        case 'StartClosedCaptionsRequest':
          return StartClosedCaptionsRequest.fromJson(value);
        case 'StartClosedCaptionsResponse':
          return StartClosedCaptionsResponse.fromJson(value);
        case 'StartFrameRecordingRequest':
          return StartFrameRecordingRequest.fromJson(value);
        case 'StartFrameRecordingResponse':
          return StartFrameRecordingResponse.fromJson(value);
        case 'StartHLSBroadcastingResponse':
          return StartHLSBroadcastingResponse.fromJson(value);
        case 'StartRTMPBroadcastsRequest':
          return StartRTMPBroadcastsRequest.fromJson(value);
        case 'StartRTMPBroadcastsResponse':
          return StartRTMPBroadcastsResponse.fromJson(value);
        case 'StartRecordingRequest':
          return StartRecordingRequest.fromJson(value);
        case 'StartRecordingResponse':
          return StartRecordingResponse.fromJson(value);
        case 'StartTranscriptionRequest':
          return StartTranscriptionRequest.fromJson(value);
        case 'StartTranscriptionResponse':
          return StartTranscriptionResponse.fromJson(value);
        case 'PlaybackResponse':
          return PlaybackResponse.fromJson(value);
        case 'ReportHLSStatsResponse':
          return ReportHLSStatsResponse.fromJson(value);
        case 'ReportHLSStatsRequest':
          return ReportHLSStatsRequest.fromJson(value);
        case 'HLSPlaybackStats':
          return HLSPlaybackStats.fromJson(value);
        case 'HLSPlayerEvent':
          return HLSPlayerEvent.fromJson(value);
        case 'StatsOptions':
          return StatsOptions.fromJson(value);
        case 'StopAllRTMPBroadcastsResponse':
          return StopAllRTMPBroadcastsResponse.fromJson(value);
        case 'StopClosedCaptionsRequest':
          return StopClosedCaptionsRequest.fromJson(value);
        case 'StopClosedCaptionsResponse':
          return StopClosedCaptionsResponse.fromJson(value);
        case 'StopFrameRecordingResponse':
          return StopFrameRecordingResponse.fromJson(value);
        case 'StopHLSBroadcastingResponse':
          return StopHLSBroadcastingResponse.fromJson(value);
        case 'StopLiveRequest':
          return StopLiveRequest.fromJson(value);
        case 'StopLiveResponse':
          return StopLiveResponse.fromJson(value);
        case 'StopRTMPBroadcastsResponse':
          return StopRTMPBroadcastsResponse.fromJson(value);
        case 'StopRecordingResponse':
          return StopRecordingResponse.fromJson(value);
        case 'StopTranscriptionRequest':
          return StopTranscriptionRequest.fromJson(value);
        case 'StopTranscriptionResponse':
          return StopTranscriptionResponse.fromJson(value);
        case 'SubscriberStatsResponse':
          return SubscriberStatsResponse.fromJson(value);
        case 'TargetResolution':
          return TargetResolution.fromJson(value);
        case 'ThumbnailResponse':
          return ThumbnailResponse.fromJson(value);
        case 'ThumbnailsSettingsRequest':
          return ThumbnailsSettingsRequest.fromJson(value);
        case 'ThumbnailsSettingsResponse':
          return ThumbnailsSettingsResponse.fromJson(value);
        case 'TrackStatsResponse':
          return TrackStatsResponse.fromJson(value);
        case 'TranscriptionSettingsRequest':
          return TranscriptionSettingsRequest.fromJson(value);
        case 'TranscriptionSettingsResponse':
          return TranscriptionSettingsResponse.fromJson(value);
        case 'TranslationSettings':
          return TranslationSettings.fromJson(value);
        case 'UnblockUserRequest':
          return UnblockUserRequest.fromJson(value);
        case 'UnblockUserResponse':
          return UnblockUserResponse.fromJson(value);
        case 'UnblockedUserEvent':
          return UnblockedUserEvent.fromJson(value);
        case 'UnpinRequest':
          return UnpinRequest.fromJson(value);
        case 'UnpinResponse':
          return UnpinResponse.fromJson(value);
        case 'UpdateCallMembersRequest':
          return UpdateCallMembersRequest.fromJson(value);
        case 'UpdateCallMembersResponse':
          return UpdateCallMembersResponse.fromJson(value);
        case 'UpdateCallRequest':
          return UpdateCallRequest.fromJson(value);
        case 'UpdateCallResponse':
          return UpdateCallResponse.fromJson(value);
        case 'UpdateUserPermissionsRequest':
          return UpdateUserPermissionsRequest.fromJson(value);
        case 'UpdateUserPermissionsResponse':
          return UpdateUserPermissionsResponse.fromJson(value);
        case 'UpdatedCallPermissionsEvent':
          return UpdatedCallPermissionsEvent.fromJson(value);
        case 'UserBannedEvent':
          return UserBannedEvent.fromJson(value);
        case 'UserDeactivatedEvent':
          return UserDeactivatedEvent.fromJson(value);
        case 'UserDeletedEvent':
          return UserDeletedEvent.fromJson(value);
        case 'UserFeedbackReport':
          return UserFeedbackReport.fromJson(value);
        case 'UserFeedbackReportResponse':
          return UserFeedbackReportResponse.fromJson(value);
        case 'UserPresenceChangedEvent':
          return UserPresenceChangedEvent.fromJson(value);
        case 'UserRatingReportResponse':
          return UserRatingReportResponse.fromJson(value);
        case 'UserReactivatedEvent':
          return UserReactivatedEvent.fromJson(value);
        case 'UserRequest':
          return UserRequest.fromJson(value);
        case 'UserResponse':
          return UserResponse.fromJson(value);
        case 'UserResponseCommonFields':
          return UserResponseCommonFields.fromJson(value);
        case 'UserResponsePrivacyFields':
          return UserResponsePrivacyFields.fromJson(value);
        case 'UserUnbannedEvent':
          return UserUnbannedEvent.fromJson(value);
        case 'UserUpdatedEvent':
          return UserUpdatedEvent.fromJson(value);
        case 'VideoEvent':
          return VideoEvent.fromJson(value);
        case 'VideoReactionOverTimeResponse':
          return VideoReactionOverTimeResponse.fromJson(value);
        case 'VideoReactionResponse':
          return VideoReactionResponse.fromJson(value);
        case 'VideoReactionsResponse':
          return VideoReactionsResponse.fromJson(value);
        case 'VideoSettingsRequest':
          return VideoSettingsRequest.fromJson(value);
        case 'VideoSettingsResponse':
          return VideoSettingsResponse.fromJson(value);
        case 'WHIPIngress':
          return WHIPIngress.fromJson(value);
        case 'WSAuthMessage':
          return WSAuthMessage.fromJson(value);
        case 'WSCallEvent':
          return WSCallEvent.fromJson(value);
        default:
          dynamic match;
          if (value is List &&
              (match = _regList.firstMatch(targetType)?.group(1)) != null) {
            return value
                .map<dynamic>((dynamic v) => fromJson(
                      v,
                      match,
                      growable: growable,
                    ))
                .toList(growable: growable);
          }
          if (value is Set &&
              (match = _regSet.firstMatch(targetType)?.group(1)) != null) {
            return value
                .map<dynamic>((dynamic v) => fromJson(
                      v,
                      match,
                      growable: growable,
                    ))
                .toSet();
          }
          if (value is Map &&
              (match = _regMap.firstMatch(targetType)?.group(1)) != null) {
            return Map<String, dynamic>.fromIterables(
              value.keys.cast<String>(),
              value.values.map<dynamic>((dynamic v) => fromJson(
                    v,
                    match,
                    growable: growable,
                  )),
            );
          }
      }
    } on Exception catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.internalServerError,
        'Exception during deserialization.',
        error,
        trace,
      );
    }
    throw ApiException(
      HttpStatus.internalServerError,
      'Could not find a suitable class for deserialization',
    );
  }
}

/// Primarily intended for use in an isolate.
class DeserializationMessage {
  const DeserializationMessage({
    required this.json,
    required this.targetType,
    this.growable = false,
  });

  /// The JSON value to deserialize.
  final String json;

  /// Target type to deserialize to.
  final String targetType;

  /// Whether to make deserialized lists or maps growable.
  final bool growable;
}

/// Primarily intended for use in an isolate.
Future<dynamic> decodeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String' ? message.json : json.decode(message.json);
}

/// Primarily intended for use in an isolate.
Future<dynamic> deserializeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
      ? message.json
      : ApiClient.fromJson(
          json.decode(message.json),
          targetType,
          growable: message.growable,
        );
}

/// Primarily intended for use in an isolate.
Future<String> serializeAsync(Object? value) async =>
    value == null ? '' : json.encode(value);
