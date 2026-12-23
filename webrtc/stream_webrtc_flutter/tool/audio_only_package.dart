// Generates ../stream_webrtc_flutter_audio_only, the audio-only build of this
// plugin, from this package's sources.
//
// The two packages differ in the WebRTC binary they link and in what that
// binary leaves out: video, screen share, data channels and encryption. Those
// parts sit behind `#if !STREAM_AUDIO_ONLY` in the Objective-C sources and
// `BuildConfig.STREAM_AUDIO_ONLY` in the Java ones, both off in this package.
// A flag alone can't make the second package, because Flutter and SPM find a
// plugin by its name: the package, its folder, its target and its headers have
// to be named the same.
//
// The generated package is committed, so it can be used as a git dependency.
// Its example/ is written by hand, and kept.
//
// Usage, from this package's root:
//   dart tool/audio_only_package.dart

import 'dart:io';

const source = 'stream_webrtc_flutter';
const target = 'stream_webrtc_flutter_audio_only';
const targetRoot = '../$target';

/// The version of the audio-only WebRTC binaries, on Android and iOS.
const webRtcVersion = '156.0.10';

/// What is copied, as paths relative to the package root.
const copied = [
  'LICENSE',
  'LICENSE-MIT',
  'NOTICE',
  'THIRD_PARTY.md',
  'analysis_options.yaml',
  'android',
  'ios',
  'lib',
];

/// What the audio-only package leaves out: Objective-C sources, with their
/// headers, that only serve what the audio-only WebRTC doesn't have.
final _left = RegExp(
  r'(Broadcast/|CameraUtils\.|FlutterRPScreenRecorder\.|FlutterDataPacketCryptor\.'
  r'|FlutterRTCAudioSink|audio_sink_bridge\.|media_stream_interface\.|RTCAudioSource\+Private\.'
  r'|FlutterRTCDataChannel\.|FlutterRTCDesktopCapturer\.|FlutterRTCEncryptionManager\.'
  r'|FlutterRTCFrameCapturer\.|FlutterRTCMediaRecorder\.|FlutterRTCVideo|LocalVideoTrack\.'
  r'|ProcessorProvider\.|VideoEffectProcessor\.|VideoFactoriesPrivate\.|VideoFrameProcessor\.'
  r'|VideoProcessingAdapter\.)[^/]*$',
);

void main() {
  final root = File.fromUri(Platform.script).parent.parent;
  Directory.current = root;

  final out = Directory(targetRoot);
  if (out.existsSync()) {
    for (final entry in out.listSync()) {
      // The example is the one part written by hand.
      if (entry.path == '$targetRoot/example') continue;
      entry.deleteSync(recursive: true);
    }
  }

  final tracked = _git([
    'ls-files',
    '--cached',
    '--others',
    '--exclude-standard',
    '--',
    ...copied,
  ]);
  for (final path in tracked) {
    if (path.startsWith('android/src/test/')) continue;
    if (path.startsWith('ios/') && _isLeftOut(path)) continue;
    // Moved, but not committed yet.
    if (!File(path).existsSync()) continue;
    _write(_renamed(path), _transform(path, File(path).readAsStringSync()));
  }

  for (final MapEntry(:key, :value) in {
    'pubspec.yaml': 'pubspec.yaml',
    'README.md': 'README.md',
    'audio_only_registrant.dart.template':
        'lib/src/native/audio_only_registrant.dart',
    'audio_only_webrtc_engine.dart.template':
        'lib/src/native/audio_only_webrtc_engine.dart',
  }.entries) {
    _write(value, File('tool/audio_only/$key').readAsStringSync());
  }
}

bool _isLeftOut(String path) {
  final broadcast = path.contains('/Broadcast/');
  return broadcast || _left.hasMatch(path);
}

String _renamed(String path) => path.replaceAll(source, target);

