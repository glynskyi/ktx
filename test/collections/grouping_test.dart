import 'dart:collection';

import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  final words = ['fig', 'apple', 'avocado', 'banana', 'feijoa'];

  test('can be constructed directly', () {
    final grouping = Grouping<String, int>(words, (e) => e.length);
    expect(grouping.eachCount(), {3: 1, 5: 1, 7: 1, 6: 2});
  });

  test('eachCount counts the elements of each group', () {
    expect(words.groupingBy((e) => e[0]).eachCount(), {'f': 2, 'a': 2, 'b': 1});
    expect(<String>[].groupingBy((e) => e[0]).eachCount(), isEmpty);
  });

  test('fold accumulates each group from the initial value', () {
    expect(
      words.groupingBy((e) => e[0]).fold(0, (total, e) => total + e.length),
      {'f': 9, 'a': 12, 'b': 6},
    );
  });

  test('fold can change the type', () {
    expect(
      words.groupingBy((e) => e[0]).fold('', (text, e) => '$text${e.length}'),
      {'f': '36', 'a': '57', 'b': '6'},
    );
  });

  test('reduce starts each group with its first element', () {
    expect(
      words
          .groupingBy((e) => e[0])
          .reduce((_, longest, e) => e.length > longest.length ? e : longest),
      {'f': 'feijoa', 'a': 'avocado', 'b': 'banana'},
    );
  });

  test('reduce passes the key', () {
    expect(
      [1, 2, 3, 4]
          .groupingBy((e) => e.isEven)
          .reduce((even, sum, e) => even ? sum + e : sum * e),
      {false: 3, true: 6},
    );
  });

  test('aggregate marks the first element of each group', () {
    final log = <String>[];
    final result = [1, 2, 3, 4].groupingBy((e) => e.isEven).aggregate<String>((
      key,
      text,
      e,
      first,
    ) {
      log.add('$key:$e:$first:$text');
      return first ? '$e' : '$text+$e';
    });
    expect(result, {false: '1+3', true: '2+4'});
    expect(log, [
      'false:1:true:null',
      'true:2:true:null',
      'false:3:false:1',
      'true:4:false:2',
    ]);
  });

  test('aggregate tells a null accumulator from a first element', () {
    final firsts = <bool>[];
    final result = [1, 2, 3].groupingBy((_) => 'all').aggregate<int?>((
      _,
      _,
      _,
      first,
    ) {
      firsts.add(first);
      return null;
    });
    expect(result, {'all': null});
    expect(firsts, [true, false, false]);
  });

  test('does not iterate the source until an operation runs', () {
    var iterated = false;
    final grouping = [1, 2, 3]
        .map((e) {
          iterated = true;
          return e;
        })
        .groupingBy((e) => e.isOdd);
    expect(iterated, isFalse);
    expect(grouping.eachCount(), {true: 2, false: 1});
    expect(iterated, isTrue);
  });

  test('empty input leaves every destination alone and calls nothing', () {
    final empty = <int>[].groupingBy<int>((_) => fail('key'));
    final map = {1: 2};
    expect(empty.eachCountTo(map), same(map));
    expect(empty.foldTo(map, 0, (_, _) => fail('fold')), same(map));
    expect(empty.reduceTo(map, (_, _, _) => fail('reduce')), same(map));
    expect(
      empty.aggregateTo(map, (_, _, _, _) => fail('aggregate')),
      same(map),
    );
    expect(
      empty.foldWithKeyTo(
        map,
        (_, _) => fail('seed'),
        (_, _, _) => fail('step'),
      ),
      same(map),
    );
    expect(map, {1: 2});
    expect(
      empty.foldWithKey<int>((_, _) => fail('seed'), (_, _, _) => fail('step')),
      isEmpty,
    );
  });

  test('eachCountTo continues across pages and preserves insertion order', () {
    final counts = {'b': 9, 'z': 4};
    for (final page in [words.take(2), words.skip(2)]) {
      expect(
        page.groupingBy((word) => word[0]).eachCountTo(counts),
        same(counts),
      );
    }
    expect(counts, {'b': 10, 'z': 4, 'f': 2, 'a': 2});
    expect(counts.keys, ['b', 'z', 'f', 'a']);
  });

  test('foldTo uses the seed only for missing keys, even with nulls', () {
    final totals = <String?, int?>{'a': null, null: 8};
    final input = <String?>['ant', 'bee', null, 'ape', 'bat'];
    final result = input
        .groupingBy((word) => word?[0])
        .foldTo<int?>(
          totals,
          10,
          (total, word) => (total ?? 0) + (word?.length ?? 1),
        );
    expect(result, same(totals));
    expect(totals, {'a': 6, null: 9, 'b': 16});
  });

  test('foldWithKey creates an independent accumulator for each key', () {
    final groups = words.groupingBy((word) => word[0]);
    final seeds = <(String, String)>[];
    final result = groups.foldWithKey((key, first) {
      seeds.add((key, first));
      return <int>[];
    }, (_, lengths, word) => lengths..add(word.length));
    expect(seeds, [('f', 'fig'), ('a', 'apple'), ('b', 'banana')]);
    expect(result, {
      'f': [3, 6],
      'a': [5, 7],
      'b': [6],
    });
    expect(result['f'], isNot(same(result['a'])));
  });

  test('foldWithKeyTo calls the selector just before the first update', () {
    final events = <String>[];
    final map = <int, int?>{1: null};
    final result = [3, 4, 5, 6]
        .groupingBy((x) {
          events.add('key $x');
          return x % 2;
        })
        .foldWithKeyTo<int?>(
          map,
          (key, first) {
            events.add('seed $key $first');
            return first * 10;
          },
          (key, previous, x) {
            events.add('step $key $previous $x');
            return x == 4 ? null : (previous ?? 0) + x;
          },
        );
    expect(result, same(map));
    expect(events, [
      'key 3',
      'step 1 null 3',
      'key 4',
      'seed 0 4',
      'step 0 40 4',
      'key 5',
      'step 1 3 5',
      'key 6',
      'step 0 null 6',
    ]);
    expect(map, {1: 8, 0: 6});
  });

  test('reduceTo skips the callback only for a new key', () {
    final map = <bool, int?>{true: null};
    final calls = <(bool, int?, int?)>[];
    final result = <int?>[2, 1, 3, 4].groupingBy((x) => x!.isEven).reduceTo(
      map,
      (key, acc, x) {
        calls.add((key, acc, x));
        return (acc ?? 10) - x!;
      },
    );
    expect(result, same(map));
    expect(calls, [(true, null, 2), (false, 1, 3), (true, 8, 4)]);
    expect(map, {true: 4, false: -2});
  });

  test(
    'aggregateTo distinguishes stored nulls and uses destination equality',
    () {
      final map = LinkedHashMap<String, int?>(
        equals: (a, b) => a.toLowerCase() == b.toLowerCase(),
        hashCode: (key) => key.toLowerCase().hashCode,
      )..['A'] = null;
      final calls = <(String, int?, bool)>[];
      final result = ['a', 'b', 'B', 'a'].groupingBy((s) => s).aggregateTo(
        map,
        (key, old, _, first) {
          calls.add((key, old, first));
          return first ? null : (old ?? 0) + 1;
        },
      );
      expect(result, same(map));
      expect(calls, [
        ('a', null, false),
        ('b', null, true),
        ('B', null, false),
        ('a', 1, false),
      ]);
      expect(map.keys, ['A', 'b']);
      expect(map.values, [2, 1]);
    },
  );

  test('record keys and values work in an existing map', () {
    final groups = [1, 2, 3].groupingBy((n) => (n.isOdd, 'key'));
    final counts = {(true, 'key'): 2};
    groups.eachCountTo(counts);
    expect(counts, {(true, 'key'): 4, (false, 'key'): 1});
    final totals = {(true, 'key'): (1, 5)};
    groups.foldTo(totals, (0, 0), (r, n) => (r.$1 + 1, r.$2 + n));
    expect(totals, {(true, 'key'): (3, 9), (false, 'key'): (1, 2)});
  });

  test('a failed update stops immediately and keeps completed writes', () {
    final error = StateError('stop');
    final reads = <int>[];
    final groups = Iterable.generate(5, (i) {
      reads.add(i);
      return i;
    }).groupingBy((i) => i % 2);
    final map = {0: 5};
    expect(
      () => groups.foldTo(map, 1, (sum, n) {
        if (n == 2) throw error;
        return sum + n;
      }),
      throwsA(same(error)),
    );
    expect(reads, [0, 1, 2]);
    expect(map, {0: 5, 1: 2});
    expect(
      () => words.groupingBy((s) => s[0]).eachCountTo(const <String, int>{}),
      throwsUnsupportedError,
    );
  });

  test('a throwing selector never inserts a partial initial value', () {
    final error = StateError('seed');
    final map = {'f': 4};
    expect(
      () => words
          .groupingBy((s) => s[0])
          .foldWithKeyTo(
            map,
            (_, _) => throw error,
            (_, value, s) => value + s.length,
          ),
      throwsA(same(error)),
    );
    expect(map, {'f': 7});
  });
}
