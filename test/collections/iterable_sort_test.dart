import 'dart:math';
import 'dart:typed_data';

import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  group('sortedBy', () {
    test('sorts strings by length', () {
      final alphabet = ['Xi', 'Alpha', 'Beta'];
      expect(alphabet.sortedBy((symbol) => symbol.length), [
        'Xi',
        'Beta',
        'Alpha',
      ]);
    });

    test('leaves the source untouched and returns a new list', () {
      final alphabet = ['Xi', 'Alpha', 'Beta'];
      final sorted = alphabet.sortedBy((symbol) => symbol);
      expect(alphabet, ['Xi', 'Alpha', 'Beta']);
      expect(sorted, ['Alpha', 'Beta', 'Xi']);
      expect(sorted, isNot(same(alphabet)));
    });

    test('works on any iterable', () {
      expect({3, 1, 2}.sortedBy((e) => e), [1, 2, 3]);
      expect(Iterable.generate(3, (i) => 3 - i).sortedBy((e) => e), [1, 2, 3]);
    });

    test('orders a null selection first', () {
      expect(<String?>['b', null, 'a'].sortedBy((e) => e), [null, 'a', 'b']);
    });

    test('handles empty and single-element collections', () {
      expect(<int>[].sortedBy((e) => e), isEmpty);
      expect([1].sortedBy((e) => e), [1]);
    });
  });

  group('sortedByDescending', () {
    test('sorts strings descending by first symbol', () {
      final alphabet = ['Xi', 'Alpha', 'Beta'];
      expect(alphabet.sortedByDescending((symbol) => symbol[0]), [
        'Xi',
        'Beta',
        'Alpha',
      ]);
    });

    test('orders a null selection last', () {
      expect(<String?>['b', null, 'a'].sortedByDescending((e) => e), [
        'b',
        'a',
        null,
      ]);
    });
  });

  test('sortedWith uses the comparator', () {
    final order = compareBy<String>((e) => e.length).thenBy((e) => e);
    expect(['pear', 'kiwi', 'fig'].sortedWith(order), ['fig', 'kiwi', 'pear']);
  });

  test('sorted and sortedDescending use the natural order', () {
    final numbers = [3, 1, 2];
    expect(numbers.sorted(), [1, 2, 3]);
    expect(numbers.sortedDescending(), [3, 2, 1]);
    expect(numbers, [3, 1, 2]);
    expect(['b', 'a'].sorted(), ['a', 'b']);
    expect([1.5, 0.5].sorted(), isA<List<double>>());
  });

  group('max and min', () {
    test('return the extreme element', () {
      expect([3, 9, 2].max, 9);
      expect([3, 9, 2].min, 2);
      expect(['b', 'c', 'a'].max, 'c');
      expect([1.5, -2.0].min, -2.0);
      expect([DateTime(2020), DateTime(2026)].max, DateTime(2026));
    });

    test('keep the element type', () {
      final int largest = [3, 9, 2].max;
      expect(largest, 9);
    });

    test('order NaN above every other double', () {
      expect([1.0, double.nan, 2.0].max, isNaN);
      expect([1.0, double.nan, 2.0].min, 1.0);
    });

    test('throw on an empty collection', () {
      expect(() => <int>[].max, throwsStateError);
      expect(() => <int>[].min, throwsStateError);
    });

    test('OrNull variants return null on an empty collection', () {
      expect(<int>[].maxOrNull, isNull);
      expect(<int>[].minOrNull, isNull);
      expect([3, 9, 2].maxOrNull, 9);
      expect([3, 9, 2].minOrNull, 2);
    });
  });

  group('isSorted', () {
    test('accepts ascending order with equal neighbours', () {
      expect([1, 2, 2, 5].isSorted(), isTrue);
      expect([1, 3, 2].isSorted(), isFalse);
      expect(['a', 'b'].isSorted(), isTrue);
    });

    test('is true for an empty or single-element collection', () {
      expect(<int>[].isSorted(), isTrue);
      expect([1].isSorted(), isTrue);
      expect(<int>[].isSortedDescending(), isTrue);
    });

    test('isSortedDescending accepts descending order', () {
      expect([5, 2, 2, 1].isSortedDescending(), isTrue);
      expect([5, 1, 2].isSortedDescending(), isFalse);
    });

    test('isSortedBy compares the selected values', () {
      expect(['fig', 'pear', 'apple'].isSortedBy((e) => e.length), isTrue);
      expect(['pear', 'fig'].isSortedBy((e) => e.length), isFalse);
      expect(<String>[].isSortedBy((e) => e.length), isTrue);
    });

    test('isSortedBy treats null as the smallest value', () {
      expect(<int?>[null, 1, 2].isSortedBy((e) => e), isTrue);
      expect(<int?>[1, null].isSortedBy((e) => e), isFalse);
    });

    test('isSortedBy stops at the first pair out of order', () {
      var calls = 0;
      [3, 1, 2, 4, 5].isSortedBy((e) {
        calls++;
        return e;
      });
      expect(calls, 2);
    });

    test('isSortedByDescending compares the selected values', () {
      expect(
        ['apple', 'pear', 'fig'].isSortedByDescending((e) => e.length),
        isTrue,
      );
      expect(['fig', 'pear'].isSortedByDescending((e) => e.length), isFalse);
      expect(<int?>[2, 1, null].isSortedByDescending((e) => e), isTrue);
    });

    test('isSortedWith uses the comparator', () {
      final byLength = compareBy<String>((e) => e.length);
      expect(['fig', 'kiwi', 'pear', 'apple'].isSortedWith(byLength), isTrue);
      expect(['apple', 'fig'].isSortedWith(byLength), isFalse);
      expect(['apple', 'fig'].isSortedWith(byLength.reversed()), isTrue);
    });
  });

  test('sorted and isSorted accept an explicit comparator', () {
    final byLength = compareBy<String>((e) => e.length);
    expect(['pear', 'fig', 'apple'].sorted(byLength), ['fig', 'pear', 'apple']);
    expect(['fig', 'pear', 'apple'].isSorted(byLength), isTrue);
    expect(['fig', 'pear', 'apple'].isSorted(), isFalse);
  });

  group('stability', () {
    // Large enough that List.sort no longer uses insertion sort.
    final random = Random(42);
    final items = [
      for (var position = 0; position < 500; position++)
        (key: random.nextInt(5), position: position),
    ];

    void expectStable(
      List<({int key, int position})> sorted, {
      bool descending = false,
    }) {
      expect(sorted, hasLength(items.length));
      for (final (previous, next) in sorted.zipWithNext()) {
        if (previous.key == next.key) {
          expect(previous.position, lessThan(next.position));
        } else if (descending) {
          expect(previous.key, greaterThan(next.key));
        } else {
          expect(previous.key, lessThan(next.key));
        }
      }
    }

    test('sortedBy keeps equal elements in their original order', () {
      expectStable(items.sortedBy((e) => e.key));
    });

    test('sortedByDescending keeps equal elements in their original order', () {
      expectStable(items.sortedByDescending((e) => e.key), descending: true);
    });

    test('sortedWith keeps equal elements in their original order', () {
      expectStable(items.sortedWith((a, b) => a.key.compareTo(b.key)));
    });

    test('in-place sortBy keeps equal elements in their original order', () {
      final copy = [...items]..sortBy((e) => e.key);
      expectStable(copy);
      final descending = [...items]..sortByDescending((e) => e.key);
      expectStable(descending, descending: true);
    });
  });

  group('the sort algorithm', () {
    /// Sorts by key and then by position, which is what a stable sort gives.
    List<(int, int)> reference(List<(int, int)> items) =>
        [...items]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);

    List<(int, int)> randomItems(int length, Random random) => [
      for (var i = 0; i < length; i++) (random.nextInt(length ~/ 3 + 1), i),
    ];

    test('is right for every short length and around the run boundaries', () {
      final random = Random(1);
      for (final length in [
        for (var i = 0; i <= 70; i++) i,
        for (final edge in [128, 256, 512]) ...[edge - 1, edge, edge + 1],
      ]) {
        final items = randomItems(length, random);
        final expected = reference(items);
        expect(items.sortedBy((e) => e.$1), expected, reason: '$length items');
        expect(items.sortedWith((a, b) => a.$1 - b.$1), expected);
        expect([...items]..sortBy((e) => e.$1), expected);
        expect(
          items.sortedByDescending((e) => -e.$1),
          expected,
          reason: '$length items, descending',
        );
      }
    });

    test('is right for input that is already sorted, reversed or equal', () {
      final ascending = [for (var i = 0; i < 100; i++) i];
      expect(ascending.sorted(), ascending);
      expect(ascending.reversed.sorted(), ascending);
      expect(ascending.sortedDescending(), ascending.reversed);
      final equal = [for (var i = 0; i < 100; i++) (0, i)];
      expect(equal.sortedBy((e) => e.$1), equal);
    });

    test('calls the selector once for each element, in order', () {
      for (final length in [2, 16, 17, 100]) {
        final items = [for (var i = length; i > 0; i--) i];
        final seen = <int>[];
        items.sortedBy((e) => (e..let(seen.add)) % 7).let((_) {});
        expect(seen, items);
        seen.clear();
        [...items].sortByDescending((e) => (e..let(seen.add)) % 7);
        expect(seen, items);
      }
    });

    test('leaves the list as it was when the comparison throws', () {
      final list = [for (var i = 40; i > 0; i--) i];
      final copy = [...list];
      expect(
        () => list.sortBy<num>((e) => e == 5 ? throw StateError('5') : e),
        throwsStateError,
      );
      expect(list, copy);
    });

    test('sorts typed and fixed-length lists in place', () {
      final bytes = Uint8List.fromList([for (var i = 50; i > 0; i--) i]);
      bytes.sortBy((e) => e);
      expect(bytes, [for (var i = 1; i <= 50; i++) i]);
      final List<num> fixed = List<int>.generate(20, (i) => 20 - i)
        ..sortBy((e) => e);
      expect(fixed.first, 1);
      final fixedLength = List.generate(20, (i) => i, growable: false)
        ..sortDescending();
      expect(fixedLength.first, 19);
    });
  });

  group('a key of the type Comparable', () {
    // Rows of a table that is sorted by a column chosen while it runs.
    final rows = [
      {'name': 'Bob', 'age': 27},
      {'name': 'Ann', 'age': 31},
    ];
    final byName = [rows.last, rows.first];
    Comparable<dynamic> name(Map<String, Object> row) =>
        row['name']! as Comparable<dynamic>;

    test('sorts', () {
      expect(rows.sortedBy(name), byName);
      expect(rows.sortedByDescending(name), rows);
      expect([...rows]..sortBy(name), byName);
      expect([...rows]..sortByDescending(name), rows);
      expect(rows.isSortedBy(name), isFalse);
      expect(rows.isSortedByDescending(name), isTrue);
      expect(byName.binarySearchBy('Bob', name), 1);
    });

    test('works in comparators', () {
      expect(rows.sortedWith(compareBy(name)), byName);
      expect(rows.sortedWith(compareByDescending(name)), rows);
      expect(rows.sortedWith(compareByWith(naturalOrder(), name)), byName);
      expect(rows.sortedWith(compareByWith(reverseOrder(), name)), rows);
      final order = compareBy<Map<String, Object>>((_) => 0);
      expect(rows.sortedWith(order.thenBy(name)), byName);
      expect(rows.sortedWith(order.thenByDescending(name)), rows);
      expect(compareValues(name(rows.first), name(rows.last)), 1);
      expect(compareValuesBy(rows.first, rows.last, name), 1);
    });

    test('finds the largest and the smallest', () {
      expect(rows.maxBy(name), rows.first);
      expect(rows.minByOrNull(name), rows.last);
      expect(rows.maxOf(name), 'Bob');
      expect(rows.minOfOrNull(name), 'Ann');
    });

    test('can be generic', () {
      List<Map<String, Object>> sortTable<T>(
        Comparable<T> Function(Map<String, Object> row) column,
      ) => rows.sortedBy(column);
      expect(sortTable((row) => row['age']! as int), rows);
    });

    test('can be an element that implements Comparable without a type', () {
      final releases = [_Release(2), _Release(1)];
      expect(releases.sortedBy((e) => e).first.number, 1);
      expect(releases.maxBy((e) => e).number, 2);
    });
  });

  test('deprecated sortTo appends, sorts and returns the destination', () {
    final destination = <int>[5];
    final result = [3, 1].sortTo(destination, (a, b) => a.compareTo(b));
    expect(result, same(destination));
    expect(destination, [1, 3, 5]);
  });
}

class _Release implements Comparable<dynamic> {
  _Release(this.number);

  final int number;

  @override
  int compareTo(dynamic other) => number.compareTo((other as _Release).number);
}
