import 'dart:io';
import 'dart:math';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:ktx/ktx.dart';
import 'package:pur/pur.dart' show checkContracts;
import 'package:test/test.dart';

import 'challenges.dart';
import 'proof.dart';
import 'source.dart';
import 'verify.dart' as case_study;

void main() {
  late Directory root;
  late Surface src;
  late Book book;
  final lock = File('surface.lock');

  setUpAll(() async {
    root = await Surface.package();
    expect(
      root.resolveSymbolicLinksSync(),
      Directory('..').resolveSymbolicLinksSync(),
      reason: 'Verify this checkout, including uncommitted changes.',
    );
    src = Surface(root)..checkHeader(lock);
    book = case_study.build(src);
  });

  test('Pur rejects a missed or repeated builder call in the real source', () {
    final path = src.members['buildMap']!.path;
    final source = File('${root.path}/$path').readAsStringSync();
    final baseline = checkContracts(
      source,
      path: path,
      proveLaw: (_, name, _) => book.all[name]?.binding,
    );
    expect(baseline.issues, isEmpty);
    expect(baseline.clauses, 6);
    const call = 'builderAction(map);';
    for (final change in ['', '$call $call']) {
      final result = checkContracts(
        source.replaceFirst(call, change),
        path: path,
        proveLaw: (_, name, _) => book.all[name]?.binding,
      );
      // The old proof cannot authorize a different builder. The independent
      // callback contract still has to report the specific defect.
      expect(
        result.issues.map((e) => e.code),
        unorderedEquals(['law_unproved', 'call_count_failed']),
      );
    }
  });

  test('rendered laws retain brackets, symbols and wrapped lines', () {
    const goal = 'result == [for (final x in this) x] && length > 0';
    const html =
        '<p>@law <code>result == [for (final x in this) x] &amp;&amp;\nlength &gt; 0</code></p>';
    expect(case_study.rendersLaw(html, goal), isTrue);
    expect(
      case_study.rendersLaw(html.replaceAll(RegExp(r'[\[\]]'), ''), goal),
      isFalse,
    );
    expect(case_study.rendersLaw('<pre>@law $goal</pre>', goal), isFalse);
  });

  test('each implementation needs its own attached law', () {
    for (final replacement in ['/// Removed', '/// @law false']) {
      final edits = <String, String>{};
      for (final entry in src.sources.entries) {
        edits[entry.key] = entry.value.replaceAll(
          RegExp(r'/// @law .+(?:\n *///   .+)*'),
          replacement,
        );
      }
      final changed = Surface(root, edits: edits)..checkHeader(lock);
      for (final MapEntry(key: id, value: original) in book.all.entries) {
        final member = changed.members[id]!;
        expect(member.body, original.member.body, reason: id);
        expect(
          () => Proof(member, original.pattern, original.uses).binding,
          throwsStateError,
          reason: id,
        );
      }
    }
  });

  test('false laws change solver goals even with identical Dart bodies', () {
    final alternative = altered(root, src, comments: true)..checkHeader(lock);
    final edited = case_study.build(alternative);
    for (final (id, _, _, title) in falseLaws) {
      final proof = edited.all[id]!;
      expect(proof.member.body, book.all[id]!.member.body, reason: id);
      expect(
        (Batch()..add(proof)).smt,
        isNot((Batch()..add(book.all[id]!)).smt),
        reason: id,
      );
      expect((Batch()..add(proof, refute: title)).count, 1, reason: id);
    }
    final calls = edited.all['stableSortBy']!.models.single;
    expect(checkContracts(calls).issues.single.code, 'ensures_failed');
    const id = 'KtxIterableTransform.mapNotNull';
    final path = alternative.members[id]!.path;
    final report = checkContracts(alternative.sources[path]!, path: path);
    expect(
      report.issues
          .where((e) => e.code == 'law_unproved')
          .map((e) => e.message),
      unorderedEquals([startsWith(id), startsWith('KtxIterableOfPairs.toMap')]),
    );
  });

  test('every declaration belongs to one closed derivation', () {
    expect(book.all.keys, unorderedEquals(src.members.keys));
    expect(src.members.values.where((m) => !m.internal), hasLength(257));
    expect(src.members.values.where((m) => m.internal), hasLength(40));
    expect(challenges.map((c) => c.$1).toSet(), hasLength(challenges.length));
    final batch = Batch();
    for (final proof in book.all.values) {
      expect(
        proof.conditions.isNotEmpty || proof.reductions.isNotEmpty,
        isTrue,
      );
      batch.add(proof);
    }
    expect(batch.count, greaterThan(500));
    expect(batch.smt, contains('stableSort) / then minimum head'));
    expect(batch.smt, isNot(contains('KtxScope.let) /')));
  });

  test(
    'every method, getter and top-level function rejects a replaced body',
    () {
      final sources = <String, String>{};
      final functions =
          src.members.values.where((m) => m.node is FunctionBody).toList()
            ..sort((a, b) => b.node.offset.compareTo(a.node.offset));
      // Replace all bodies in a single pass, then try their own original rules
      // independently. Do not stop at the first rejection.
      for (final m in functions) {
        final input =
            sources[m.path] ??
            File('${root.path}/${m.path}').readAsStringSync();
        sources[m.path] = input.replaceRange(
          m.node.offset,
          m.node.end,
          '=>throw StateError("unexpected");',
        );
      }
      final edited = Surface(root, edits: sources)..checkHeader(lock);
      for (final m in functions) {
        final other = edited.members[m.id]!;
        expect(other.body, isNot(m.body));
        expect(
          () {
            final original = book.all[m.id]!;
            if (original.schema case final schema?) {
              other.read(schema);
            } else {
              Proof(
                other,
                original.pattern,
                [],
              ).derive(original.equation!.source);
            }
          },
          throwsStateError,
          reason: m.id,
        );
      }
      expect(functions.where((f) => !f.internal), hasLength(255));
    },
  );

  Surface change(String id, String before, String after) {
    final m = src.members[id]!;
    final text = File('${root.path}/${m.path}').readAsStringSync();
    expect(before.allMatches(text), hasLength(1));
    return Surface(root, edits: {m.path: text.replaceFirst(before, after)});
  }

  test('an incomplete loop proof fails before any binding is accepted', () {
    for (final changeText in ['// @decreases 1', '// no measure']) {
      final edited = change(
        'KtxListSearch._binarySearch',
        '// @decreases high - low + 1',
        changeText,
      )..checkHeader(lock);
      expect(() => case_study.build(edited), throwsStateError);
    }
  });

  test('added functions, missing declarations and changed defaults cannot silently pass', () {
    final extra = change(
      'KtxScope.let',
      'extension KtxScope',
      'int surprise()=>42;\nextension KtxScope',
    );
    expect(() => extra.checkHeader(lock), throwsStateError);
    expect(() => case_study.build(extra), throwsStateError);
    final missing = Surface(root)..members.remove('KtxMap.onEach');
    expect(() => case_study.build(missing), throwsStateError);
    final different = change(
      'KtxIterableTransform.windowed',
      'windowed(\n    int size, {\n    int step = 1',
      'windowed(\n    int size, {\n    int step = 2',
    );
    expect(() => different.checkHeader(lock), throwsStateError);
  });

  test('collection equations are independent of syntax and local names', () {
    final automatic = book.all.values.where((p) => p.equation != null);
    expect(automatic, hasLength(16));
    expect(automatic.every((p) => p.schema == null), isTrue);
    const id = 'KtxIterableTransform.mapNotNull';
    final member = src.members[id]!;
    final file = File('${root.path}/${member.path}').readAsStringSync();
    Surface rewrite(String body) => Surface(
      root,
      edits: {
        member.path: file.replaceRange(
          member.node.offset,
          member.node.end,
          body,
        ),
      },
    )..checkHeader(lock);
    final refactor = rewrite('''{
      final out = <R>[];
      for (final row in this) {
        final converted = transform(row);
        if (converted != null) out.add(converted);
      }
      return out;
    }''');
    final derived = case_study.build(refactor).all[id]!;
    expect((Batch()..add(derived)).smt, (Batch()..add(book.all[id]!)).smt);
    final effect = rewrite('''{
      final out = <R>[];
      for (final row in this) {
        print(row);
        if (transform(row) case final r?) out.add(r);
      }
      return out;
    }''');
    expect(() => case_study.build(effect), throwsStateError);
  });

  test('unexpected effects and unmodelled control flow fail closed', () {
    final edited = change(
      'KtxScope.also',
      'block(this);\n    return this;',
      'block(this); block(this); return this;',
    )..checkHeader(lock);
    expect(() => case_study.build(edited), throwsStateError);
    final reverse = change(
      'KtxIterableTransform.partition',
      'return (matching, rest);',
      'return (rest, matching);',
    )..checkHeader(lock);
    expect(() => case_study.build(reverse), throwsStateError);
  });

  test('an unproved dependency or circular instantiation is rejected', () {
    final b = case_study.build(Surface(root));
    final first = b.all['KtxScope.let']!;
    b.all['KtxScope.let'] = Proof(first.member, first.law, ['KtxScope.let'])
      ..conditions.add(Condition('unreachable', 'true', 'true'));
    expect(b.close, throwsStateError);
    b.all['KtxScope.let'] = Proof(first.member, first.law, ['missing'])
      ..conditions.add(Condition('unreachable', 'true', 'true'));
    expect(b.close, throwsStateError);
  });

  test(
    'unknown, missing, satisfiable negation and vacuous premise all fail',
    () {
      final batch = Batch()..add(book.all['KtxScope.takeIf']!);
      expect(batch.count, 1);
      for (final log in [
        '',
        'sat\n',
        'sat\nunknown\n',
        'sat\nsat\n',
        'unsat\nunsat\n',
        'sat\nunsat\nsat\n',
      ]) {
        expect(() => batch.validate(log), throwsStateError);
      }
      batch.validate('sat\nunsat\n');
    },
  );
  test(
    'an in-scope change alters the generated formula, not just a source digest',
    () {
      final different = altered(root, src)..checkHeader(lock);
      final mutants = case_study.build(different);
      for (final (id, _, _, title) in challenges) {
        final check = Batch()..add(mutants.all[id]!, refute: title);
        expect(check.count, 1, reason: id);
        final original = Batch()..add(book.all[id]!);
        final updated = Batch()..add(mutants.all[id]!);
        expect(updated.smt, isNot(original.smt), reason: id);
      }
    },
  );

  // Independent executions of the package, separate from the model proofs.
  test('stable merge at run boundaries and repeated equal/null keys', () {
    final r = Random(8921);
    for (final n in [0, 1, 2, 15, 16, 17, 31, 32, 33, 64, 127, 129, 257]) {
      final input = List.generate(
        n,
        (i) => (i % 7 == 0 ? null : r.nextInt(5), i),
      );
      final expected = [...input]
        ..sort((a, b) {
          final key = compareValues(a.$1, b.$1);
          return key != 0 ? key : a.$2.compareTo(b.$2);
        });
      expect(input.sortedBy((row) => row.$1), expected);
      expect(input.sortedWith((a, b) => compareValues(a.$1, b.$1)), expected);
    }
  });
  test('the default inventory and checks describe the current sources', () {
    expect(case_study.coverage(book), File('coverage.md').readAsStringSync());
  });

  test('singletons invoke the selector once and propagate its exception', () {
    var calls = 0;
    expect(
      [42].sortedBy((v) {
        calls++;
        return v;
      }),
      [42],
    );
    expect(calls, 1);
    final input = [42];
    final error = StateError('key unavailable');
    expect(() => input.sortBy<int>((_) => throw error), throwsA(same(error)));
    expect(input, [42]);
  });

  test('restoring the 2.2.0 early return violates the 2.2.1 law at n=1', () {
    const id = 'stableSortBy';
    final member = src.members[id]!;
    final body = member.node as BlockFunctionBody;
    final short = (body.block.statements.first as IfStatement).thenStatement;
    final text = File('${root.path}/${member.path}').readAsStringSync();
    final reverted = Surface(
      root,
      edits: {
        member.path: text.replaceRange(short.offset, short.end, 'return;'),
      },
    )..checkHeader(lock);
    final original = book.all[id]!.models.single;
    final regression = case_study.build(reverted).all[id]!.models.single;
    expect(checkContracts(original).issues, isEmpty);
    final issue = checkContracts(regression).issues.single;
    expect(issue.code, 'ensures_failed');
    expect(issue.message, contains('n=1, result=0'));
  });

  test('empty numeric domain and signed overflow are explicit limitations', () {
    expect(() => <Never>[].sum, throwsA(isA<TypeError>()));
    expect(
      () => <int>[].sumOf<Never>((_) => throw StateError('unreachable')),
      throwsA(isA<TypeError>()),
    );
    expect([0x7fffffffffffffff, 1].sum, -9223372036854775808);
    expect(<double>[].average.isNaN, isTrue);
  });
  test(
    'oversized windows, nullable accumulators, CRLF and UTF-16 boundaries',
    () {
      const limit = 0x7fffffffffffffff;
      expect([1, 2].windowed(limit, partialWindows: true), [
        [1, 2],
        [2],
      ]);
      expect('12'.windowed(limit, partialWindows: true), ['12', '2']);
      expect('a\r\nb\rc\n'.lines(), ['a', 'b', 'c', '']);
      expect('a😀'.commonPrefixWith('a😁'), 'a');
      expect('😀b'.commonSuffixWith('🈀b'), 'b');
      final starts = <bool>[];
      [1, 3, 2, 5].groupingBy((x) => x.isOdd).aggregate<int?>((
        key,
        acc,
        x,
        first,
      ) {
        starts.add(first);
        return null;
      });
      expect(starts, [true, false, true, false]);
      expect(<int, int?>{1: null}.getOrElseIfMissing(1, () => 42), isNull);
    },
  );
  test(
    'binary search positions agree with the strict split on every subrange',
    () {
      for (var n = 0; n < 11; n++) {
        final xs = List.generate(n, (i) => 2 * (i ~/ 2));
        for (var start = 0; start <= n; start++) {
          for (var end = start; end <= n; end++) {
            for (var x = -1; x <= n + 2; x++) {
              final i = xs.binarySearch(x, fromIndex: start, toIndex: end);
              if (i >= 0) {
                expect(i >= start && i < end && xs[i] == x, isTrue);
              } else {
                final pos = -i - 1;
                expect(start <= pos && pos <= end, isTrue);
                expect(xs.sublist(start, pos).every((v) => v < x), isTrue);
                expect(xs.sublist(pos, end).every((v) => v > x), isTrue);
              }
            }
          }
        }
      }
    },
  );
}