String _transform(String path, String content) {
  switch (path) {
    case 'android/build.gradle':
      return _replace(content, {
        RegExp('stream-video-webrtc-android-repackaged:[0-9.]+'):
            'stream-video-webrtc-android-audioonly-repackaged:$webRtcVersion',
        "'STREAM_AUDIO_ONLY', 'false'": "'STREAM_AUDIO_ONLY', 'true'",
        RegExp(r' *// true in stream_webrtc_flutter_audio_only.*\n.*\n'): '',
      });
    case 'ios/$source/Package.swift':
      return _replace(content, {
        source: target,
        'stream-webrtc-flutter': 'stream-webrtc-flutter-audio-only',
        RegExp('exact: "[0-9.]+"'): 'exact: "$webRtcVersion"',
        '"StreamWebRTC"': '"StreamWebRTCAudioOnly"',
        'resources: []':
            'resources: [],\n'
            '            cSettings: [\n'
            '                .define("STREAM_AUDIO_ONLY", to: "1")\n'
            '            ]',
      });
    case 'lib/$source.dart':
      return _replace(content, {
        'library $source;': 'library $target;',
        "export 'src/native/ios_broadcast_picker.dart'":
            "export 'src/native/audio_only_webrtc_engine.dart';\n"
            "export 'src/native/ios_broadcast_picker.dart'",
        RegExp("(android|ios)WebRTCVersion = '[0-9.]+'"): (Match m) =>
            "${m[1]}WebRTCVersion = '$webRtcVersion'",
      });
  }

  if (path.startsWith('ios/') || path.endsWith('.dart')) {
    return _withoutVideo(content)
        .replaceAll(
          'StreamWebRTC/StreamWebRTC.h',
          'StreamWebRTCAudioOnly/StreamWebRTCAudioOnly.h',
        )
        .replaceAll('StreamWebRTC/', 'StreamWebRTCAudioOnly/')
        .replaceAll('include/$source/', 'include/$target/')
        .replaceAll("$source.dart'", "$target.dart'");
  }
  return content;
}

/// [content] with its `#if !STREAM_AUDIO_ONLY` blocks taken out, keeping what
/// is in their `#else`.
///
/// The headers can't be left to the preprocessor: an app imports them too, and
/// doesn't define `STREAM_AUDIO_ONLY`.
String _withoutVideo(String content) {
  final kept = <String>[];
  // The nested `#if`s of the video block being read, or 0 outside of one.
  var depth = 0;
  var inElse = false;
  for (final line in content.split('\n')) {
    if (depth == 0) {
      if (line.trim() == '#if !STREAM_AUDIO_ONLY') {
        depth = 1;
        inElse = false;
      } else {
        kept.add(line);
      }
      continue;
    }
    if (line.startsWith('#if')) depth++;
    if (line.startsWith('#endif')) depth--;
    if (depth == 0) continue;
    if (depth == 1 && line.startsWith('#else')) {
      inElse = true;
    } else if (inElse) {
      kept.add(line);
    }
  }
  if (depth != 0) throw StateError('An #if !STREAM_AUDIO_ONLY has no #endif');
  return kept.join('\n');
}

/// Applies every replacement of [edits] to [content], and fails when one no
/// longer matches, so a change of the source can't be missed silently.
String _replace(String content, Map<Pattern, Object> edits) {
  var result = content;
  edits.forEach((from, to) {
    if (!result.contains(from)) {
      throw StateError(
        'Nothing matches $from, update tool/audio_only_package.dart',
      );
    }
    result = to is String
        ? result.replaceAll(from, to)
        : result.replaceAllMapped(from, to as String Function(Match));
  });
  return result;
}

void _write(String path, String content) {
  File('$targetRoot/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(content);
}

List<String> _git(List<String> arguments) {
  final result = Process.runSync('git', arguments);
  if (result.exitCode != 0) throw StateError('git failed: ${result.stderr}');
  return (result.stdout as String).trim().split('\n');
}
