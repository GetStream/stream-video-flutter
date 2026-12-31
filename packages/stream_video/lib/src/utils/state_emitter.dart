import 'package:stream_core/stream_core.dart' show StateEmitter;

/// The 1.x name for listening to a [StateEmitter], which is now a stream
/// itself.
extension DeprecatedStateEmitterExtension<T> on StateEmitter<T> {
  /// This emitter, as a stream that starts with the current value.
  @Deprecated('Use the emitter itself: it is a stream.')
  Stream<T> get valueStream => this;
}
