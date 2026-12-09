#import <StreamWebRTC/RTCMediaStream.h>
#import <StreamWebRTC/RTCVideoFrame.h>
#import <StreamWebRTC/RTCVideoRenderer.h>
#import <StreamWebRTC/RTCVideoTrack.h>
#import "FlutterWebRTCPlugin.h"

@interface FlutterRTCVideoRenderer
    : NSObject <FlutterTexture, RTCVideoRenderer, FlutterStreamHandler>

/**
 * Serial queue for the calls into WebRTC that renderers make: attaching to and
 * detaching from tracks, and reading a stream's tracks. Each of those waits for
 * a WebRTC thread, which can be busy for seconds while a call starts, so they
 * stay off the main thread, which also runs Dart.
 */
+ (nonnull dispatch_queue_t)trackQueue;

/**
 * The {@link RTCVideoTrack}, if any, which this instance renders. Main thread
 * only. Setting it returns at once: the renderer attaches to the new track on
 * `trackQueue`, and shows no frames until it has.
 */
@property(nonatomic, strong) RTCVideoTrack* videoTrack;

/**
 * Counts `videoRendererSetSrcObject` calls, so a track resolved on
 * `trackQueue` is only applied when no later call replaced it. Main thread only.
 */
@property(nonatomic) NSUInteger srcObjectRequest;
@property(nonatomic) int64_t textureId;
@property(nonatomic, weak) id<FlutterTextureRegistry> registry;
@property(nonatomic, strong) FlutterEventSink eventSink;

- (instancetype)initWithTextureRegistry:(id<FlutterTextureRegistry>)registry
                              messenger:(NSObject<FlutterBinaryMessenger>*)messenger;

- (void)dispose;

@end

@interface FlutterWebRTCPlugin (FlutterVideoRendererManager)

- (FlutterRTCVideoRenderer*)createWithTextureRegistry:(id<FlutterTextureRegistry>)registry
                                            messenger:(NSObject<FlutterBinaryMessenger>*)messenger;

- (void)rendererSetSrcObject:(FlutterRTCVideoRenderer*)renderer stream:(RTCVideoTrack*)videoTrack;

@end
