import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  group('mapIndexed', () {
    test('passes the index and the element', () {
      final fruits = ['Apple', 'Pear', 'Orange'];
      expect(fruits.mapIndexed((index, fruit) => '${index + 1}: $fruit'), [
        '1: Apple',
        '2: Pear',
        '3: Orange',
      ]);
    });

    test('returns an empty list for an empty collection', () {
      expect(<int>[].mapIndexed((index, e) => index + e), isEmpty);
    });

    test('mapIndexedTo appends to the destination', () {
      final destination = ['x'];
      final result = ['a', 'b'].mapIndexedTo(destination, (i, e) => '$i$e');
      expect(result, same(destination));
      expect(destination, ['x', '0a', '1b']);
    });
  });

  group('mapNotNull', () {
    test('drops null results', () {
      expect(['1', 'x', '3'].mapNotNull(int.tryParse), [1, 3]);
    });

    test('has a non-nullable element type', () {
      expect(['1'].mapNotNull(int.tryParse), isA<List<int>>());
    });

    test('mapNotNullTo appends to the destination', () {
      final destination = <int>[0];
      final result = ['1', 'x'].mapNotNullTo(destination, int.tryParse);
      expect(result, same(destination));
      expect(destination, [0, 1]);
    });

    test('mapIndexedNotNull drops null results', () {
      expect(
        ['a', 'b', 'c'].mapIndexedNotNull((i, e) => i.isEven ? '$i$e' : null),
        ['0a', '2c'],
      );
    });
  });

  test('flatMapIndexed joins the produced collections', () {
    expect(['a', 'b', 'c'].flatMapIndexed((i, e) => List.filled(i, e)), [
      'b',
      'c',
      'c',
    ]);
  });

  test('flatten joins nested collections', () {
    expect(
      [
        [1, 2],
        <int>[],
        [3],
      ].flatten(),
      [1, 2, 3],
    );
    expect(<List<int>>[].flatten(), isEmpty);
  });

  test('filterNot keeps the elements that fail the predicate', () {
    expect([1, 2, 3, 4].filterNot((e) => e.isEven), [1, 3]);
  });

  test('filterIndexed passes the index', () {
    expect(['a', 'b', 'c'].filterIndexed((index, _) => index != 1), ['a', 'c']);
  });

  group('zip', () {
    test('pairs elements with the same index', () {
      expect(['Ann', 'Bob'].zip([31, 27]), [('Ann', 31), ('Bob', 27)]);
    });

    test('stops at the shorter collection', () {
      expect([1, 2, 3].zip(['a']), [(1, 'a')]);
      expect([1].zip(['a', 'b', 'c']), [(1, 'a')]);
      expect(<int>[].zip(['a']), isEmpty);
    });

    test('can be destructured in a loop', () {
      final lines = [
        for (final (name, age) in ['Ann', 'Bob'].zip([31, 27])) '$name:$age',
      ];
      expect(lines, ['Ann:31', 'Bob:27']);
    });

    test('zipWith applies the transform', () {
      final kinds = ['Apple', 'Pear', 'Apricot'];
      final colors = ['Red', 'Green', 'Orange'];
      expect(kinds.zipWith(colors, (kind, color) => '$color $kind'), [
        'Red Apple',
        'Green Pear',
        'Orange Apricot',
      ]);
      expect([1, 2, 3].zipWith([10, 20], (a, b) => a + b), [11, 22]);
    });
  });

  group('zipWithNext', () {
    test('pairs adjacent elements', () {
      expect([1, 2, 3].zipWithNext(), [(1, 2), (2, 3)]);
    });

    test('is empty for fewer than two elements', () {
      expect(<int>[].zipWithNext(), isEmpty);
      expect([1].zipWithNext(), isEmpty);
    });
  });

  group('zipWithNextTransform', () {
    test('calls once per adjacent pair in order, preserving nulls', () {
      final calls = <(int?, int?)>[];
      final List<int?> result = [2, null, 2, 5].zipWithNextTransform((a, b) {
        calls.add((a, b));
        return a == null || b == null ? null : b - a;
      });
      expect(calls, [(2, null), (null, 2), (2, 5)]);
      expect(result, [null, null, 3]);
    });

    test('needs two elements before calling the transform', () {
      for (final input in [
        <int>[],
        [1],
      ]) {
        expect(input.zipWithNextTransform((a, b) => fail('no pair')), isEmpty);
      }
    });

    test('reads a lazy source once and stops on a callback error', () {
      final reads = <int>[];
      final input = [1, 4, 9, 16].map((x) {
        reads.add(x);
        return x;
      });
      final failure = StateError('stop');
      expect(
        () => input.zipWithNextTransform((a, b) {
          if (a == 4) throw failure;
          return b - a;
        }),
        throwsA(same(failure)),
      );
      expect(reads, [1, 4, 9]);
    });
  });

  group('unzip and toMap', () {
    test('unzip splits pairs into two lists', () {
      final (names, ages) = [('Ann', 31), ('Bob', 27)].unzip();
      expect(names, ['Ann', 'Bob']);
      expect(ages, [31, 27]);
    });

    test('unzip reverses zip', () {
      final (letters, numbers) = ['a', 'b'].zip([1, 2]).unzip();
      expect(letters, ['a', 'b']);
      expect(numbers, [1, 2]);
    });

    test('toMap builds a map and the last pair wins', () {
      expect([('a', 1), ('b', 2), ('a', 3)].toMap(), {'a': 3, 'b': 2});
    });
  });

  group('chunked', () {
    test('splits into lists of the given size', () {
      expect([1, 2, 3, 4, 5].chunked(2), [
        [1, 2],
        [3, 4],
        [5],
      ]);
      expect([1, 2, 3, 4].chunked(2), [
        [1, 2],
        [3, 4],
      ]);
    });

    test('handles a size larger than the collection and empty input', () {
      expect([1, 2].chunked(5), [
        [1, 2],
      ]);
      expect(<int>[].chunked(3), isEmpty);
    });

    test('works on a lazy iterable', () {
      expect(Iterable.generate(5, (i) => i).chunked(4), [
        [0, 1, 2, 3],
        [4],
      ]);
    });

    test('rejects a non-positive size', () {
      expect(() => [1].chunked(0), throwsArgumentError);
      expect(() => [1].chunked(-1), throwsArgumentError);
    });

    test('returns copies, not views', () {
      final source = [1, 2, 3];
      final chunks = source.chunked(2);
      chunks.first[0] = 99;
      expect(source, [1, 2, 3]);
    });
  });

  group('windowed', () {
    test('slides one element at a time by default', () {
      expect([1, 2, 3, 4].windowed(2), [
        [1, 2],
        [2, 3],
        [3, 4],
      ]);
    });

    test('drops partial windows by default', () {
      expect([1, 2, 3, 4, 5].windowed(3, step: 2), [
        [1, 2, 3],
        [3, 4, 5],
      ]);
      expect([1, 2].windowed(3), isEmpty);
    });

    test('keeps partial windows on request', () {
      expect([1, 2, 3, 4, 5].windowed(3, partialWindows: true), [
        [1, 2, 3],
        [2, 3, 4],
        [3, 4, 5],
        [4, 5],
        [5],
      ]);
      expect([1, 2, 3, 4].windowed(3, step: 2, partialWindows: true), [
        [1, 2, 3],
        [3, 4],
      ]);
    });

    test('accepts the largest size', () {
      // The largest int, which must not overflow when an index is added to it.
      const largest = -1 >>> 1;
      expect([1, 2, 3].windowed(largest, partialWindows: true), [
        [1, 2, 3],
        [2, 3],
        [3],
      ]);
      expect([1, 2, 3].windowed(largest), isEmpty);
      expect([1, 2, 3].chunked(largest), [
        [1, 2, 3],
      ]);
    });

    test('supports a step larger than the size', () {
      expect([1, 2, 3, 4, 5, 6, 7].windowed(2, step: 3), [
        [1, 2],
        [4, 5],
      ]);
    });

    test('rejects a non-positive size or step', () {
      expect(() => [1].windowed(0), throwsArgumentError);
      expect(() => [1].windowed(1, step: 0), throwsArgumentError);
    });
  });

  group('chunkedTransform and windowedTransform', () {
    test('lists and lazy iterables agree with explicit slices', () {
      for (final length in [0, 1, 2, 5, 17, 41]) {
        final items = List.generate(length, (i) => i % 4 == 0 ? null : i);
        for (final input in [items, items.where((_) => true)]) {
          for (final size in [1, 2, 3, 8, 11, 42]) {
            expect(input.chunkedTransform(size, (w) => w.toList()), [
              for (var i = 0; i < length; i += size)
                items.sublist(i, min(i + size, length)),
            ]);
            for (final step in [1, 2, 3, 7, 11, 42]) {
              for (final partial in [true, false]) {
                final windows = input.windowedTransform(
                  size,
                  (w) => w.toList(),
                  step: step,
                  partialWindows: partial,
                );
                expect(
                  windows,
                  [
                    for (var i = 0; i < length; i += step)
                      if (partial || i + size <= length)
                        items.sublist(i, min(i + size, length)),
                  ],
                  reason:
                      'length=$length size=$size step=$step partial=$partial',
                );
              }
            }
          }
        }
      }
    });

    test('numeric folds match fresh slices even after a non-finite value', () {
      void checkNumber(num actual, num expected) {
        expect(actual, expected.isNaN ? isNaN : equals(expected));
        expect(actual is int, expected is int);
        if (expected == 0) expect(actual.isNegative, expected.isNegative);
      }

      void check<T extends num>(List<T> items) {
        for (final input in [items, items.where((_) => true)]) {
          for (final step in [1, 2, 5]) {
            final results = input.windowedTransform(
              3,
              (w) => (w.sum, w.average, w.sumOf((x) => x / 2)),
              step: step,
              partialWindows: true,
            );
            expect(results, hasLength((items.length + step - 1) ~/ step));
            for (final (i, result) in results.indexed) {
              final start = i * step;
              final slice = items.sublist(start, min(start + 3, items.length));
              checkNumber(result.$1, slice.sum);
              checkNumber(result.$2, slice.average);
              checkNumber(result.$3, slice.sumOf((x) => x / 2));
            }
          }
        }
      }

      check([-1 >>> 1, 1, 9, -3, 0, 7]);
      check(<num>[1, 1.5, 2, double.nan, 3, 4, -0.0]);
      check(
        Float64List.fromList([
          1e30,
          1,
          -1e30,
          3,
          double.infinity,
          double.negativeInfinity,
          4,
          5,
          -0.0,
        ]),
      );
    });

    test('fold and sumOf visit only the current range in order', () {
      final values = ['a', 'bb', 'ccc', 'd'];
      for (final input in [values, values.map((value) => value)]) {
        final seen = <String>[];
        final results = input.windowedTransform(
          3,
          (w) {
            final joined = w.fold('!', (s, item) => '$s$item');
            final sum = w.sumOf((item) {
              seen.add(item);
              return item.length;
            });
            return (joined, sum);
          },
          step: 2,
          partialWindows: true,
        );
        expect(results, [('!abbccc', 6), ('!cccd', 4)]);
        expect(seen, ['a', 'bb', 'ccc', 'ccc', 'd']);

        seen.clear();
        final failure = StateError('stop');
        expect(
          () => input.windowedTransform(
            3,
            (w) => w.sumOf((item) {
              seen.add(item);
              if (item == 'bb') throw failure;
              return item.length;
            }),
          ),
          throwsA(same(failure)),
        );
        expect(seen, ['a', 'bb']);
      }
    });

    test('buffered windows have independent iterators across wraparound', () {
      final items = List.generate(40, (i) => i % 5 == 0 ? null : i);
      var start = 0;
      final copies = items.where((_) => true).windowedTransform(7, (w) {
        final outer = w.iterator;
        expect(outer.moveNext(), isTrue);
        expect(outer.current, items[start++]);
        final copy = [for (final item in w) item];
        expect([for (; outer.moveNext();) outer.current], copy.skip(1));
        return copy;
      }, partialWindows: true);
      expect(copies, items.windowed(7, partialWindows: true));
    });

    test('the view is read-only and a copy survives the next call', () {
      final items = [1, 2, 3];
      for (final input in [items, items.map((i) => i)]) {
        final copies = input.windowedTransform(2, (w) {
          expect(() => w[0] = 9, throwsUnsupportedError);
          expect(() => w.clear(), throwsUnsupportedError);
          expect(() => w[-1], throwsRangeError);
          expect(() => w[w.length], throwsRangeError);
          expect(w.cast<num>(), [w.first, w.last]);
          return w.toList();
        });
        copies.first[1] = 9;
        expect(copies.last, [2, 3]);
        expect(items, [1, 2, 3]);
      }
    });

    test('transforms as windows fill and drains the tail in order', () {
      final events = <String>[];
      final input = [1, 2, 3, 4].map((x) {
        events.add('read $x');
        return x;
      });
      final List<int?> result = input.windowedTransform(3, (w) {
        events.add(w.join());
        return w.length == 3 ? w.sum : null;
      }, partialWindows: true);
      expect(result, [6, 9, null, null]);
      expect(events, [
        'read 1',
        'read 2',
        'read 3',
        '123',
        'read 4',
        '234',
        '34',
        '4',
      ]);
    });

    test('a failing transform does not read ahead or start another batch', () {
      final failure = StateError('stop');
      final reads = <int>[];
      final input = Iterable.generate(6, (i) {
        reads.add(i);
        return i;
      });
      expect(
        () => input.chunkedTransform(2, (_) => throw failure),
        throwsA(same(failure)),
      );
      expect(reads, [0, 1]);
      var calls = 0;
      expect(
        () => [1, 2, 3].windowedTransform(2, (_) {
          calls++;
          throw failure;
        }),
        throwsA(same(failure)),
      );
      expect(calls, 1);
    });

    test('accepts the largest size and step without preallocating', () {
      const largest = -1 >>> 1;
      final items = [1, 2, 3];
      for (final input in [items, items.map((i) => i)]) {
        expect(input.chunkedTransform(largest, (w) => w.sum), [6]);
        expect(input.windowedTransform(largest, (w) => w.sum), isEmpty);
        expect(
          input.windowedTransform(largest, (w) => w.sum, partialWindows: true),
          [6, 5, 3],
        );
        expect(input.windowedTransform(2, (w) => w.sum, step: largest), [3]);
      }
    });

    test('rejects invalid arguments before reading or transforming', () {
      for (final input in [
        <int>[],
        [1].map<int>((i) => fail('read')),
      ]) {
        for (final wrong in [0, -1]) {
          expect(
            () => input.chunkedTransform(wrong, (_) => fail('called')),
            throwsArgumentError,
          );
          expect(
            () => input.windowedTransform(wrong, (_) => fail('called')),
            throwsArgumentError,
          );
          expect(
            () =>
                input.windowedTransform(1, (_) => fail('called'), step: wrong),
            throwsArgumentError,
          );
        }
      }
    });
  });

  group('partition', () {
    test('splits by the predicate and keeps the order', () {
      final (even, odd) = [1, 2, 3, 4, 5].partition((e) => e.isEven);
      expect(even, [2, 4]);
      expect(odd, [1, 3, 5]);
    });

    test('exposes the halves as first and second', () {
      final halves = <int>[].partition((e) => e.isEven);
      expect(halves.first, isEmpty);
      expect(halves.second, isEmpty);
    });
  });

  test('distinctBy keeps the first element of each key', () {
    expect(
      ['apple', 'avocado', 'banana', 'blueberry'].distinctBy((e) => e[0]),
      ['apple', 'banana'],
    );
    expect(<String>[].distinctBy((e) => e.length), isEmpty);
  });

  group('onEach', () {
    test('calls the action and returns the same list', () {
      final seen = <int>[];
      final list = [1, 2, 3];
      final List<int> result = list.onEach(seen.add);
      expect(result, same(list));
      expect(seen, [1, 2, 3]);
    });

    test('keeps the static type of a set', () {
      final seen = <String>[];
      final set = {'a', 'b'};
      final Set<String> result = set.onEach(seen.add);
      expect(result, same(set));
      expect(seen, ['a', 'b']);
      final Set<String> indexed = set.onEachIndexed((i, e) => seen.add('$i$e'));
      expect(indexed, same(set));
      expect(seen, ['a', 'b', '0a', '1b']);
    });

    test('computes a lazy iterable once', () {
      var next = 0;
      final lazy = ['a', 'b'].map((e) => '$e${next++}');
      final seen = <String>[];
      final Iterable<String> result = lazy.onEach(seen.add);
      expect(seen, ['a0', 'b1']);
      expect(result.toList(), ['a0', 'b1']);
      expect(result.toList(), ['a0', 'b1']);
      expect(next, 2);

      final indexed = lazy.onEachIndexed((index, e) => seen.add('$index$e'));
      expect(seen, ['a0', 'b1', '0a2', '1b3']);
      expect(indexed.toList(), ['a2', 'b3']);
      expect(next, 4);
    });

    test('returns a collection that holds its elements itself', () {
      final Iterable<int> list = [1];
      final Iterable<int> set = {1};
      final Iterable<int> queue = Queue.of([1]);
      for (final collection in [list, set, queue]) {
        expect(collection.onEach((_) {}), same(collection));
        expect(collection.onEachIndexed((_, _) {}), same(collection));
      }
    });

    test('onEachIndexed passes the index', () {
      final seen = <String>[];
      final list = ['a', 'b'];
      final List<String> result = list.onEachIndexed(
        (index, e) => seen.add('$index$e'),
      );
      expect(result, same(list));
      expect(seen, ['0a', '1b']);
    });
  });

  test('forEachIndexed passes the index', () {
    final seen = <String>[];
    ['a', 'b'].forEachIndexed((index, e) => seen.add('$index$e'));
    expect(seen, ['0a', '1b']);
  });

  group('fold and reduce variants', () {
    test('foldIndexed passes the index', () {
      expect([10, 20, 30].foldIndexed(0, (i, sum, e) => sum + i * e), 80);
      expect(<int>[].foldIndexed('x', (i, text, e) => '$text$e'), 'x');
    });

    test('reduceIndexed starts with index 1', () {
      final indices = <int>[];
      final result = [1, 2, 3].reduceIndexed((index, sum, e) {
        indices.add(index);
        return sum + index * e;
      });
      expect(indices, [1, 2]);
      expect(result, 9);
    });

    test('reduceIndexed returns a single element untouched', () {
      expect([7].reduceIndexed((_, _, _) => fail('not called')), 7);
    });

    test('reduceIndexed throws on an empty collection', () {
      expect(() => <int>[].reduceIndexed((_, a, b) => a + b), throwsStateError);
    });

    test('reduceOrNull returns null on an empty collection', () {
      expect(<int>[].reduceOrNull((a, b) => a + b), isNull);
      expect([1, 2, 3].reduceOrNull((a, b) => a + b), 6);
    });

    test('runningFold starts with the initial value', () {
      expect([1, 2, 3].runningFold(0, (sum, e) => sum + e), [0, 1, 3, 6]);
      expect(<int>[].runningFold(5, (sum, e) => sum + e), [5]);
    });

    test('scan is the same as runningFold', () {
      expect(['a', 'b'].scan('>', (text, e) => '$text$e'), ['>', '>a', '>ab']);
    });

    test('runningReduce starts with the first element', () {
      expect([1, 2, 3].runningReduce((sum, e) => sum + e), [1, 3, 6]);
      expect(<int>[].runningReduce((sum, e) => sum + e), isEmpty);
      expect([4].runningReduce((sum, e) => sum + e), [4]);
    });
  });

  group('indexed fold and reduce variants', () {
    test('reduceIndexedOrNull reads the collection once', () {
      final numbers = _ReadOnce([1, 2, 3]);
      expect(numbers.reduceIndexedOrNull((i, acc, e) => acc + e), 6);
    });

    test('reduceIndexedOrNull returns null on an empty collection', () {
      expect(<int>[].reduceIndexedOrNull((i, acc, e) => acc + e), isNull);
      expect([1, 2, 3].reduceIndexedOrNull((i, acc, e) => acc + i * e), 9);
    });

    test('runningFoldIndexed starts with the initial value', () {
      expect(['a', 'b'].runningFoldIndexed('', (i, acc, e) => '$acc$i$e'), [
        '',
        '0a',
        '0a1b',
      ]);
      expect(<int>[].runningFoldIndexed(7, (i, acc, e) => acc + e), [7]);
    });

    test('scanIndexed is the same as runningFoldIndexed', () {
      expect([5, 5, 5].scanIndexed(0, (i, acc, e) => acc + i * e), [
        0,
        0,
        5,
        15,
      ]);
    });

    test('runningReduceIndexed starts with the first element, index 1', () {
      final indices = <int>[];
      final result = [1, 2, 3].runningReduceIndexed((i, acc, e) {
        indices.add(i);
        return acc + i * e;
      });
      expect(result, [1, 3, 9]);
      expect(indices, [1, 2]);
      expect(<int>[].runningReduceIndexed((i, acc, e) => acc + e), isEmpty);
    });
  });

  test('toMap builds a map from entries and the last entry wins', () {
    final prices = {'tea': 3, 'soup': 7, 'cake': 4};
    final cheap = prices.entries.where((e) => e.value < 5).toMap();
    expect(cheap, {'tea': 3, 'cake': 4});
    expect(const [MapEntry('a', 1), MapEntry('a', 2)].toMap(), {'a': 2});
    expect(const <MapEntry<String, int>>[].toMap(), isEmpty);
  });

  group('random access', () {
    test('shuffled returns a permutation and leaves the source alone', () {
      final source = [1, 2, 3, 4, 5];
      final result = source.shuffled(Random(7));
      expect(source, [1, 2, 3, 4, 5]);
      expect(result, unorderedEquals(source));
      expect(result, isNot(same(source)));
    });

    test('shuffled is reproducible with a seeded generator', () {
      final source = List.generate(20, (i) => i);
      expect(source.shuffled(Random(1)), source.shuffled(Random(1)));
    });

    test('random returns an element of the collection', () {
      final source = {'a', 'b', 'c'};
      for (var i = 0; i < 20; i++) {
        expect(source, contains(source.random()));
      }
      expect(['only'].random(Random(3)), 'only');
    });

    test('random throws on an empty collection', () {
      expect(() => <int>[].random(), throwsStateError);
    });

    test('randomOrNull returns null on an empty collection', () {
      expect(<int>[].randomOrNull(), isNull);
      expect([5].randomOrNull(Random(3)), 5);
    });
  });

  group('empty and null handling', () {
    test('ifEmpty returns the default only when empty', () {
      final List<String> fallback = <String>[].ifEmpty(() => ['none']);
      expect(fallback, ['none']);
      final list = ['a'];
      expect(list.ifEmpty(() => fail('not called')), same(list));
    });

    test('ifEmpty keeps the type of a set and of an iterable', () {
      final Set<int> fallbackSet = <int>{}.ifEmpty(() => {0});
      expect(fallbackSet, {0});
      final set = {1};
      expect(set.ifEmpty(() => fail('not called')), same(set));
      final Iterable<int> lazy = <int>[].where((e) => e > 0).ifEmpty(() => [0]);
      expect(lazy, [0]);
      final some = [1].map((e) => e);
      expect(some.ifEmpty(() => fail('not called')), same(some));
    });

    test('orEmpty replaces null with an empty collection', () {
      List<int>? list;
      Set<int>? set;
      Iterable<int>? iterable;
      final List<int> safeList = list.orEmpty();
      final Set<int> safeSet = set.orEmpty();
      final Iterable<int> safeIterable = iterable.orEmpty();
      expect(safeList, isEmpty);
      expect(safeSet, isEmpty);
      expect(safeIterable, isEmpty);
    });

    test('orEmpty returns a non-null receiver unchanged', () {
      final list = _nullable([1]);
      final set = _nullable({1});
      final iterable = _nullable([1].map((e) => e));
      expect(list.orEmpty(), same(list));
      expect(set.orEmpty(), same(set));
      expect(iterable.orEmpty(), same(iterable));
    });

    test('isNullOrEmpty is true for null and for empty', () {
      List<int>? missing;
      expect(missing.isNullOrEmpty(), isTrue);
      expect(<int>[].isNullOrEmpty(), isTrue);
      expect([1].isNullOrEmpty(), isFalse);
    });
  });
}

/// Hides from flow analysis that [value] is not null.
T? _nullable<T>(T value) => value;

/// A collection whose elements can be read only once.
class _ReadOnce<T> extends Iterable<T> {
  _ReadOnce(Iterable<T> elements) : iterator = elements.iterator;

  @override
  final Iterator<T> iterator;
}
