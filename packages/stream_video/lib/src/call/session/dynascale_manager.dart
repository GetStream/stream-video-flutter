import 'dart:async';

import 'package:meta/meta.dart';
import 'package:rxdart/rxdart.dart';

import '../../../protobuf/video/sfu/signal_rpc/signal.pb.dart' as sfu;
import '../../extensions/call_participant_state_ext.dart';
import '../../logger/impl/tagged_logger.dart';
import '../../models/models.dart';
import '../../sfu/data/models/sfu_model_mapper_extensions.dart';
import '../../sfu/data/models/sfu_subscription_details.dart';
import '../../sfu/data/models/sfu_track_type.dart';
import '../../sfu/sfu_client.dart';
import '../../utils/debounce_buffer.dart';
import '../../utils/none.dart';
import '../../utils/result.dart';
import '../../webrtc/model/rtc_model_mapper_extensions.dart';
import '../../webrtc/model/rtc_video_dimension.dart';
import '../state/call_state_notifier.dart';

class IncomingVideoSettings {
  IncomingVideoSettings({
    required this.enabled,
    required this.preferredResolution,
    required this.participants,
  });

  factory IncomingVideoSettings.default_() => IncomingVideoSettings(
    enabled: null,
    preferredResolution: null,
    participants: {},
  );

  final bool? enabled;
  final RtcVideoDimension? preferredResolution;
  final Map<String, ({bool enabled, RtcVideoDimension? preferredResolution})>
  participants;

  bool isParticipantVideoEnabled(String sessionId) {
    return participants[sessionId]?.enabled ?? enabled ?? true;
  }
}

const _debounceDuration = Duration(milliseconds: 200);

class DynascaleManager {
  DynascaleManager({
    required this.stateManager,
  });

  late final _logger = taggedLogger(tag: 'SV:DynascaleManager');

  final CallStateNotifier stateManager;
  late SfuClient sfuClient;
  late String sessionId;

  // Until a session joins, and once disposed, there is no SFU to update; the
  // overrides are applied with the first subscriptions instead.
  bool _hasSession = false;

  final BehaviorSubject<Map<String, SfuSubscriptionDetails>>
  _currentTrackSubscriptionsSubject = BehaviorSubject.seeded({});

  final BehaviorSubject<IncomingVideoSettings?>
  _videoTrackSubscriptionsOverrides = BehaviorSubject.seeded(null);

  IncomingVideoSettings? get incomingVideoSettings =>
      _videoTrackSubscriptionsOverrides.value;

  /// [incomingVideoSettings], and every change to it.
  ///
  /// Emits the current settings to a new listener first.
  Stream<IncomingVideoSettings?> get incomingVideoSettingsStream =>
      _videoTrackSubscriptionsOverrides.stream;

  late final _saBuffer = DebounceBuffer<SubscriptionChange, Result<None>>(
    duration: _debounceDuration,
    onBuffered: updateSubscriptions,
    onCancel: () => failureWithError('SubscriptionChange cancelled'),
  );

  void init({
    required SfuClient sfuClient,
    required String sessionId,
  }) {
    this.sfuClient = sfuClient;
    this.sessionId = sessionId;
    _hasSession = true;
  }

  /// Stops sending subscription changes to the SFU, for a call that is
  /// leaving: a change still waiting to be sent, and any later one, only
  /// updates what is recorded here.
  @internal
  void detachSession() {
    _hasSession = false;
  }

  Map<String, SfuSubscriptionDetails> getTrackSubscriptions({
    bool ignoreOverride = false,
  }) {
    final subscribtions = <String, SfuSubscriptionDetails>{};

    for (final entry in _currentTrackSubscriptionsSubject.value.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value.trackType == SfuTrackType.video && !ignoreOverride) {
        final enabled =
            incomingVideoSettings?.participants[key]?.enabled ??
            incomingVideoSettings?.enabled;

        final preferredResolution =
            incomingVideoSettings?.participants[key]?.preferredResolution ??
            incomingVideoSettings?.preferredResolution;

        if (enabled == null) {
          if (value.dimension != null) {
            subscribtions[key] = value;
          }
        } else if (enabled) {
          subscribtions[key] = value.copyWith(dimension: preferredResolution);
        }
      } else {
        subscribtions[key] = value;
      }
    }

