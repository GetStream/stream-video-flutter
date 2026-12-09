import '../../platform/stream_video_platform.dart';
import '../logger_api.dart';

class ConsoleStreamLogger extends StreamLogger {
  const ConsoleStreamLogger();

  @override
  void log(
    Priority priority,
    String tag,
    MessageBuilder message, [
    Object? error,
    StackTrace? stk,
  ]) {
    final emoji = super.emoji(priority);
    final name = super.name(priority);
    StreamVideoPlatform.instance.printLine(
      '${DateTime.now()} $emoji ($name/$tag): ${message()}',
    );
  }
}
