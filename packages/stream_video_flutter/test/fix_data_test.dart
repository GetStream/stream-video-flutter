import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

const _barrel = 'package:stream_video_flutter/stream_video_flutter.dart';

// `dart fix` reads the transforms of the packages a file imports directly, so
// a file that imports only this package never runs stream_video's transforms.
// Each one has to be repeated in this package's fix_data.yaml with the
// barrel's uri.
void main() {
  test('every stream_video transform is repeated with the barrel uri', () {
    // Tests run from the package root, next to stream_video in packages/.
    final coreTransforms = _transforms(
      File('../stream_video/lib/fix_data.yaml'),
    );
    final barrelTransforms = _transforms(
      File('lib/fix_data.yaml'),
    ).where((it) => _uris(it).contains(_barrel)).map(_key).toSet();

    final missing = [
      for (final transform in coreTransforms)
        if (!barrelTransforms.contains(_key(transform))) transform['title'],
    ];

    expect(
      missing,
      isEmpty,
      reason:
          'Add these to lib/fix_data.yaml with uris: ["$_barrel"], '
          'in the "stream_video migration (barrel)" region.',
    );
  });
}

List<YamlMap> _transforms(File file) {
  final document = loadYaml(file.readAsStringSync()) as YamlMap;
  return (document['transforms'] as YamlList).cast<YamlMap>();
}

List<Object?> _uris(YamlMap transform) =>
    (transform['element'] as YamlMap)['uris'] as YamlList;

// What a transform matches and what it does, without where it is declared.
String _key(YamlMap transform) {
  final element = Map.of(transform['element'] as YamlMap)..remove('uris');
  return '${_plain(element)} ${_plain(transform['changes'])}';
}

Object? _plain(Object? node) => switch (node) {
  Map() => {
    for (final key in node.keys.map((it) => '$it').toList()..sort())
      key: _plain(node[key]),
  },
  List() => node.map(_plain).toList(),
  _ => node,
};
