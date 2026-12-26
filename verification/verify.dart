import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as pth;
import 'package:pur/cli.dart';
import 'package:pur/pur.dart';

import 'adapters.dart';
import 'aggregate.dart';
import 'bounds.dart';
import 'challenges.dart';
import 'maps.dart';
import 'proof.dart';
import 'sequences.dart';
import 'sorting.dart';
import 'source.dart';
import 'storage.dart';
import 'strings.dart';
import 'values.dart';

Book build(Surface src) {
  final b = Book(src);
  storage(b);
  values(b);
  comparisons(b);
  sequences(b);
  dictionaries(b);
  aggregate(b);
  bounds(b);
  sorting(b);
  adapters(b);
  strings(b);
  b.close();
  return b;
}

String arithmetic(Book book) =>
    book.all.values.expand((p) => p.models).join('\n');

Future<void> checkArithmetic(Book book, PurSolver solver) async {
  final verifier = await PurVerifier.start(solver: solver);
  try {
    final report = await verifier.check(
      arithmetic(book),
      path: 'ktx_arithmetic.dart',
    );
    if (report.clauses != 12 || !report.passed || verifier.queries == 0) {
      throw StateError(
        'Pur: ${report.clauses} clauses. ${report.issues.join("\n")}',
      );
    }
    print(
      'Pur ${solver.name}: ${report.clauses} arithmetic clauses, ${verifier.queries} queries.',
    );
  } finally {
    await verifier.close();
  }
}

