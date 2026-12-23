#import "include/stream_webrtc_flutter_audio_only/FlutterRTCMediaStream.h"
#import <objc/runtime.h>
#import "AVKit/AVKit.h"
#if TARGET_OS_IPHONE
#import "include/stream_webrtc_flutter_audio_only/AudioUtils.h"
#endif
#import "include/stream_webrtc_flutter_audio_only/FlutterRTCPeerConnection.h"
#import "include/stream_webrtc_flutter_audio_only/LocalAudioTrack.h"
#import "include/stream_webrtc_flutter_audio_only/NativePeerConnectionFactory.h"
#if TARGET_OS_OSX
#import "include/stream_webrtc_flutter_audio_only/StreamMacAudioDevices.h"
#endif

@implementation RTCMediaStreamTrack (Flutter)

- (id)settings {
  return objc_getAssociatedObject(self, _cmd);
}

- (void)setSettings:(id)settings {
  objc_setAssociatedObject(self, @selector(settings), settings, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
@end

@implementation AVCaptureDevice (Flutter)

- (NSString*)positionString {
  switch (self.position) {
    case AVCaptureDevicePositionUnspecified:
      return @"unspecified";
    case AVCaptureDevicePositionBack:
      return @"back";
    case AVCaptureDevicePositionFront:
      return @"front";
  }
  return nil;
}

@end

@implementation FlutterWebRTCPlugin (RTCMediaStream)

/**
 * {@link https://www.w3.org/TR/mediacapture-streams/#navigatorusermediaerrorcallback}
 */
typedef void (^NavigatorUserMediaErrorCallback)(NSString* errorType, NSString* errorMessage);

/**
 * {@link https://www.w3.org/TR/mediacapture-streams/#navigatorusermediasuccesscallback}
 */
typedef void (^NavigatorUserMediaSuccessCallback)(RTCMediaStream* mediaStream);

- (NSDictionary*)defaultVideoConstraints {
  return @{@"minWidth" : @"1280", @"minHeight" : @"720", @"minFrameRate" : @"30"};
}

- (NSDictionary*)defaultAudioConstraints {
  return @{};
}

- (RTCMediaConstraints*)defaultMediaStreamConstraints {
  RTCMediaConstraints* constraints =
      [[RTCMediaConstraints alloc] initWithMandatoryConstraints:[self defaultVideoConstraints]
                                            optionalConstraints:nil];
  return constraints;
}

- (NSArray<AVCaptureDevice*>*)captureDevices {
  if (@available(iOS 13.0, macOS 10.15, macCatalyst 14.0, tvOS 17.0, *)) {
    NSArray<AVCaptureDeviceType>* deviceTypes = @[
#if TARGET_OS_IPHONE
      AVCaptureDeviceTypeBuiltInTripleCamera,
      AVCaptureDeviceTypeBuiltInDualCamera,
      AVCaptureDeviceTypeBuiltInDualWideCamera,
      AVCaptureDeviceTypeBuiltInWideAngleCamera,
      AVCaptureDeviceTypeBuiltInTelephotoCamera,
      AVCaptureDeviceTypeBuiltInUltraWideCamera,
#else
      AVCaptureDeviceTypeBuiltInWideAngleCamera,
#endif
    ];

#if TARGET_OS_OSX
    if (@available(macOS 13.0, *)) {
      deviceTypes = [deviceTypes arrayByAddingObject:AVCaptureDeviceTypeDeskViewCamera];
    }
#endif

    if (@available(iOS 17.0, macOS 14.0, tvOS 17.0, *)) {
      deviceTypes = [deviceTypes arrayByAddingObjectsFromArray:@[
        AVCaptureDeviceTypeContinuityCamera,
        AVCaptureDeviceTypeExternal,
      ]];
    }

    return [AVCaptureDeviceDiscoverySession
               discoverySessionWithDeviceTypes:deviceTypes
                                     mediaType:AVMediaTypeVideo
                                      position:AVCaptureDevicePositionUnspecified]
        .devices;
  }
  return @[];
}

/**
 * Initializes a new {@link RTCAudioTrack} which satisfies specific constraints,
 * adds it to a specific {@link RTCMediaStream}, and reports success to a
 * specific callback. Implements the audio-specific counterpart of the
 * {@code getUserMedia()} algorithm.
 *
 * @param constraints The {@code MediaStreamConstraints} which the new
 * {@code RTCAudioTrack} instance is to satisfy.
 * @param successCallback The {@link NavigatorUserMediaSuccessCallback} to which
 * success is to be reported.
 * @param errorCallback The {@link NavigatorUserMediaErrorCallback} to which
 * failure is to be reported.
 * @param mediaStream The {@link RTCMediaStream} which is being initialized as
 * part of the execution of the {@code getUserMedia()} algorithm, to which a
 * new {@code RTCAudioTrack} is to be added, and which is to be reported to
 * {@code successCallback} upon success.
 */
- (void)getUserAudio:(NSDictionary*)constraints
     successCallback:(NavigatorUserMediaSuccessCallback)successCallback
       errorCallback:(NavigatorUserMediaErrorCallback)errorCallback
         mediaStream:(RTCMediaStream*)mediaStream
           factoryId:(NSString*)factoryId {
  id audioConstraints = constraints[@"audio"];
  NSString* audioDeviceId = @"";
  RTCMediaConstraints* rtcConstraints;
  if ([audioConstraints isKindOfClass:[NSDictionary class]]) {
    // constraints.audio.deviceId
    NSString* deviceId = audioConstraints[@"deviceId"];

    if (deviceId) {
      audioDeviceId = deviceId;
    }

    rtcConstraints = [self parseMediaConstraints:audioConstraints];
    // constraints.audio.optional.sourceId
    id optionalConstraints = audioConstraints[@"optional"];
    if (optionalConstraints && [optionalConstraints isKindOfClass:[NSArray class]] && !deviceId) {
      NSArray* options = optionalConstraints;
      for (id item in options) {
        if ([item isKindOfClass:[NSDictionary class]]) {
          NSString* sourceId = ((NSDictionary*)item)[@"sourceId"];
          if (sourceId) {
            audioDeviceId = sourceId;
          }
        }
      }
    }
  } else {
    rtcConstraints = [self parseMediaConstraints:[self defaultAudioConstraints]];
  }

#if TARGET_OS_OSX
  if (audioDeviceId != nil) {
    [self selectAudioInput:audioDeviceId result:nil];
  }
#endif

  NSString* trackId = [[NSUUID UUID] UUIDString];
  NativePeerConnectionFactory* nf = [self resolveFactoryForId:factoryId];
  if (nf == nil || nf.factory == nil) {
    errorCallback(@"OverconstrainedError",
                  [NSString stringWithFormat:@"unknown factoryId %@", factoryId]);
    return;
  }
  RTCAudioSource* audioSource = [nf.factory audioSourceWithConstraints:rtcConstraints];
  RTCAudioTrack* audioTrack = [nf.factory audioTrackWithSource:audioSource trackId:trackId];
  LocalAudioTrack* localAudioTrack = [[LocalAudioTrack alloc] initWithTrack:audioTrack];

  audioTrack.settings = @{
    @"deviceId" : audioDeviceId,
    @"kind" : @"audioinput",
    @"autoGainControl" : @YES,
    @"echoCancellation" : @YES,
    @"noiseSuppression" : @YES,
    @"channelCount" : @1,
    @"latency" : @0,
  };

  [mediaStream addAudioTrack:audioTrack];

  [self.localTracks setObject:localAudioTrack forKey:trackId];

  if (nf.factoryId != nil) {
    self.trackFactoryId[trackId] = nf.factoryId;
    [nf.ownedTrackIds addObject:trackId];
  }

  [self ensureAudioSession];

  successCallback(mediaStream);
}

// TODO: Use RCTConvert for constraints ...
- (void)getUserMedia:(NSDictionary*)constraints
           factoryId:(NSString*)factoryId
              result:(FlutterResult)result {
  // Initialize RTCMediaStream with a unique label in order to allow multiple
  // RTCMediaStream instances initialized by multiple getUserMedia calls to be
  // added to 1 RTCPeerConnection instance. As suggested by
  // https://www.w3.org/TR/mediacapture-streams/#mediastream to be a good
  // practice, use a UUID (conforming to RFC4122).
  NSString* mediaStreamId = [[NSUUID UUID] UUIDString];
  NativePeerConnectionFactory* nf = [self resolveFactoryForId:factoryId];
  if (nf == nil || nf.factory == nil) {
    result([FlutterError
        errorWithCode:@"getUserMedia"
              message:[NSString stringWithFormat:@"unknown factoryId %@", factoryId]
              details:nil]);
    return;
  }
  RTCMediaStream* mediaStream = [nf.factory mediaStreamWithStreamId:mediaStreamId];

  [self getUserMedia:constraints
      factoryId:factoryId
      successCallback:^(RTCMediaStream* mediaStream) {
        NSString* mediaStreamId = mediaStream.streamId;

        NSMutableArray* audioTracks = [NSMutableArray array];
        NSMutableArray* videoTracks = [NSMutableArray array];

        for (RTCAudioTrack* track in mediaStream.audioTracks) {
          [audioTracks addObject:@{
            @"id" : track.trackId,
            @"kind" : track.kind,
            @"label" : track.trackId,
            @"enabled" : @(track.isEnabled),
            @"remote" : @(YES),
            @"readyState" : @"live",
            @"settings" : track.settings
          }];
        }


        self.localStreams[mediaStreamId] = mediaStream;
        [nf.ownedStreamIds addObject:mediaStreamId];
        result(@{
          @"streamId" : mediaStreamId,
          @"audioTracks" : audioTracks,
          @"videoTracks" : videoTracks
        });
      }
      errorCallback:^(NSString* errorType, NSString* errorMessage) {
        result([FlutterError errorWithCode:[NSString stringWithFormat:@"Error %@", errorType]
                                   message:errorMessage
                                   details:nil]);
      }
      mediaStream:mediaStream];
}

/**
 * Initializes a new {@link RTCAudioTrack} or a new {@link RTCVideoTrack} which
 * satisfies specific constraints and adds it to a specific
 * {@link RTCMediaStream} if the specified {@code mediaStream} contains no track
 * of the respective media type and the specified {@code constraints} specify
 * that a track of the respective media type is required; otherwise, reports
 * success for the specified {@code mediaStream} to a specific
 * {@link NavigatorUserMediaSuccessCallback}. In other words, implements a media
 * type-specific iteration of or successfully concludes the
 * {@code getUserMedia()} algorithm. The method will be recursively invoked to
 * conclude the whole {@code getUserMedia()} algorithm either with (successful)
 * satisfaction of the specified {@code constraints} or with failure.
 *
 * @param constraints The {@code MediaStreamConstraints} which specifies the
 * requested media types and which the new {@code RTCAudioTrack} or
 * {@code RTCVideoTrack} instance is to satisfy.
 * @param successCallback The {@link NavigatorUserMediaSuccessCallback} to which
 * success is to be reported.
 * @param errorCallback The {@link NavigatorUserMediaErrorCallback} to which
 * failure is to be reported.
 * @param mediaStream The {@link RTCMediaStream} which is being initialized as
 * part of the execution of the {@code getUserMedia()} algorithm.
 */
- (void)getUserMedia:(NSDictionary*)constraints
           factoryId:(NSString*)factoryId
     successCallback:(NavigatorUserMediaSuccessCallback)successCallback
       errorCallback:(NavigatorUserMediaErrorCallback)errorCallback
         mediaStream:(RTCMediaStream*)mediaStream {
  // If mediaStream contains no audioTracks and the constraints request such a
  // track, then run an iteration of the getUserMedia() algorithm to obtain
  // local audio content.
  if (mediaStream.audioTracks.count == 0) {
    // constraints.audio
    id audioConstraints = constraints[@"audio"];
    BOOL constraintsIsDictionary = [audioConstraints isKindOfClass:[NSDictionary class]];
    if (audioConstraints && (constraintsIsDictionary || [audioConstraints boolValue])) {
      [self requestAccessForMediaType:AVMediaTypeAudio
                          constraints:constraints
                      successCallback:successCallback
                        errorCallback:errorCallback
                          mediaStream:mediaStream
                            factoryId:factoryId];
      return;
    }
  }

  // The audio-only WebRTC has no video, so the whole request fails.
  id videoConstraints = constraints[@"video"];
  if (videoConstraints != nil && ![videoConstraints isEqual:@NO]) {
    errorCallback(@"NotSupportedError", @"Video is not supported in the audio-only build");
    return;
  }

  // There are audioTracks and/or videoTracks in mediaStream as requested by
  // constraints so the getUserMedia() is to conclude with success.
  successCallback(mediaStream);
}

- (int)getConstrainInt:(NSDictionary*)constraints forKey:(NSString*)key {
  if (![constraints isKindOfClass:[NSDictionary class]]) {
    return 0;
  }

  id constraint = constraints[key];
  if ([constraint isKindOfClass:[NSNumber class]]) {
    return [constraint intValue];
  } else if ([constraint isKindOfClass:[NSString class]]) {
    int possibleValue = [constraint intValue];
    if (possibleValue != 0) {
      return possibleValue;
    }
  } else if ([constraint isKindOfClass:[NSDictionary class]]) {
    id idealConstraint = constraint[@"ideal"];
    if ([idealConstraint isKindOfClass:[NSString class]]) {
      int possibleValue = [idealConstraint intValue];
      if (possibleValue != 0) {
        return possibleValue;
      }
    }
  }

  return 0;
}

- (RTCMediaStreamTrack*)cloneTrack:(nonnull NSString*)trackId {
  NSString* newTrackId = [[NSUUID UUID] UUIDString];

  RTCMediaStreamTrack* originalTrack = [self trackForId:trackId peerConnectionId:nil];

  // Resolve the same factory the original track was made with so the clone
  // shares the underlying source's factory affinity.
  NSString* sourceFactoryId = self.trackFactoryId[trackId];
  NativePeerConnectionFactory* nf = [self resolveFactoryForId:sourceFactoryId];
  if (nf == nil || nf.factory == nil) {
    NSLog(@"[cloneTrack] no factory for trackId %@; refusing to clone", trackId);
    return nil;
  }

  if (originalTrack != nil && [originalTrack.kind isEqualToString:@"audio"]) {
    RTCAudioTrack* originalAudioTrack = (RTCAudioTrack*)originalTrack;
    RTCAudioSource* originalAudioSource = originalAudioTrack.source;

    RTCAudioTrack* audioTrack = [nf.factory audioTrackWithSource:originalAudioSource
                                                         trackId:newTrackId];
    LocalAudioTrack* localAudioTrack = [[LocalAudioTrack alloc] initWithTrack:audioTrack];

    audioTrack.settings = originalAudioTrack.settings;
    [self.localTracks setObject:localAudioTrack forKey:newTrackId];
    if (nf.factoryId != nil) {
      self.trackFactoryId[newTrackId] = nf.factoryId;
      [nf.ownedTrackIds addObject:newTrackId];
    }

    for (NSString* streamId in self.localStreams) {
      RTCMediaStream* stream = [self.localStreams objectForKey:streamId];
      for (RTCAudioTrack* track in stream.audioTracks) {
        if ([trackId isEqualToString:track.trackId]) {
          [stream addAudioTrack:audioTrack];
        }
      }
    }

    return audioTrack;
  }

  return originalTrack;
}


- (void)mediaStreamRelease:(RTCMediaStream*)stream {
  if (stream) {
    for (RTCAudioTrack* track in stream.audioTracks) {
      [self.localTracks removeObjectForKey:track.trackId];
    }
    [self.localStreams removeObjectForKey:stream.streamId];
  }
}

/**
 * Obtains local media content of a specific type. Requests access for the
 * specified {@code mediaType} if necessary. In other words, implements a media
 * type-specific iteration of the {@code getUserMedia()} algorithm.
 *
 * @param mediaType Either {@link AVMediaTypAudio} or {@link AVMediaTypeVideo}
 * which specifies the type of the local media content to obtain.
 * @param constraints The {@code MediaStreamConstraints} which are to be
 * satisfied by the obtained local media content.
 * @param successCallback The {@link NavigatorUserMediaSuccessCallback} to which
 * success is to be reported.
 * @param errorCallback The {@link NavigatorUserMediaErrorCallback} to which
 * failure is to be reported.
 * @param mediaStream The {@link RTCMediaStream} which is to collect the
 * obtained local media content of the specified {@code mediaType}.
 */
- (void)requestAccessForMediaType:(NSString*)mediaType
                      constraints:(NSDictionary*)constraints
                  successCallback:(NavigatorUserMediaSuccessCallback)successCallback
                    errorCallback:(NavigatorUserMediaErrorCallback)errorCallback
                      mediaStream:(RTCMediaStream*)mediaStream
                        factoryId:(NSString*)factoryId {
  // According to step 6.2.1 of the getUserMedia() algorithm, if there is no
  // source, fail "with a new DOMException object whose name attribute has the
  // value NotFoundError."
  // XXX The following approach does not work for audio in Simulator. That is
  // because audio capture is done using AVAudioSession which does not use
  // AVCaptureDevice there. Anyway, Simulator will not (visually) request access
  // for audio.
  if (mediaType == AVMediaTypeVideo && [self captureDevices].count == 0) {
    // Since successCallback and errorCallback are asynchronously invoked
    // elsewhere, make sure that the invocation here is consistent.
    dispatch_async(dispatch_get_main_queue(), ^{
      errorCallback(@"DOMException", @"NotFoundError");
    });
    return;
  }

#if TARGET_OS_OSX
  if (@available(macOS 10.14, *)) {
#endif
    [AVCaptureDevice requestAccessForMediaType:mediaType
                             completionHandler:^(BOOL granted) {
                               dispatch_async(dispatch_get_main_queue(), ^{
                                 if (granted) {
                                   NavigatorUserMediaSuccessCallback scb =
                                       ^(RTCMediaStream* mediaStream) {
                                         [self getUserMedia:constraints
                                                   factoryId:factoryId
                                             successCallback:successCallback
                                               errorCallback:errorCallback
                                                 mediaStream:mediaStream];
                                       };

                                   if (mediaType == AVMediaTypeAudio) {
                                     [self getUserAudio:constraints
                                         successCallback:scb
                                           errorCallback:errorCallback
                                             mediaStream:mediaStream
                                               factoryId:factoryId];
                                   }
                                 } else {
                                   // According to step 10 Permission Failure of the getUserMedia()
                                   // algorithm, if the user has denied permission, fail "with a new
                                   // DOMException object whose name attribute has the value
                                   // NotAllowedError."
                                   errorCallback(@"DOMException", @"NotAllowedError");
                                 }
                               });
                             }];
#if TARGET_OS_OSX
  } else {
    // Fallback on earlier versions
    NavigatorUserMediaSuccessCallback scb = ^(RTCMediaStream* mediaStream) {
      [self getUserMedia:constraints
                factoryId:factoryId
          successCallback:successCallback
            errorCallback:errorCallback
              mediaStream:mediaStream];
    };
    if (mediaType == AVMediaTypeAudio) {
      [self getUserAudio:constraints
          successCallback:scb
            errorCallback:errorCallback
              mediaStream:mediaStream
                factoryId:factoryId];
    }
  }
#endif
}

- (void)createLocalMediaStream:(NSString*)factoryId result:(FlutterResult)result {
  NSString* mediaStreamId = [[NSUUID UUID] UUIDString];
  NativePeerConnectionFactory* nf = [self resolveFactoryForId:factoryId];
  if (nf == nil || nf.factory == nil) {
    result([FlutterError
        errorWithCode:@"createLocalMediaStream"
              message:[NSString stringWithFormat:@"unknown factoryId %@", factoryId]
              details:nil]);
    return;
  }
  RTCMediaStream* mediaStream = [nf.factory mediaStreamWithStreamId:mediaStreamId];

  self.localStreams[mediaStreamId] = mediaStream;
  [nf.ownedStreamIds addObject:mediaStreamId];
  result(@{@"streamId" : [mediaStream streamId]});
}

- (void)getSources:(FlutterResult)result {
  // Enumeration calls into the media daemons (the capture device discovery
  // session, `availableInputs`, Core Audio device properties) and can take
  // hundreds of milliseconds, notably while the audio route settles after the
  // app returns from background. The platform main thread also runs the Dart UI
  // isolate, so build the list on the device-enumeration queue and reply on
  // main.
  dispatch_async(self.deviceEnumerationQueue, ^{
    NSMutableArray* sources = [NSMutableArray array];
#if TARGET_OS_IPHONE
    [sources addObjectsFromArray:[self audioSessionSources]];
#endif
#if TARGET_OS_OSX
    for (NSDictionary* d in [StreamMacAudioDevices inputDevices]) {
      [sources addObject:@{
        @"deviceId" : d[@"deviceId"],
        @"label" : d[@"label"],
        @"kind" : @"audioinput",
      }];
    }
    for (NSDictionary* d in [StreamMacAudioDevices outputDevices]) {
      [sources addObject:@{
        @"deviceId" : d[@"deviceId"],
        @"label" : d[@"label"],
        @"kind" : @"audiooutput",
      }];
    }
#endif
    dispatch_async(dispatch_get_main_queue(), ^{
      result(@{@"sources" : sources});
    });
  });
}

#if TARGET_OS_IPHONE
- (NSArray<NSDictionary*>*)audioSessionSources {
  NSMutableArray<NSDictionary*>* sources = [NSMutableArray array];
  RTCAudioSession* session = [RTCAudioSession sharedInstance];
  for (AVAudioSessionPortDescription* port in session.session.availableInputs) {
    [sources addObject:@{
      @"deviceId" : port.UID,
      @"label" : port.portName,
      @"groupId" : port.portType,
      @"kind" : @"audioinput",
    }];
  }

  // Read the route once: each `currentRoute` read is a fresh query and the
  // route can change between two of them.
  NSArray<AVAudioSessionPortDescription*>* outputs = session.currentRoute.outputs;
  for (AVAudioSessionPortDescription* port in outputs) {
    if (outputs.count == 1 && ![port.UID isEqualToString:@"Speaker"]) {
      [sources addObject:@{
        @"deviceId" : @"Speaker",
        @"label" : @"Speaker",
        @"groupId" : @"Speaker",
        @"kind" : @"audiooutput",
      }];
    }
    [sources addObject:@{
      @"deviceId" : port.UID,
      @"label" : port.portName,
      @"groupId" : port.portType,
      @"kind" : @"audiooutput",
    }];
  }
  return sources;
}
#endif

- (void)selectAudioInput:(NSString*)deviceId result:(FlutterResult)result {
#if TARGET_OS_OSX
  if (![StreamMacAudioDevices deviceIdExists:deviceId asInput:YES]) {
    if (result)
      result([FlutterError errorWithCode:@"selectAudioInputFailed"
                                 message:@"Error: deviceId not found!"
                                 details:@{@"deviceId" : deviceId ?: [NSNull null]}]);
    return;
  }

  __block BOOL applied = NO;
  @synchronized(self) {
    for (NSString* fid in self.factories.allKeys) {
      RTCAudioDeviceModule* adm = self.factories[fid].audioDeviceModule;
      if (adm == nil) continue;
      for (RTCIODevice* device in [adm inputDevices]) {
        if ([deviceId isEqualToString:device.deviceId]) {
          [adm setInputDevice:device];
          applied = YES;
          break;
        }
      }
    }
  }
  if (result)
    result(applied
               ? nil
               : [FlutterError errorWithCode:@"selectAudioInputFailed"
                                     message:@"No active per-call factory; "
                                             @"join a call before selecting audio input."
                                     details:@{@"deviceId" : deviceId}]);
  return;
#endif
#if TARGET_OS_IPHONE
  RTCAudioSession* session = [RTCAudioSession sharedInstance];
  for (AVAudioSessionPortDescription* port in session.session.availableInputs) {
    if ([port.UID isEqualToString:deviceId]) {
      if (self.preferredInput != port.portType) {
        self.preferredInput = port.portType;
        [AudioUtils selectAudioInput:self.preferredInput];
      }
      break;
    }
  }
  if (result)
    result(nil);
  return;
#endif
  if (result)
    result([FlutterError errorWithCode:@"selectAudioInputFailed"
                               message:[NSString stringWithFormat:@"Error: deviceId not found!"]
                               details:nil]);
}

- (void)selectAudioOutput:(NSString*)deviceId result:(FlutterResult)result {
#if TARGET_OS_OSX
  if (![StreamMacAudioDevices deviceIdExists:deviceId asInput:NO]) {
    result([FlutterError errorWithCode:@"selectAudioOutputFailed"
                               message:@"Error: deviceId not found!"
                               details:@{@"deviceId" : deviceId ?: [NSNull null]}]);
    return;
  }

  __block BOOL applied = NO;
  @synchronized(self) {
    for (NSString* fid in self.factories.allKeys) {
      RTCAudioDeviceModule* adm = self.factories[fid].audioDeviceModule;
      if (adm == nil) continue;
      for (RTCIODevice* device in [adm outputDevices]) {
        if ([deviceId isEqualToString:device.deviceId]) {
          [adm setOutputDevice:device];
          applied = YES;
          break;
        }
      }
    }
  }
  result(applied
             ? nil
             : [FlutterError errorWithCode:@"selectAudioOutputFailed"
                                   message:@"No active per-call factory; "
                                           @"join a call before selecting audio output."
                                   details:@{@"deviceId" : deviceId}]);
  return;
#endif
#if TARGET_OS_IPHONE
  RTCAudioSession* session = [RTCAudioSession sharedInstance];
  NSError* setCategoryError = nil;

  if ([deviceId isEqualToString:@"Speaker"]) {
    [session.session overrideOutputAudioPort:kAudioSessionOverrideAudioRoute_Speaker
                                       error:&setCategoryError];
  } else {
    [session.session overrideOutputAudioPort:kAudioSessionOverrideAudioRoute_None
                                       error:&setCategoryError];
  }

  if (setCategoryError == nil) {
    result(nil);
    return;
  }

  result([FlutterError
      errorWithCode:@"selectAudioOutputFailed"
            message:[NSString
                        stringWithFormat:@"Error: %@", [setCategoryError localizedFailureReason]]
            details:nil]);
  return;
#endif
  result([FlutterError errorWithCode:@"selectAudioOutputFailed"
                             message:[NSString stringWithFormat:@"Error: deviceId not found!"]
                             details:nil]);
}

- (void)triggeriOSAudioRouteSelectionUI:(FlutterResult)result {
#if TARGET_OS_IPHONE
  if (@available(iOS 11.0, *)) {
    AVRoutePickerView* routePicker = [[AVRoutePickerView alloc] init];
    routePicker.frame = CGRectMake(0, 0, 44, 44);

    // Add the route picker to a temporary window to ensure it's in the view hierarchy
    UIWindow* window = [[UIApplication sharedApplication] keyWindow];
    if (!window) {
      // Fallback for iOS 13+ where keyWindow is deprecated
      for (UIWindowScene* windowScene in [UIApplication sharedApplication].connectedScenes) {
        if (windowScene.activationState == UISceneActivationStateForegroundActive) {
          window = windowScene.windows.firstObject;
          break;
        }
      }
    }

    if (window) {
      [window addSubview:routePicker];

      // Trigger the route picker programmatically
      for (UIView* view in routePicker.subviews) {
        if ([view isKindOfClass:[UIButton class]]) {
          UIButton* button = (UIButton*)view;
          [button sendActionsForControlEvents:UIControlEventTouchUpInside];
          break;  // Only trigger the first button found
        }
      }

      // Remove the route picker after a short delay
      dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)),
                     dispatch_get_main_queue(), ^{
                       [routePicker removeFromSuperview];
                     });

      result(nil);
    } else {
      result([FlutterError errorWithCode:@"NoWindowError"
                                 message:@"Could not find a window to present the route picker"
                                 details:nil]);
    }
  } else {
    result([FlutterError errorWithCode:@"UnsupportedVersionError"
                               message:@"AVRoutePickerView is only available on iOS 11.0 or later"
                               details:nil]);
  }
#else
  // macOS doesn't support iOS audio route selection UI
  result([FlutterError errorWithCode:@"UnsupportedPlatformError"
                             message:@"triggeriOSAudioRouteSelectionUI is only supported on iOS"
                             details:nil]);
#endif
}

- (void)mediaStreamTrackRelease:(RTCMediaStream*)mediaStream track:(RTCMediaStreamTrack*)track {
  // what's different to mediaStreamTrackStop? only call mediaStream explicitly?
  if (mediaStream && track) {
    track.isEnabled = NO;
    // FIXME this is called when track is removed from the MediaStream,
    // but it doesn't mean it can not be added back using MediaStream.addTrack
    // TODO: [self.localTracks removeObjectForKey:trackID];
    if ([track.kind isEqualToString:@"audio"]) {
      [mediaStream removeAudioTrack:(RTCAudioTrack*)track];
    }
  }
}


- (void)mediaStreamTrackStop:(RTCMediaStreamTrack*)track {
  if (track) {
    track.isEnabled = NO;
    [self.localTracks removeObjectForKey:track.trackId];
  }
}


@end
