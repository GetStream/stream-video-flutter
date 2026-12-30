# Third-party code

These files in `ios/` come from [flutter-webrtc](https://github.com/flutter-webrtc/flutter-webrtc), through Stream's fork [GetStream/webrtc-flutter](https://github.com/GetStream/webrtc-flutter). The fork's changes are under the same MIT licence.

- Upstream: https://github.com/flutter-webrtc/flutter-webrtc
- Baseline: flutter-webrtc v1.5.2, through GetStream/webrtc-flutter at `9b4f503` (stream_webrtc_flutter 4.0.0)
- Copied into this repository: 2026-10-22
- Copyright holder: (c) 2018 湖北捷智云技术有限公司
- Licence: MIT, see `LICENSE`

This is not a hermetic snapshot: the code keeps being modified in this repository, and those changes stay under the MIT licence.

Files that are not on this list are Stream code, under the licence in the package's root `LICENSE`.

## Files

- `.gitignore`
- `stream_webrtc_flutter/Package.swift`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/AudioManager.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/AudioProcessingAdapter.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/AudioUtils.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/Broadcast/FlutterBroadcastScreenCapturer.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/Broadcast/FlutterSocketConnection.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/Broadcast/FlutterSocketConnectionFrameReader.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/CameraUtils.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRPScreenRecorder.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCAudioSink.mm`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCDataChannel.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCDesktopCapturer.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCEncryptionManager.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCFrameCapturer.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCMediaRecorder.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCMediaStream.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCPeerConnection.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCVideoPlatformView.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCVideoPlatformViewController.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCVideoPlatformViewFactory.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterRTCVideoRenderer.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/FlutterWebRTCPlugin.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/LocalAudioTrack.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/LocalVideoTrack.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/NativePeerConnectionFactory.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/ProcessorProvider.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/VideoEffectProcessor.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/VideoProcessingAdapter.m`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/audio_sink_bridge.cpp`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/AudioManager.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/AudioProcessingAdapter.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/AudioUtils.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/Broadcast/FlutterBroadcastScreenCapturer.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/Broadcast/FlutterSocketConnection.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/Broadcast/FlutterSocketConnectionFrameReader.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/CameraUtils.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterDataPacketCryptor.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRPScreenRecorder.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCAudioSink-Interface.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCAudioSink.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCDataChannel.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCDesktopCapturer.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCEncryptionManager.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCFrameCapturer.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCMediaRecorder.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCMediaStream.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCPeerConnection.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCVideoPlatformView.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCVideoPlatformViewController.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCVideoPlatformViewFactory.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterRTCVideoRenderer.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/FlutterWebRTCPlugin.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/LocalAudioTrack.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/LocalTrack.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/LocalVideoTrack.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/NativePeerConnectionFactory.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/ProcessorProvider.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/RTCAudioSource+Private.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/VideoEffectProcessor.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/VideoFactoriesPrivate.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/VideoFrameProcessor.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/VideoProcessingAdapter.h`
- `stream_webrtc_flutter/Sources/stream_webrtc_flutter/include/stream_webrtc_flutter_audio_only/media_stream_interface.h`
