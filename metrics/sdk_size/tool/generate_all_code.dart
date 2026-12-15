// Writes the `stream_video_flutter_all` variant: an app that keeps all of the
// Dart code `package:stream_video_flutter` exports, so its size is an upper
// bound of what the SDK adds.
//
// Usage, from the repository root:
//
//   dart run metrics/sdk_size/tool/generate_all_code.dart
//
// measure.dart runs it before it builds the variant, so the build always
// covers the current API.
//
// The app tears off every public constructor, static member and top-level
// function, and reads every public instance member by name from a `dynamic`
// value. Tree shaking cannot prove any of them unused, so it keeps them all.
// The SDK is imported as `sv`, because some of its names clash with Flutter's.
import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';

const _library = 'package:stream_video_flutter/stream_video_flutter.dart';

/// Only declarations from these packages are kept: the SDK, its own
/// dependencies such as `stream_core`, and Stream's webrtc packages.
const _packagePrefix = 'package:stream_';

/// Members every object has. Reading them keeps nothing extra.
const _objectMembers = {
  'hashCode',
  'runtimeType',
  'toString',
  'noSuchMethod',
  '==',
};

const _binaryOperators = {
  '+', '-', '*', '/', '%', '~/', //
  '<', '>', '<=', '>=', '&', '|', '^', '<<', '>>', '>>>',
};

final _root = File.fromUri(Platform.script).parent.parent.parent.parent;
final _output = File(
  '${_root.path}/metrics/sdk_size/variants/stream_video_flutter_all/main.dart',
);

Future<void> main() async {
  final package = '${_root.path}/packages/stream_video_flutter';
  final collection = AnalysisContextCollection(includedPaths: [package]);
  final session = collection.contextFor(package).currentSession;
  final result = await session.getLibraryByUri(_library);
  if (result is! LibraryElementResult) {
    stderr.writeln('Could not resolve $_library: $result');
    exit(1);
  }

  final exported =
      result.element.exportNamespace.definedNames2.values
          .where(
            (it) =>
                it.library?.uri.toString().startsWith(_packagePrefix) ?? false,
          )
          .toList()
        ..sort((a, b) => a.name!.compareTo(b.name!));

  final roots = <String>{};
  final getters = <String>{};
  final setters = <String>{};
  final operators = <String>{};
  final extensionMembers = <String>{};

  void addInstanceMembers(InstanceElement element) {
    for (final getter in element.getters) {
      if (_keeps(getter) && !getter.isStatic) getters.add(getter.name!);
    }
    for (final setter in element.setters) {
      if (_keeps(setter) && !setter.isStatic) setters.add(setter.name!);
    }
    for (final method in element.methods) {
      if (method.isStatic) continue;
      final name = method.name!;
      if (method.isOperator) {
        operators.add(name);
      } else if (_keeps(method)) {
        getters.add(name);
      }
    }
  }

  void addStaticMembers(InstanceElement element, String prefix) {
    for (final member in [
      ...element.getters,
      ...element.methods,
    ].where((it) => it.isStatic && _keeps(it))) {
      roots.add('$prefix.${member.name}');
    }
  }

  for (final element in exported) {
    final name = element.name!;
    switch (element) {
      case TopLevelFunctionElement():
        roots.add(name);
      case TopLevelVariableElement():
      case GetterElement():
        roots.add(name);
      case EnumElement():
        roots.add('$name.values');
        addStaticMembers(element, name);
        addInstanceMembers(element);
      case InterfaceElement():
        final constructable =
            element is ClassElement && !element.isAbstract && !element.isSealed;
        for (final constructor in element.constructors) {
          if (!_keeps(constructor)) continue;
          if (!constructable && !constructor.isFactory) continue;
          final constructorName = constructor.name;
          roots.add(
            constructorName == null || constructorName == 'new'
                ? '$name.new'
                : '$name.$constructorName',
          );
        }
        addStaticMembers(element, name);
        for (final type in [element.thisType, ...element.allSupertypes]) {
          if (type.element.library.uri.toString().startsWith(_packagePrefix)) {
            addInstanceMembers(type.element);
          }
        }
      case ExtensionElement():
        addStaticMembers(element, name);
        final typeArguments = element.typeParameters.isEmpty
            ? ''
            : '<${element.typeParameters.map((it) => it.bound?.getDisplayString() ?? 'dynamic').join(', ')}>';
        for (final getter in element.getters.where(
          (it) => !it.isStatic && _keeps(it),
        )) {
          extensionMembers.add('$name$typeArguments(o).${getter.name};');
        }
        for (final method in element.methods.where(
          (it) => !it.isStatic && !it.isOperator && _keeps(it),
        )) {
          extensionMembers.add('$name$typeArguments(o).${method.name};');
        }
      default:
        // Typedefs and extension types add no code of their own.
        break;
    }
  }

  _output.parent.createSync(recursive: true);
  _output.writeAsStringSync(
    _render(
      roots: roots,
      getters: getters.difference(_objectMembers),
      setters: setters,
      operators: operators,
      extensionMembers: extensionMembers,
    ),
  );
  await collection.dispose();

  final format = await Process.run('dart', ['format', _output.path]);
  if (format.exitCode != 0) {
    stderr
      ..writeln(format.stdout)
      ..writeln(format.stderr);
    exit(1);
  }
  stdout.writeln(
    'Wrote ${_output.path}: ${roots.length} roots, '
    '${getters.length + setters.length + operators.length} instance members, '
    '${extensionMembers.length} extension members.',
  );
}

