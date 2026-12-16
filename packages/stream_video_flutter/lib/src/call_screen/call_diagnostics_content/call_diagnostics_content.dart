import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../stream_video_flutter.dart';

/// Represents the call stats UI mainly for the diagnostics purposes only.
class CallDiagnosticsContent extends StatefulWidget {
  /// Creates a new instance of [CallDiagnosticsContent].
  const CallDiagnosticsContent({
    super.key,
    required this.call,
    this.onClosePressed,
  });

  /// Represents a call.
  final Call call;

  /// The action to perform when the close button is pressed.
  final VoidCallback? onClosePressed;

  @override
  State<CallDiagnosticsContent> createState() => _CallDiagnosticsContentState();
}

class _CallDiagnosticsContentState extends State<CallDiagnosticsContent> {
  final _logger = taggedLogger(tag: 'SV:DiagnosticsView');

  /// Represents the publisher stats.
  PeerConnectionStatsBundle? _publisherStats;

  /// Represents the subscriber stats.
  PeerConnectionStatsBundle? _subscriberStats;

  /// Controls the subscription to the stats updates.
  StreamSubscription<
    ({
      PeerConnectionStatsBundle publisherStatsBundle,
      PeerConnectionStatsBundle subscriberStatsBundle,
    })
  >?
  _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.call.stats.listen((stats) {
      setState(() {
        _publisherStats = stats.publisherStatsBundle;
        _subscriberStats = stats.subscriberStatsBundle;
      });
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black45,
      child: Stack(
        children: [
          _CallStatsContent(
            publisherStats: _publisherStats,
            subscriberStats: _subscriberStats,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  context.streamIcons.delete,
                  color: Colors.white,
                ),
                onPressed: _onClearPressed,
              ),
              IconButton(
                icon: Icon(context.streamIcons.share, color: Colors.white),
                onPressed: _onSharePressed,
              ),
              const SizedBox(width: 24),
              IconButton(
                icon: Icon(context.streamIcons.xmark, color: Colors.white),
                onPressed: () => widget.onClosePressed?.call(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _onClearPressed() async {
    try {
      _logger.d(() => '[onClearPressed] no args');
      final fileLogger = StreamLog().find<FileStreamLogger>();
      _logger.d(() => '[onClearPressed] fileLogger: $fileLogger');
      await fileLogger?.clear();
      _logger.v(() => '[onClearPressed] completed');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text('LOGS CLEARED'),
          ),
        );
      }
    } catch (e, stk) {
      _logger.e(() => '[onClearPressed] failed: $e; $stk');
    }
  }

  Future<void> _onSharePressed() async {
    try {
      _logger.d(() => '[onSharePressed] no args');
      final fileLogger = StreamLog().find<FileStreamLogger>();
      _logger.d(() => '[onSharePressed] fileLogger: $fileLogger');
      final result = await fileLogger?.share();
      _logger.v(() => '[onSharePressed] result: $result');
    } catch (e, stk) {
      _logger.e(() => '[onSharePressed] failed: $e; $stk');
    }
  }
}

/// Represents the publisher/subscriber stats.
class _CallStatsContent extends StatelessWidget {
  const _CallStatsContent({
    required this.publisherStats,
    required this.subscriberStats,
  });

  /// Represents the publisher stats.
  final PeerConnectionStatsBundle? publisherStats;

  /// Represents the subscriber stats.
  final PeerConnectionStatsBundle? subscriberStats;

  @override
  Widget build(BuildContext context) {
    final pubRemote = publisherStats?.printable.remote ?? '';
    final pubLocal = publisherStats?.printable.local ?? '';
    final subRemote = subscriberStats?.printable.remote ?? '';
    final subLocal = subscriberStats?.printable.local ?? '';
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.topLeft,
            child: _PubSubContent(
              title: 'PUBLISHER',
              local: pubLocal,
              remote: pubRemote,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.topLeft,
            child: _PubSubContent(
              title: 'SUBSCRIBER',
              local: subLocal,
              remote: subRemote,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

/// Represents the publisher/subscriber stats.
class _PubSubContent extends StatelessWidget {
  const _PubSubContent({
    required this.title,
    required this.remote,
    required this.local,
  });

  final String title;
  final String remote;
  final String local;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.greenAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          local,
          style: const TextStyle(color: Colors.white),
        ),
        Text(
          remote,
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}
