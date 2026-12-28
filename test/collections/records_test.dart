import 'dart:math';

import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

/// The functions that store elements treat records in their own way, because
/// storing a record is slow in a native build. The results must be the same as
/// for other elements.
void main() {
  // The numbers repeat, so the sorts have equal keys to keep in order.
  final numbers = List.generate(100, (index) => index * 37 % 10);
  final pairs = [
    for (final (index, number) in numbers.indexed) (number, index),
  ];
  final lazy = pairs.where((pair) => pair.$2 >= 0);
  int byNumber((int, int) a, (int, int) b) => a.$1.compareTo(b.$1);

  /// The pairs in the order of the number, then of the index.
  final ascending = [
    for (var number = 0; number < 10; number++)
      for (final pair in pairs)
        if (pair.$1 == number) pair,
  ];
  final descending = [
    for (var number = 9; number >= 0; number--)
      for (final pair in pairs)
        if (pair.$1 == number) pair,
  ];

  group('sorting records', () {
    test('returns a sorted copy and keeps equal elements in order', () {
      expect(pairs.sortedWith(byNumber), ascending);
      expect(pairs.sortedBy((pair) => pair.$1), ascending);
      expect(pairs.sortedByDescending((pair) => pair.$1), descending);
      expect(lazy.sortedBy((pair) => pair.$1), ascending);
      expect(pairs.first, (0, 0));
    });

    test('sorts in place', () {
      expect(pairs.toList()..sortWith(byNumber), ascending);
      expect(pairs.toList(growable: false)..sortWith(byNumber), ascending);
      expect(pairs.toList()..sortBy((pair) => pair.$1), ascending);
      expect(pairs.toList()..sortByDescending((pair) => pair.$1), descending);
    });

    test('leaves the list as it was when the comparator throws', () {
      final list = pairs.toList();
      expect(
        () => list.sortWith((a, b) => throw StateError('no order')),
        throwsStateError,
      );
      expect(list, pairs);
    });

    test('returns a list that can grow', () {
      expect(pairs.sortedWith(byNumber)..add((1, 1)), hasLength(101));
      expect([1, 2].zip(['a', 'b'])..add((3, 'c')), hasLength(3));
      expect([1, 2].zipWithNext()..add((3, 4)), hasLength(2));
    });
  });

  test('partition, slice and shuffled return records', () {
    final (small, large) = pairs.partition((pair) => pair.$1 < 5);
    expect(small, pairs.where((pair) => pair.$1 < 5));
    expect(large, pairs.where((pair) => pair.$1 >= 5));
    expect(pairs.slice([3, 0]), [pairs[3], pairs[0]]);
    expect(lazy.shuffled(Random(1)), unorderedEquals(pairs));
  });

  test('mapping to records', () {
    expect(['a', 'b'].mapIndexed((index, e) => (e, index)), [
      ('a', 0),
      ('b', 1),
    ]);
    expect(['a'].mapIndexedTo([('x', 9)], (index, e) => (e, index)), [
      ('x', 9),
      ('a', 0),
    ]);
    expect(
      ['1', 'x'].mapNotNullTo(
        [('0', 0)],
        (e) => switch (int.tryParse(e)) {
          null => null,
          final number => (e, number),
        },
      ),
      [('0', 0), ('1', 1)],
    );
    expect({'a': 1}.mapToList((key, value) => (value, key)), [(1, 'a')]);
    expect({'a': 1}.mapToListTo([(0, '')], (key, value) => (value, key)), [
      (0, ''),
      (1, 'a'),
    ]);
  });

  test('window and pair transforms read and return records', () {
    for (final input in [pairs, lazy]) {
      final ranges = input.windowedTransform(9, (w) => (w.first.$2, w.last.$2));
      expect(ranges, [for (var i = 0; i < 92; i++) (i, i + 8)]);
      expect(ranges..add((100, 101)), hasLength(93));
      expect(input.chunkedTransform(41, (w) => (w.first.$2, w.length)), [
        (0, 41),
        (41, 41),
        (82, 18),
      ]);
      expect(input.zipWithNextTransform((a, b) => (a.$2, b.$2)), [
        for (var i = 0; i < 99; i++) (i, i + 1),
      ]);
    }
    expect('abcd'.windowedTransform(2, (s) => (s[0], s[1])), [
      ('a', 'b'),
      ('b', 'c'),
      ('c', 'd'),
    ]);
  });

  test('unzip returns records that are inside the pairs', () {
    final (points, names) = [((1, 2), 'a'), ((3, 4), 'b')].unzip();
    expect(points, [(1, 2), (3, 4)]);
    expect(names, ['a', 'b']);
  });

  test('grouping records by a record', () {
    (bool, bool) key((int, int) pair) => (pair.$1.isEven, pair.$2 < 50);
    final groups = pairs.groupBy(key);
    expect(groups.keys, {for (final pair in pairs) key(pair)});
    for (final MapEntry(key: group, value: elements) in groups.entries) {
      expect(elements, pairs.where((pair) => key(pair) == group));
    }
    expect(
      pairs.groupingBy(key).eachCount(),
      groups.mapValues((_, elements) => elements.length),
    );
    expect(
      pairs.groupingBy(key).reduce((_, _, last) => last),
      groups.mapValues((_, elements) => elements.last),
    );
    expect(
      pairs.associateByTo({}, key),
      groups.mapValues((_, elements) => elements.last),
    );
    (int, int) swap((int, int) pair) => (pair.$2, pair.$1);
    final swapped = groups.mapValues((_, items) => items.map(swap).toList());
    final last = swapped.mapValues((_, items) => items.last);
    expect(lazy.groupByTransform(key, swap), swapped);
    expect(lazy.associateByTransform(key, swap), last);
    expect(lazy.associateByTransformTo({}, key, swap), last);
    expect(pairs.distinctBy(key), groups.values.map((e) => e.first));
  });

  test('a nullable record is a record too', () {
    final list = <(int, int)?>[(2, 0), null, (1, 0)];
    expect(list.sortedBy((pair) => pair?.$1), [null, (1, 0), (2, 0)]);
    expect(list.partition((pair) => pair == null).$2, [(2, 0), (1, 0)]);
  });
}
