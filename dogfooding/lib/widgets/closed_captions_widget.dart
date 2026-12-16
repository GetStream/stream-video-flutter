import 'package:material_ui/material_ui.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

class ClosedCaptionsWidget extends StatelessWidget {
  const ClosedCaptionsWidget({
    super.key,
    required this.call,
    this.maxCaptions = 2,
    this.height = 80,
  });

  final Call call;

  /// The maximum number of captions to show.
  final int? maxCaptions;

  /// The height of the captions widget.
  final double? height;

  static bool _isCaptioning(CallState state) => state.isCaptioning;

  @override
  Widget build(BuildContext context) {
    final colorScheme = StreamTheme.of(context).colorScheme;

    return PartialCallStateBuilder(
      call: call,
      selector: _isCaptioning,
      builder: (context, isCaptioning) => StreamBuilder(
        stream: call.closedCaptions,
        builder: (context, snapshot) {
          var closedCaptions = snapshot.data != null
              ? snapshot.data!.reversed.toList()
              : <StreamClosedCaption>[];

          if (maxCaptions != null && closedCaptions.length > maxCaptions!) {
            closedCaptions = closedCaptions.sublist(0, maxCaptions);
          }

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: isCaptioning ? height : 0,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            child: ListView.separated(
              reverse: true,
              shrinkWrap: true,
              itemCount: closedCaptions.length,
              itemBuilder: (context, index) {
                final caption = closedCaptions[index];
                return Opacity(
                  opacity: closedCaptions.length >= 3 && index >= 2 ? 0.4 : 1,
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${caption.user.name}: ',
                          style: TextStyle(
                            color: colorScheme.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                        TextSpan(
                          text: caption.text.trim(),
                          style: TextStyle(
                            fontSize: 16,
                            color: colorScheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) => const SizedBox(height: 8),
            ),
          );
        },
      ),
    );
  }
}
