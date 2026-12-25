import 'dart:io';
import 'dart:math';

import 'package:ktx/ktx.dart';
import 'package:ktx/with_collection.dart' as compat;
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../source.dart';
import 'check.dart';
import 'lower.dart';

class const _Item(final int? key) implements Comparable<_Item> {
  @override
  int compareTo(_Item other) {
    final x = key, y = other.key;
    if (x == y) return 0;
    // The sign matters. Negating the minimum native integer would overflow.
    return x == null || y != null && x < y
        ? -9223372036854775808
        : 9223372036854775807;
  }
}

class _ThrowingKey(final Object error) implements Comparable<_ThrowingKey> {
  @override
  int compareTo(_ThrowingKey other) => throw error;
}

// Independent position oracle. No sort or production comparison routine.
// A tie goes to the occurrence with the lower input position.
List<_Item> _expected(List<_Item> items, {bool descending = false}) {
  final out = List<_Item?>.filled(items.length, null);
  for (var i = 0; i < items.length; i++) {
    final a = items[i].key;
    var slot = 0;
    for (var j = 0; j < items.length; j++) {
      final b = items[j].key;
      if (a == b
          ? j < i
          : descending
          ? a == null || b != null && b > a
          : b == null || a != null && b < a) {
        slot++;
      }
    }
    if (out[slot] != null) throw StateError('Non-unique oracle position.');
    out[slot] = items[i];
  }
  return out.cast<_Item>();
}

int _cmp(_Item a, _Item b) => a.compareTo(b);

