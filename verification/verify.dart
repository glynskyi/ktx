import 'dart:convert';
import 'dart:io';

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

void compareDocs(Surface src, File file) {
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
    names.add(name == 'Grouping.Grouping.new' ? 'Grouping.new' : name);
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
  print('dartdoc: exact agreement on ${names.length} public names.');
}

String coverage(Book book) {
  final version = book.surface.version;
  final report = StringBuffer();
  report.writeln('# KTX $version contract inventory');
  report.writeln();
  report.writeln(
    'See [how verification works](../doc/verification.md) for assumptions and limits.',
  );
  report.writeln();
  report.writeln(
    'Numbers count model obligations per solver. R means reduction to primitives or a checked callee. The translation from Dart to the model is trusted in both cases.',
  );
  final automatic = book.all.values.where((p) => p.equation != null).length;
  report.writeln();
  report.writeln(
    'AST marks the $automatic implementations translated by the shared collection translator. Other rows use dedicated rules.',
  );
  final members = book.all.values.toList()
    ..sort((a, b) => a.member.id.compareTo(b.member.id));
  for (final internal in [false, true]) {
    report.writeln();
    report.writeln(internal ? '## Internal declarations' : '## Public API');
    report.writeln();
    report.writeln('| Source | SMT | Contract in the model |');
    report.writeln('| --- | ---: | --- |');
    for (final p in members.where((p) => p.member.internal == internal)) {
      final m = p.member;
      final url = '../${m.path}#L${m.line}';
      final law = p.law.replaceAll('|', r'\|');
      report.writeln(
        '| [`${m.id}`]($url) | ${p.conditions.isEmpty ? "R" : p.conditions.length} | ${p.equation == null ? "" : "**AST** "}$law |',
      );
    }
  }
  return report.toString();
}

Future<void> main(List<String> args) async {
  final options = <String, String>{};
  for (final arg in args) {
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
  if (options['dartdoc'] case final String file) compareDocs(src, File(file));
  final b = build(src);
  final batch = Batch();
  for (final p in b.all.values) {
    batch.add(p);
  }
  final mutated = altered(root, src)..checkHeader(lock);
  final changed = build(mutated);
  final controls = Batch();
  for (final (id, _, _, title) in challenges) {
    controls.add(changed.all[id]!, refute: title);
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
  for (final solver in [PurSolver.z3, PurSolver.cvc5]) {
    await checkArithmetic(b, solver);
    await batch.run(solver.name);
    await controls.run(solver.name);
    print(
      '${solver.name}: ${batch.count} conditions, ${controls.count} negative controls detected.',
    );
  }
  if (options['out'] case final String out) {
    final folder = Directory(out)..createSync(recursive: true);
    void write(String name, String text) =>
        File('${folder.path}/$name').writeAsStringSync(text);
    write('coverage.md', coverage(b));
    write('checks.smt2', batch.smt);
    write('negative.smt2', controls.smt);
    write('arithmetic.dart', arithmetic(b));
    write(
      'report.json',
      const JsonEncoder.withIndent('  ').convert({
        'target': target,
        'scope': 'Conditional on the model and source reductions in doc/verification.md',
        'public': api.length,
        'conditions': batch.count,
        'negative': controls.count,
        'members': {
          for (final MapEntry(key: id, value: p) in b.all.entries)
            id: {
              'path': p.member.path,
              'line': p.member.line,
              'internal': p.member.internal,
              'claim': p.law,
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
