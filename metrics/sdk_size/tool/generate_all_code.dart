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
// function, and reads every public instance member of every exported type from
// a value of that type. Tree shaking cannot prove any of them unused, so it
// keeps them all. The reads are typed, so they keep the SDK's members only, not
// Flutter's members of the same name.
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

  final exportedNames = {for (final element in exported) element.name};
  final roots = <String>{};
  // The statements that read each exported type's instance members, by type.
  final instanceMembers = <String, Set<String>>{};
  final extensionMembers = <String>{};

  void addInstanceMembers(String type, InstanceElement element) {
    final lines = instanceMembers.putIfAbsent(type, () => {});
    for (final getter in element.getters) {
      if (_keeps(getter) && !getter.isStatic) lines.add('o.${getter.name};');
    }
    for (final setter in element.setters) {
      if (_keeps(setter) && !setter.isStatic) {
        lines.add('o.${setter.name} = d;');
      }
    }
    for (final method in element.methods) {
      if (method.isStatic) continue;
      final name = method.name!;
      if (method.isOperator) {
        lines.add(_operator(name));
      } else if (_keeps(method)) {
        lines.add('o.$name;');
      }
    }
    lines.removeWhere(
      (it) => it.isEmpty || _objectMembers.any((m) => it == 'o.$m;'),
    );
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
        addInstanceMembers(name, element);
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
        addInstanceMembers(name, element);
        // Members a supertype declares are read on that supertype, unless it
        // is not exported.
        for (final type in element.allSupertypes) {
          final supertype = type.element;
          final library = supertype.library.uri.toString();
          if (library.startsWith(_packagePrefix) &&
              !exportedNames.contains(supertype.name)) {
            addInstanceMembers(name, supertype);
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
      instanceMembers: instanceMembers,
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
    '${instanceMembers.values.fold(0, (sum, it) => sum + it.length)} '
    'instance members, '
    '${extensionMembers.length} extension members.',
  );
}

bool _keeps(Element element) {
  return element.name != null && !element.isPrivate;
}

/// Uses operator [name] on `o`, with the untyped `d` as its operand.
String _operator(String name) => switch (name) {
  '[]' => 'o[d];',
  '[]=' => 'o[d] = d;',
  'unary-' => '-o;',
  '~' => '~o;',
  _ when _binaryOperators.contains(name) => 'o $name d;',
  _ => '',
};

String _render({
  required Set<String> roots,
  required Map<String, Set<String>> instanceMembers,
  required Set<String> extensionMembers,
}) {
  final buffer = StringBuffer()
    ..writeln('// GENERATED by metrics/sdk_size/tool/generate_all_code.dart.')
    ..writeln('// Do not edit by hand; run the tool again instead.')
    ..writeln('//')
    ..writeln('// Keeps every public declaration of stream_video_flutter, so')
    ..writeln('// the build is an upper bound of what the SDK adds.')
    ..writeln(
      '// ignore_for_file: deprecated_member_use, '
      'experimental_member_use, invalid_use_of_internal_member, '
      'invalid_use_of_visible_for_testing_member, '
      'invalid_use_of_protected_member, unnecessary_statements, unused_result',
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
      '    final dynamic d = root is Function '
      '? Function.apply(root, const []) : root;',
    )
    ..writeln('    final dynamic o = d;');
  for (final type in instanceMembers.keys.toList()..sort()) {
    final lines = instanceMembers[type]!.toList()..sort();
    if (lines.isEmpty) continue;
    buffer.writeln('    if (o is sv.$type) {');
    for (final line in lines) {
      buffer.writeln('      $line');
    }
    buffer.writeln('    }');
  }
  for (final line in extensionMembers.toList()..sort()) {
    buffer.writeln('    sv.$line');
  }
  buffer
    ..writeln('  }')
    ..writeln('}');
  return buffer.toString();
}