void main() {
  late Directory root;
  late Surface src;
  setUpAll(() async {
    root = await Surface.package();
    src = Surface(root);
  });

  test('the complete proof is reproduced from the pinned Dart source', () {
    final program = SortProgram(src);
    final canonical = checkedTemplate();
    expect(program.render(canonical), canonical);
    expect(program.steps, hasLength(56));
    expect(program.locations, hasLength(23));
    expect(program.commits, {
      'stableSort': 'records: setAll, otherwise: setAll',
      'stableSortBy': 'records: setAll, otherwise: scatter',
    });
    expect(
      () => program.render(canonical.replaceFirst('// dart:shift', '')),
      throwsStateError,
    );
    expect(
      () => program.render('$canonical\n  while false // dart:grow'),
      throwsStateError,
    );
  });

  test('edits flow into the proof or fail at the source boundary', () {
    final path = src.members['stableSort']!.path;
    final original = File(p.join(root.path, path)).readAsStringSync();
    final canonical = checkedTemplate();
    SortProgram read(String text) =>
        SortProgram(Surface(root, edits: {path: text}));
    for (final edit in mutations) {
      expect(
        read(edit.apply(original)).render(canonical),
        isNot(canonical),
        reason: edit.name,
      );
    }
    for (final change in [
      original.replaceFirst('target = source;', 'target = merged;'),
      original.replaceFirst('hole--;', 'hole++;'),
      original.replaceFirst(
        'comparator(elements[a], elements[b])',
        'comparator(elements[b], elements[a])',
      ),
      original.replaceFirst('_indicesOf(elements)', '_indicesOf(list)'),
      original.replaceFirst(
        'list.setAll(0, elementsAt(elements, order))',
        'list.setAll(0, elements)',
      ),
      original.replaceFirst('list.setAll(0, source);', 'list.clear();'),
      original.replaceFirst(
        'final keys = [',
        'selector(elements.first); final keys = [',
      ),
      original.replaceFirst('descending = false', 'descending = true'),
      original.replaceFirst(
        'next += middle - left',
        'next += middle - left + 1',
      ),
    ]) {
      expect(() => read(change), throwsStateError);
    }
    final wrapper = src.members['KtxIterableSort.sortedBy']!.path;
    final body = File(p.join(root.path, wrapper)).readAsStringSync();
    expect(
      () => SortProgram(
        Surface(
          root,
          edits: {
            wrapper: body.replaceFirst(
              'stableSortBy(result, selector);',
              'stableSortBy(result, selector, descending: true);',
            ),
          },
        ),
      ),
      throwsStateError,
    );
  });

  test('all binary key patterns through length nine, identity and ties', () {
    for (var n = 0; n <= 9; n++) {
      for (var mask = 0; mask < 1 << n; mask++) {
        final input = List.generate(
          n,
          (i) => _Item(mask & (1 << i) == 0 ? null : 0),
        );
        expect(input.sortedBy((row) => row.key), _expected(input));
        expect(
          KtxIterableSort(input).sortedByDescending((row) => row.key),
          _expected(input, descending: true),
        );
      }
    }
  });

  test(
    'every sorting entry point agrees at partial and complete run boundaries',
    () {
      final random = Random(7081);
      for (final n in [
        0,
        1,
        2,
        3,
        7,
        15,
        16,
        17,
        31,
        32,
        33,
        34,
        47,
        48,
        49,
        63,
        64,
        65,
        95,
        96,
        97,
        127,
        128,
        129,
        255,
        256,
        257,
        513,
        1025,
      ]) {
        final shared = _Item(1);
        final input = List<_Item>.generate(
          n,
          (i) => i % 11 == 0
              ? shared
              : _Item(i % 5 == 0 ? null : random.nextInt(9)),
          growable: false,
        );
        final saved = [...input];
        final asc = _expected(saved), desc = _expected(saved, descending: true);
        final seen = <_Item>[];
        final copy = input.sortedBy((row) {
          seen.add(row);
          return row.key;
        });
        expect(copy, asc);
        expect(identical(copy, input), isFalse);
        expect(seen, saved);
        expect(KtxIterableSort(input).sortedWith(_cmp), asc);
        expect(input.sorted(), asc);
        expect(input.sorted((x, y) => _cmp(y, x)), desc);
        expect(input.sortedDescending(), desc);
        expect(
          KtxIterableSort(input).sortedByDescending((row) => row.key),
          desc,
        );
        expect(compat.KtxIterableWithCollection(input).sortedWith(_cmp), asc);
        expect(
          compat.KtxIterableWithCollection(input)
              .sortedByDescending((row) => row.key),
          desc,
        );
        final destination = [_Item(0), _Item(null), _Item(0)];
        final all = _expected([...destination, ...saved]);
        // ignore: deprecated_member_use
        expect(identical(input.sortTo(destination, _cmp), destination), isTrue);
        expect(destination, all);
        expect(input, saved);
        expect([...input]..sortWith(_cmp), asc);
        expect([...input]..sortDescending(), desc);
        final inPlace = [...input];
        KtxListSort(inPlace).sortByDescending((row) => row.key);
        expect(inPlace, desc);
        final adapter = [...input];
        compat.KtxListWithCollection(adapter)
            .sortByDescending((row) => row.key);
        expect(adapter, desc);
        input.sortBy((row) => row.key);
        expect(input, asc);
      }
    },
  );

  test('throwing key comparison leaves the list intact, sortTo has already appended', () {
    final error = StateError('comparison');
    final items = List.generate(34, (i) => _Item(i % 5));
    final saved = [...items];
    final trace = <_Item>[];
    expect(
      () => items.sortBy((x) {
        trace.add(x);
        return _ThrowingKey(error);
      }),
      throwsA(same(error)),
    );
    expect(trace, saved);
    expect(items, saved);
    final first = _Item(-1);
    final destination = [first];
    expect(
      // ignore: deprecated_member_use
      () => items.sortTo(destination, (x, y) => throw error),
      throwsA(same(error)),
    );
    expect(items, saved);
    expect(destination, [first, ...saved]);
  });

  test('if a comparison or selector throws the original buffer is intact', () {
    final original = List.generate(35, (i) => _Item((23 * i) % 11));
    final error = StateError('callback');
    var count = 0;
    final _ = KtxIterableSort(original).sortedWith((x, y) {
      count++;
      return _cmp(x, y);
    });
    for (var stop = 0; stop < count; stop++) {
      final copy = [...original];
      var calls = 0;
      expect(
        () =>
            copy.sortWith((x, y) => calls++ == stop ? throw error : _cmp(x, y)),
        throwsA(same(error)),
      );
      expect(copy, original);
      expect(calls, stop + 1);
    }
    for (var stop = 0; stop < original.length; stop++) {
      final copy = [...original];
      final trace = <_Item>[];
      expect(
        () => copy.sortBy<int>((x) {
          trace.add(x);
          if (trace.length == stop + 1) throw error;
          return x.key;
        }),
        throwsA(same(error)),
      );
      expect(trace, original.take(stop + 1));
      expect(copy, original);
    }
  });
}
