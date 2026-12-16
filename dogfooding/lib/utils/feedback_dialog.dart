import 'dart:math';

import 'package:flutter_rating_stars/flutter_rating_stars.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import 'assets.dart';
import 'dialog_anchor.dart';

Future<void> showFeedbackDialog(
  BuildContext context, {
  required Call call,
}) async {
  return showDialog<void>(
    context: context,
    anchorPoint: trailingTopAnchor(context),
    builder: (BuildContext context) {
      final colorScheme = StreamTheme.of(context).colorScheme;
      final spacing = context.streamSpacing;
      return Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Material(
          type: MaterialType.transparency,
          child: Align(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Stack(
                children: [
                  Container(
                    padding: EdgeInsets.all(spacing.lg),
                    decoration: BoxDecoration(
                      color: colorScheme.backgroundElevation1,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _FeedbackRatingContent(call),
                  ),
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    child: StreamButton.icon(
                      style: .secondary,
                      type: .ghost,
                      icon: Icon(context.streamIcons.xmark),
                      onPressed: () => hideFeedbackDialog(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

void hideFeedbackDialog(BuildContext context) => context.pop();

class _FeedbackRatingContent extends StatefulWidget {
  const _FeedbackRatingContent(this.call);

  final Call call;

  @override
  State<_FeedbackRatingContent> createState() => __FeedbackRatingContentState();
}

class __FeedbackRatingContentState extends State<_FeedbackRatingContent> {
  int value = 0;
  TextEditingController textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final colorScheme = StreamTheme.of(context).colorScheme;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(streamVideoIconAsset, width: 250),
          const SizedBox(height: 16),
          Text(
            'We Value Your Feedback!',
            textAlign: TextAlign.center,
            style: StreamVideoTheme.of(context).textTheme.title1,
          ),
          const SizedBox(height: 4),
          Text(
            'Tell us about your video call experience',
            textAlign: TextAlign.center,
            style:
                StreamVideoTheme.of(
                  context,
                ).textTheme.footnote.apply(
                  color: colorScheme.textSecondary,
                ),
          ),
          const SizedBox(height: 32),
          RatingStars(
            value: value.toDouble(),
            onValueChanged: (v) {
              setState(() {
                value = max(min(v.round(), 5), 1);
              });
            },
            starBuilder: (index, color) =>
                Icon(Icons.star, size: 45, color: color),
            starSize: 45,
            starSpacing: 5,
            maxValueVisibility: false,
            valueLabelVisibility: false,
            animationDuration: const Duration(milliseconds: 1000),
            starColor: colorScheme.accentSuccess,
          ),
          const SizedBox(height: 16),
          StreamTextInput(
            controller: textController,
            hintText: 'Tell us more about your experience',
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              FocusManager.instance.primaryFocus?.unfocus();
            },
            maxLines: 3,
          ),
          const SizedBox(height: 32),
          StreamButton(
            iconLeft: const Icon(Icons.feedback),
            onPressed: value > 0
                ? () async {
                    final result = await widget.call.collectUserFeedback(
                      rating: value,
                      reason: textController.text,
                    );

                    result.fold(
                      onSuccess: (_) {
                        hideFeedbackDialog(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Thank you for your feedback!'),
                          ),
                        );
                      },
                      onFailure: (error, stackTrace) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to submit feedback: $error'),
                          ),
                        );
                      },
                    );
                  }
                : null,
            child: const Text('Submit Feedback'),
          ),
        ],
      ),
    );
  }
}
