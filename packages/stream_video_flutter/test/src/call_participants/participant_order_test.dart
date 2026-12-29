import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/src/call_participants/participant_order.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

void main() {
  CallParticipantState participant(
    String userId, {
    ViewportVisibility visibility = ViewportVisibility.visible,
    bool speaking = false,
  }) => CallParticipantState(
    name: userId,
    userId: userId,
    sessionId: '$userId-session',
    custom: const {},
    roles: const [],
    trackIdPrefix: userId,
    isSpeaking: speaking,
    isDominantSpeaker: speaking,
    viewportVisibility: visibility,
  );

  List<String> ids(ParticipantOrder order) => [
    for (final it in order.participants) it.userId,
  ];

  final sort = CallParticipantSorts.regular.compare;

  test('keeps the previous order when participants arrive reordered', () {
    final order = ParticipantOrder()
      ..update([participant('a'), participant('b')], sort: sort)
      ..update([participant('c'), participant('b'), participant('a')]);

    expect(ids(order), ['a', 'b', 'c']);
  });

  test('keeps a speaker on screen where they are', () {
    final order = ParticipantOrder()
      ..update([participant('a'), participant('b')], sort: sort)
      ..update([
        participant('a'),
        participant('b', speaking: true),
      ], sort: sort);

    expect(ids(order), ['a', 'b']);
  });

  test('gives a speaker off screen the place of the last tile', () {
    const hidden = ViewportVisibility.hidden;
    final order = ParticipantOrder()
      ..update([
        participant('a'),
        participant('b'),
        participant('c', visibility: hidden),
      ], sort: sort)
      ..update([
        participant('a'),
        participant('b'),
        participant('c', visibility: hidden, speaking: true),
      ], sort: sort);

    expect(ids(order), ['a', 'c', 'b']);
  });

  test('takes who is on screen from their place with onScreen', () {
    final order = ParticipantOrder()
      ..update(
        [participant('a'), participant('b'), participant('c')],
        sort: sort,
        onScreen: 2,
      )
      ..update(
        [participant('a'), participant('b'), participant('c', speaking: true)],
        sort: sort,
        onScreen: 2,
      );

    expect(ids(order), ['a', 'c', 'b']);
  });

  test('fills the place of someone who left without reordering the rest', () {
    final order = ParticipantOrder()
      ..update(
        [participant('a'), participant('b'), participant('c')],
        sort: sort,
        onScreen: 2,
      )
      ..update([participant('b'), participant('c')], sort: sort, onScreen: 2);

    expect(ids(order), ['b', 'c']);
  });

  test('hands back the participants themselves with onScreen', () {
    final c = participant('c', speaking: true);
    final order = ParticipantOrder()
      ..update([participant('a'), c], sort: sort, onScreen: 1);

    expect(order.participants, contains(same(c)));
  });

  test('reports a change only when the instances or their order change', () {
    final a = participant('a');
    final b = participant('b');
    final order = ParticipantOrder();

    expect(order.update([a, b], sort: sort), isTrue);
    expect(order.update([a, b], sort: sort), isFalse);
    expect(order.update([a, participant('b')], sort: sort), isTrue);
  });

  test('starts again from the arrival order once cleared', () {
    final order = ParticipantOrder()
      ..update([participant('a'), participant('b')])
      ..clear()
      ..update([participant('b'), participant('a')]);

    expect(ids(order), ['b', 'a']);
  });
}