    return subscribtions;
  }

  Future<Result<None>> setSubscriptions(
    List<SubscriptionChange> subscriptionChanges,
  ) async {
    _logger.d(
      () => '[setSubscriptions] subscriptionChanges: $subscriptionChanges',
    );

    // Disposed with the call.
    if (_currentTrackSubscriptionsSubject.isClosed) {
      return const Result.success(none);
    }

    final participants = stateManager.callState.callParticipants;
    final exclude = {SfuTrackType.video, SfuTrackType.screenShare};
    final subscriptions = <String, SfuSubscriptionDetails>{
      ...participants.getSubscriptions(exclude: exclude),
    };

    _logger.v(() => '[setSubscriptions] source: $subscriptions');

    for (final change in subscriptionChanges) {
      final changeSubscriptions = change.getSubscriptions();
      subscriptions.addAll(changeSubscriptions);
    }

    _logger.v(() => '[setSubscriptions] updated: $subscriptions');

    _currentTrackSubscriptionsSubject.add(subscriptions);

    // Without a session, or once the call leaves, nothing goes to the SFU.
    if (!_hasSession) return const Result.success(none);

    final result = await sfuClient.update(
      sessionId: sessionId,
      subscriptions: getTrackSubscriptions().values,
    );

    _logger.v(() => '[setSubscriptions] result: $result');
    return result;
  }

  Future<Result<None>> updateSubscription(
    SubscriptionChange subscriptionChange,
  ) async {
    _logger.d(
      () => '[updateSubscription] subscriptionChange: $subscriptionChange',
    );

    if (!_saBuffer.isClosed) {
      return _saBuffer.post(subscriptionChange);
    }

    //Ignore the subscription change if the buffer is closed
    return const Result.success(none);
  }

  Future<Result<None>> updateSubscriptions(
    List<SubscriptionChange> changes,
  ) async {
    _logger.d(() => '[updateSubscriptions] changes: $changes');

    final participants = stateManager.callState.callParticipants;
    final subscriptions = <String, SfuSubscriptionDetails>{
      ...participants.getSubscriptions(),
    };

    _logger.v(() => '[updateSubscriptions] source: $subscriptions');

    for (final change in changes) {
      if (change.subscribed) {
        subscriptions[change.trackId!] = change.toSubscription();
      } else if (!change.subscribed) {
        subscriptions.remove(change.trackId);
      }
    }

    _logger.v(() => '[updateSubscriptions] updated: $subscriptions');
    _currentTrackSubscriptionsSubject.add(subscriptions);

    final result = await applyTrackSubscriptions();

    _logger.v(() => '[updateSubscriptions] result: $result');
    return result;
  }

  Future<Result<None>> applyTrackSubscriptions() async {
    if (!_hasSession) return const Result.success(none);

    final result = await sfuClient.update(
      sessionId: sessionId,
      subscriptions: getTrackSubscriptions().values,
    );

    return result;
  }

  void setVideoTrackSubscriptionOverrides({
    required VideoTrackSubscriptionOverride? override,
    List<String>? sessionIds,
  }) {
    _logger.d(
      () =>
          '[setVideoTrackSubscriptionOverrides] sessionIds: $sessionIds, '
          'override: $override',
    );

    // Disposed with the call; nothing left to override.
    if (_videoTrackSubscriptionsOverrides.isClosed) return;

    if (sessionIds == null) {
      if (override == null) {
        return _videoTrackSubscriptionsOverrides.add(
          IncomingVideoSettings.default_(),
        );
      }

      return _videoTrackSubscriptionsOverrides.add(
        IncomingVideoSettings(
          enabled: override.enabled,
          preferredResolution: override.dimension,
          participants: {},
        ),
      );
    }

    return _videoTrackSubscriptionsOverrides.add(
      IncomingVideoSettings(
        enabled: _videoTrackSubscriptionsOverrides.value?.enabled,
        preferredResolution:
            _videoTrackSubscriptionsOverrides.value?.preferredResolution,
        participants: {
          ...(_videoTrackSubscriptionsOverrides.value?.participants ?? {})
            ..removeWhere(
              (key, _) => override == null && sessionIds.contains(key),
            ),
          if (override != null)
            ...sessionIds.asMap().map(
              (_, id) => MapEntry(
                id,
                (
                  enabled: override.enabled,
                  preferredResolution: override.dimension,
                ),
              ),
            ),
        },
      ),
    );
  }

  Future<void> dispose() async {
    _hasSession = false;
    await _saBuffer.cancel();
    await _currentTrackSubscriptionsSubject.close();
    await _videoTrackSubscriptionsOverrides.close();
  }
}

extension on SfuClient {
  Future<Result<None>> update({
    required String sessionId,
    required Iterable<SfuSubscriptionDetails> subscriptions,
  }) async {
    final result = await updateSubscriptions(
      sfu.UpdateSubscriptionsRequest(
        sessionId: sessionId,
        tracks: subscriptions.map(
          (it) => sfu.TrackSubscriptionDetails(
            userId: it.userId,
            sessionId: it.sessionId,
            trackType: it.trackType.toDTO(),
            dimension: it.dimension?.toDTO(),
          ),
        ),
      ),
    );

    return result.foldResult(
      failure: (it) => it,
      success: (it) {
        if (it.data.hasError()) {
          final error = it.data.error;
          return Result.failure('${error.code} - ${error.message}');
        }
        return const Result.success(none);
      },
    );
  }
}
