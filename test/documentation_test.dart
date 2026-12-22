@TestOn('vm')
library;

import 'dart:io';

import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

import '../tool/src/animations.dart';
import '../tool/src/examples.dart';
import '../tool/src/generated.dart';
import '../tool/src/reference.dart';

void main() {
  test('the documented examples give the documented results', () async {
    final examples = [
      for (final path in documentedFiles()) ...examplesIn(path),
    ];
    // Next to the package configuration, so that the program finds packages.
    final directory = Directory('.dart_tool/examples');
    if (directory.existsSync()) directory.deleteSync(recursive: true);
    directory.createSync();
    final program = writeProgram(directory, examples);
    final result = await Process.run(Platform.resolvedExecutable, [
      program.path,
    ]);
    final output = '${result.stdout}${result.stderr}'.trim();
    expect(result.exitCode, 0, reason: output);
  });

  group('the page with every function', () {
    final members = readMembers();
    final entries = sections.values.flatten();

    test('has every public name and an example for it', () {
      final listed = entries.map((entry) => entry.split('.').last).toSet();
      expect(listed, members.map((member) => member.name).toSet());
      expect(members.filterNot((member) => member.hasExample), isEmpty);
    });

    test('has a heading of its own for each of them', () {
      final headings = [...sections.keys, ...entries.map(headingOf)];
      final byAnchor = headings.groupBy(anchorOf);
      expect(byAnchor.filterValues((same) => same.length > 1), isEmpty);
    });
  });

  test('every animation is shown with its function', () {
    for (final name in animations().keys) {
      final shown = readMembers().where(
        (member) => member.doc.contains('/doc/animations/$name.svg)'),
      );
      expect(shown.map((member) => member.name), [name]);
    }
  });

  test('the generated files are up to date', () {
    generatedFiles().forEach((path, content) {
      final file = File(path);
      expect(
        file.existsSync() && file.readAsStringSync() == content,
        isTrue,
        reason: '$path is outdated. Run `dart run tool/generate.dart`.',
      );
    });
    final animated = Directory('doc/animations').listSync();
    expect(animated, hasLength(animations().length));
  });
}

/// The library, the guides and the example program.
List<String> documentedFiles() => [
  'README.md',
  'example/example.dart',
  for (final directory in ['doc', 'lib'])
    for (final file in Directory(directory).listSync(recursive: true))
      if (file is File &&
          !file.path.startsWith('doc/api/') &&
          (file.path.endsWith('.md') || file.path.endsWith('.dart')))
        file.path,
]..sort();