/// Check rendered paragraphs, since Dartdoc can silently turn brackets in
/// a collection expression into a link and lose them in the reader's view.
bool rendersLaw(String html, String law) {
  String normalize(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');
  final expected = const HtmlEscape(HtmlEscapeMode.element)
      .convert(normalize(law));
  final paragraphs = RegExp(
    r'<p>@law (.*?)</p>',
    dotAll: true,
  ).allMatches(html);
  final text = paragraphs.singleOrNull?[1];
  return text != null &&
      normalize(text.replaceAll(RegExp(r'</?code>'), '')) == expected;
}

void compareDocs(Book book, File file) {
  final src = book.surface;
  final entries = (jsonDecode(file.readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();
  final names = <String>[];
  for (final entry in entries) {
    // dartdoc constructor, function, method and property.
    if (!const {2, 8, 10, 16}.contains(entry['kind'])) continue;
    final name = (entry['qualifiedName'] as String)
        .split('.')
        .skip(1)
        .join('.');
    final id = name == 'Grouping.Grouping.new' ? 'Grouping.new' : name;
    names.add(id);
    final proof = book.all[id];
    if (proof == null) continue;
    final page = File.fromUri(
      file.absolute.uri.resolve(entry['href'] as String),
    );
    if (!pth.isWithin(file.parent.absolute.path, page.path) ||
        !rendersLaw(page.readAsStringSync(), proof.law)) {
      throw StateError('Dartdoc did not preserve the @law for $id.');
    }
  }
  final expected = src.members.values
      .where((m) => !m.internal)
      .map((m) => m.id)
      .toSet();
  final diff = {
    ...names.toSet().difference(expected),
    ...expected.difference(names.toSet()),
  };
  if (diff.isNotEmpty || names.length != expected.length) {
    throw StateError('dartdoc mismatch: $diff');
  }
  print(
    'dartdoc: exact agreement on ${names.length} public names and rendered laws.',
  );
}

String coverage(Book book) {
  final version = book.surface.version;
  final report = StringBuffer();
  report.writeln('# KTX contract inventory');
  report.writeln();
  report.writeln(
    'Generated from this checkout (pubspec version $version). Changes on the development branch may be unreleased.',
  );
  report.writeln();
  report.writeln(
    'See [how verification works](../doc/verification.md) for assumptions and limits.',
  );
  report.writeln();
  report.writeln(
    'Numbers count model obligations per solver. R means reduction to primitives or a checked callee. The translation from Dart to the model is trusted in both cases.',
  );
  final automatic = book.all.values.where((p) => p.equation != null).length;
  final parameterized = book.all.values
      .where((p) => p.binding.values.isNotEmpty)
      .length;
  final fixed = book.all.length - automatic - parameterized;
  report.writeln();
  report.writeln(
    'For $automatic **AST** rows, Pur translates the whole law and body independently. '
    'For $parameterized **Parameterized** rows, the comment selects operands in a project proof. '
    'The other $fixed rows require the exact conclusion of a dedicated rule or checked callee.',
  );
  final members = book.all.values.toList()
    ..sort((a, b) => a.member.id.compareTo(b.member.id));
  for (final internal in [false, true]) {
    report.writeln();
    report.writeln(internal ? '## Internal declarations' : '## Public API');
    report.writeln();
    report.writeln('| Source | SMT | Inline Pur law |');
    report.writeln('| --- | ---: | --- |');
    for (final p in members.where((p) => p.member.internal == internal)) {
      final m = p.member;
      final url = '../${m.path}#L${p.lawLine}';
      final law = p.law.replaceAll('|', r'\|');
      final label = p.equation != null
          ? '**AST** '
          : p.binding.values.isNotEmpty
          ? '**Parameterized** '
          : '';
      report.writeln(
        '| [`${m.id}`]($url) | ${p.conditions.isEmpty ? "R" : p.conditions.length} | $label`$law` |',
      );
    }
  }
  return report.toString();
}

Future<void> main(List<String> args) async {
  try {
    await verify(args);
  } on StateError catch (error) {
    stderr.writeln(error.message);
    exitCode = 1;
  }
}

Future<void> verify(List<String> args) async {
  final options = <String, String>{};
  final flags = <String>{};
  for (final arg in args) {
    if (const {'--write-lock', '--check-lock', '--list'}.contains(arg) &&
        flags.add(arg)) {
      continue;
    }
    final match = RegExp(r'^--(root|dartdoc|out)=(.+)$').firstMatch(arg);
    if (match == null || options.containsKey(match[1])) {
      throw ArgumentError(arg);
    }
    options[match[1]!] = match[2]!;
  }
  final root = options['root'] == null
      ? await Surface.package()
      : Directory(options['root']!);
  final src = Surface(root);
  final lock = File('surface.lock');
  src.checkHeader(lock);
  final b = build(src);
  if (options['dartdoc'] case final String file) compareDocs(b, File(file));
  final batch = Batch();
  for (final p in b.all.values) {
    batch.add(p);
  }
  final api = b.all.values.where((p) => !p.member.internal);
  if (src.members.length != 271 || api.length != 242) {
    throw StateError(
      'Reconcile coverage with the API index before proceeding.',
    );
  }
  final target = src.version;
  final direct = api.where((p) => p.conditions.isEmpty).length;
  print(
    'KTX $target · ${b.all.length}/${src.members.length} members, ${api.length} public (${api.length - direct} with SMT, $direct by reduction).',
  );
  // Diagnose the actual source first. A changed law or body may remove
  // the exact text that a negative control would otherwise try to edit.
  const solvers = [PurSolver.z3, PurSolver.cvc5];
  for (final solver in solvers) {
    await batch.run(solver.name);
    await checkArithmetic(b, solver);
  }
  final mutated = altered(root, src)..checkHeader(lock);
  final changed = build(mutated);
  final controls = Batch();
  for (final (id, _, _, title) in challenges) {
    controls.add(changed.all[id]!, refute: title);
  }
  final alternate = altered(root, src, comments: true)..checkHeader(lock);
  final wrong = build(alternate);
  final falseGoals = Batch();
  for (final (id, _, _, title) in falseLaws) {
    if (alternate.members[id]!.body != src.members[id]!.body) {
      throw StateError('A comment mutation changed the body of $id.');
    }
    falseGoals.add(wrong.all[id]!, refute: title);
  }
  for (final solver in solvers) {
    await controls.run(solver.name);
    await falseGoals.run(solver.name);
    print(
      '${solver.name}: ${batch.count} conditions, ${controls.count} code mutations and ${falseGoals.count} false contracts detected.',
    );
  }
  // A theorem match alone never authorizes a law. Both solver transcripts
  // and all source reductions must pass before exposing the bindings.
  await runPur(
    ['--require-contracts', ...flags, pth.join(root.path, 'lib')],
    proveLaw: (path, name, source) {
      final relative = pth.relative(
        pth.absolute(path),
        from: root.absolute.path,
      );
      final proof = b.all[name];
      if (proof == null ||
          proof.member.path != relative ||
          src.sources[relative] != source) {
        return null;
      }
      return proof.binding;
    },
  );
  if (exitCode != 0) return;
  if (options['out'] case final String out) {
    final folder = Directory(out)..createSync(recursive: true);
    void write(String name, String text) =>
        File('${folder.path}/$name').writeAsStringSync(text);
    write('coverage.md', coverage(b));
    write('checks.smt2', batch.smt);
    write('negative.smt2', controls.smt);
    write('false-laws.smt2', falseGoals.smt);
    write('arithmetic.dart', arithmetic(b));
    write(
      'report.json',
      const JsonEncoder.withIndent('  ').convert({
        'target': target,
        'scope': 'Conditional on the model and source reductions in doc/verification.md',
        'public': api.length,
        'conditions': batch.count,
        'negative': controls.count,
        'falseLaws': falseGoals.count,
        'members': {
          for (final MapEntry(key: id, value: p) in b.all.entries)
            id: {
              'path': p.member.path,
              'line': p.member.line,
              'internal': p.member.internal,
              'claim': p.law,
              'lawLine': p.lawLine,
              if (p.binding.values.isNotEmpty) 'parameters': p.binding.values,
              if (p.equation != null) 'goal': p.goal.toJson(),
              'depends': p.uses,
              'instructionSchema': ?p.schema,
              'equation': ?p.equation?.toJson(),
              'sourceTokens': p.member.body,
              'reductions': p.reductions,
              'checks': [
                for (final c in p.conditions)
                  {'label': c.title, 'assuming': c.when, 'prove': c.goal},
              ],
            },
        },
      }),
    );
  }
}
