import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../source.dart';
import 'lower.dart';

const proofFile = 'sort/Sort.dfy';

String checkedTemplate() {
  final text = File(proofFile).readAsStringSync();
  final code = text.replaceAll(RegExp(r'//[^\n]*'), '');
  if (RegExp(
    r'\b(assume|expect|include)\b|\{:\s*(axiom|verify|extern)|decreases\s*\*',
  ).hasMatch(code)) {
    throw StateError('Proof must not bypass obligations or termination.');
  }
  return text;
}

Future<void> main(List<String> args) async {
  String? option(String key) => args
      .where((a) => a.startsWith('--$key='))
      .singleOrNull
      ?.substring(key.length + 3);
  if (args.any(
    (s) =>
        s != '--mutations' &&
        !s.startsWith('--root=') &&
        !s.startsWith('--out='),
  )) {
    throw ArgumentError('Use --root=KTX --out=NEW_DIRECTORY --mutations');
  }
  final root = option('root') == null
      ? await Surface.package()
      : Directory(option('root')!);
  final dir = option('out') == null
      ? Directory.systemTemp.createTempSync('pur_sort_')
      : Directory(option('out')!);
  if (option('out') != null) {
    if (FileSystemEntity.typeSync(dir.path, followLinks: false) !=
        FileSystemEntityType.notFound) {
      throw StateError('Use a new report directory.');
    }
    dir.createSync(recursive: true);
  }
  final source = Surface(root);
  final bound = SortProgram(source);
  final template = checkedTemplate();
  final program = bound.render(template);
  final executable = Platform.environment['DAFNY'] ?? 'dafny';
  final version = (await Process.run(executable, [
    '--version',
  ])).stdout.toString().trim();
  if (!RegExp(r'^4\.11\.0(?:\+|$)').hasMatch(version)) {
    throw StateError('Expected Dafny 4.11.0, found $version.');
  }
  stdout.writeln(
    'KTX ${source.version}, ${bound.locations.length} declarations, ${bound.steps.length} AST instructions, Dafny $version',
  );

  Future<int> verify(String name, String text, {String? symbol}) async {
    final path = File(p.join(dir.path, '$name.dfy'))..writeAsStringSync(text);
    final csv = p.join(dir.absolute.path, '$name.csv');
    final r = await Process.run(executable, [
      'verify',
      path.path,
      '--cores',
      '2',
      '--verification-time-limit',
      '60',
      '--resource-limit',
      '8000000',
      if (symbol != null) '--filter-symbol=$symbol.',
      '--log-format',
      'csv;LogFileName=$csv',
    ]);
    final log = '${r.stdout}${r.stderr}';
    File(p.join(dir.path, '$name.log'))
        .writeAsStringSync(log.replaceAll('${dir.path}${p.separator}', ''));
    final summary = RegExp(r'finished with (\d+) verified, (\d+) errors?')
        .firstMatch(log);
    final count = summary == null ? 0 : int.parse(summary[1]!);
    final errors = summary == null ? 0 : int.parse(summary[2]!);
    final passed = r.exitCode == 0 && count > 0 && errors == 0;
    final rejected =
        r.exitCode == 4 &&
        errors > 0 &&
        RegExp(
          r'assertion might not hold|possible violation of postcondition|could not be proved|decreases expression might not decrease|might not decrease|loop invariant violation',
        ).hasMatch(log);
    if ((symbol == null ? !passed : !rejected) ||
        RegExp(r'out of resource|time[sd]? out|inconclusive|[Ww]arning:')
            .hasMatch(log)) {
      throw StateError(
        'Unexpected proof outcome for $name (exit ${r.exitCode})\n$log',
      );
    }
    stdout.writeln('$name: ${summary![0]}');
    return count;
  }

  final count = await verify('Sort', program);
  if (program != template) {
    throw StateError(
      'Verified different instructions. Review and update Sort.dfy.',
    );
  }
  final failures = <String>[];
  if (args.contains('--mutations')) {
    final path = source.members['stableSort']!.path;
    final original = File(p.join(root.path, path)).readAsStringSync();
    for (final m in mutations) {
      final mutant = SortProgram(
        Surface(root, edits: {path: m.apply(original)}),
      );
      final changed = mutant.render(template);
      if (changed == program) throw StateError('Ignored edit ${m.name}');
      await verify(m.name, changed, symbol: m.symbol);
      failures.add(m.name);
    }
  }
  final report = const JsonEncoder.withIndent('  ').convert({
    'package': 'ktx',
    'version': source.version,
    'dafny': version,
    'verifiedBatches': count,
    'rejectedMutations': failures,
    'declarations': bound.locations,
    'receiverWritesAfterCallbacks': bound.commits,
    'instructions': bound.steps,
  });
  File(p.join(dir.path, 'report.json')).writeAsStringSync('$report\n');
  if (option('out') == null) dir.deleteSync(recursive: true);
}

class const Mutation(
  final String name,
  final String symbol,
  final String before,
  final String after,
) {
  String apply(String source) {
    if (before.allMatches(source).length != 1) {
      throw StateError('Expected one occurrence of $before');
    }
    return source.replaceFirst(before, after);
  }
}

const mutations = [
  Mutation('wrong-gather', 'Gather', 'source[indices[index]]', 'source[index]'),
  Mutation('insertion-tie', 'Shifts', 'element) > 0) {', 'element) >= 0) {'),
  Mutation(
    'merge-tie',
    'LeftFirst',
    'source[right]) <= 0',
    'source[right]) < 0',
  ),
  Mutation('stalled-width', 'StableSort', 'width *= 2', 'width *= 1'),
  Mutation(
    'wrong-scatter',
    'StableSortBy',
    'elements[order[index]]',
    'elements[index]',
  ),
  Mutation(
    'reversed-keys',
    'Orientation',
    '(keys[b], keys[a])',
    '(keys[a], keys[b])',
  ),
  Mutation('skipped-singleton', 'StableSortBy', '''if (list.length < 2) {
    // Even a single element has a key. The selector can have effects or throw.
    if (list.isNotEmpty) selector(list.first);
    return;
  }''', 'if (list.length < 2) return;'),
];