bool _keeps(Element element) {
  return element.name != null && !element.isPrivate;
}

String _render({
  required Set<String> roots,
  required Set<String> getters,
  required Set<String> setters,
  required Set<String> operators,
  required Set<String> extensionMembers,
}) {
  String operator(String name) => switch (name) {
    '[]' => 'o[o];',
    '[]=' => 'o[o] = o;',
    'unary-' => '-o;',
    '~' => '~o;',
    _ when _binaryOperators.contains(name) => 'o $name o;',
    _ => '',
  };

  final buffer = StringBuffer()
    ..writeln('// GENERATED by metrics/sdk_size/tool/generate_all_code.dart.')
    ..writeln('// Do not edit by hand; run the tool again instead.')
    ..writeln('//')
    ..writeln('// Keeps every public declaration of stream_video_flutter, so')
    ..writeln('// the build is an upper bound of what the SDK adds.')
    ..writeln(
      '// ignore_for_file: avoid_dynamic_calls, deprecated_member_use, '
      'experimental_member_use, invalid_use_of_internal_member, '
      'invalid_use_of_visible_for_testing_member, '
      'invalid_use_of_protected_member, unnecessary_statements',
    )
    ..writeln()
    ..writeln("import 'package:flutter/material.dart';")
    ..writeln(
      "import 'package:stream_video_flutter/stream_video_flutter.dart' as sv;",
    )
    ..writeln()
    ..writeln('void main() {')
    ..writeln('  // Never true, but the compiler cannot tell.')
    ..writeln('  if (DateTime.now().year < 2000) _keepAll();')
    ..writeln('  runApp(const MaterialApp(home: Scaffold()));')
    ..writeln('}')
    ..writeln()
    ..writeln('final _roots = <Object?>[');
  for (final root in roots.toList()..sort()) {
    buffer.writeln('  sv.$root,');
  }
  buffer
    ..writeln('];')
    ..writeln()
    ..writeln('void _keepAll() {')
    ..writeln('  for (final root in _roots) {')
    ..writeln(
      '    final dynamic o = root is Function '
      '? Function.apply(root, const []) : root;',
    );
  for (final name in getters.toList()..sort()) {
    buffer.writeln('    o.$name;');
  }
  for (final name in setters.toList()..sort()) {
    buffer.writeln('    o.$name = o;');
  }
  for (final name in operators.toList()..sort()) {
    final line = operator(name);
    if (line.isNotEmpty) buffer.writeln('    $line');
  }
  for (final line in extensionMembers.toList()..sort()) {
    buffer.writeln('    sv.$line');
  }
  buffer
    ..writeln('  }')
    ..writeln('}');
  return buffer.toString();
}
