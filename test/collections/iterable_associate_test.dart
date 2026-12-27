import 'dart:collection';

import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

typedef _Fruit = ({String kind, String color});

void main() {
  group('associate', () {
    test('builds a map from the produced pairs', () {
      expect(['fig', 'pear'].associate((e) => (e[0], e.length)), {
        'f': 3,
        'p': 4,
      });
    });

    test('lets the last pair win and keeps the first position', () {
      final map = ['fig', 'pear', 'feijoa'].associate((e) => (e[0], e));
      expect(map, {'f': 'feijoa', 'p': 'pear'});
      expect(map.keys, ['f', 'p']);
    });

    test('accepts pairs built with to', () {
      expect([1, 2].associate((e) => e.to('$e')), {1: '1', 2: '2'});
    });
  });

  group('associateBy', () {
    test('converts a list to a map', () {
      expect([1, 2, 3].associateBy((number) => number), {1: 1, 2: 2, 3: 3});
    });

    test('lets the last element win', () {
      expect(['fig', 'pear', 'kiwi'].associateBy((e) => e.length), {
        3: 'fig',
        4: 'kiwi',
      });
    });

    test('associateByTo adds to the destination', () {
      final destination = {0: 'zero'};
      final result = ['fig'].associateByTo(destination, (e) => e.length);
      expect(result, same(destination));
      expect(destination, {0: 'zero', 3: 'fig'});
    });
  });

  test('associateWith uses the elements as keys', () {
    expect(['fig', 'pear'].associateWith((e) => e.length), {
      'fig': 3,
      'pear': 4,
    });
    expect(<String>[].associateWith((e) => e.length), isEmpty);
  });

  group('groupBy', () {
    test('groups elements by key', () {
      const fruits = <_Fruit>[
        (kind: 'Apple', color: 'Green'),
        (kind: 'Pear', color: 'Green'),
        (kind: 'Apple', color: 'Red'),
      ];
      expect(fruits.groupBy((fruit) => fruit.kind), {
        'Apple': [
          (kind: 'Apple', color: 'Green'),
          (kind: 'Apple', color: 'Red'),
        ],
        'Pear': [(kind: 'Pear', color: 'Green')],
      });
    });

    test('keeps the order of the first appearance of each key', () {
      final groups = ['pear', 'fig', 'kiwi'].groupBy((e) => e.length);
      expect(groups.keys, [4, 3]);
      expect(groups[4], ['pear', 'kiwi']);
    });

    test('supports a null key', () {
      expect(['1', 'x', '2'].groupBy(int.tryParse), {
        1: ['1'],
        null: ['x'],
        2: ['2'],
      });
    });

    test('groupByTo adds to existing groups', () {
      final destination = {
        3: ['old'],
      };
      final result = ['fig', 'pear'].groupByTo(destination, (e) => e.length);
      expect(result, same(destination));
      expect(destination, {
        3: ['old', 'fig'],
        4: ['pear'],
      });
    });
  });

  group('transforming values while building maps', () {
    const fruits = <_Fruit>[
      (kind: 'Pear', color: 'Green'),
      (kind: 'Apple', color: 'Red'),
      (kind: 'Apple', color: 'Red'),
      (kind: 'Kiwi', color: 'Green'),
    ];
    String color(_Fruit fruit) => fruit.color;
    String kind(_Fruit fruit) => fruit.kind;

    test(
      'groupByTransform preserves key order, value order and duplicates',
      () {
        final groups = fruits.groupByTransform(color, kind);
        expect(groups.keys, ['Green', 'Red']);
        expect(groups, {
          'Green': ['Pear', 'Kiwi'],
          'Red': ['Apple', 'Apple'],
        });
      },
    );

    test('associateByTransform keeps the last value in the first position', () {
      final byColor = fruits.associateByTransform(color, kind);
      expect(byColor.keys, ['Green', 'Red']);
      expect(byColor, {'Green': 'Kiwi', 'Red': 'Apple'});
    });

    test('nullable keys and values survive both transformations', () {
      const rows = <(int?, String?)>[(null, 'a'), (1, null), (null, null)];
      final grouped = rows.groupByTransform((e) => e.$1, (e) => e.$2);
      final indexed = rows.associateByTransform((e) => e.$1, (e) => e.$2);
      expect(grouped, {
        null: ['a', null],
        1: [null],
      });
      expect(indexed, {null: null, 1: null});
    });

    test('empty input leaves supplied maps untouched', () {
      const empty = <_Fruit>[];
      final groups = {
        'Red': ['Cherry'],
      };
      final index = {'Red': 'Cherry'};
      expect(empty.groupByTransform(color, kind), isEmpty);
      expect(empty.associateByTransform(color, kind), isEmpty);
      expect(empty.groupByTransformTo(groups, color, kind), same(groups));
      expect(empty.associateByTransformTo(index, color, kind), same(index));
      expect(groups, {
        'Red': ['Cherry'],
      });
      expect(index, {'Red': 'Cherry'});
    });

    test('groupByTransformTo appends to existing lists in place', () {
      final red = ['Cherry'];
      final groups = {'Red': red};
      expect(fruits.groupByTransformTo(groups, color, kind), same(groups));
      expect(groups.keys, ['Red', 'Green']);
      expect(groups['Red'], same(red));
      expect(red, ['Cherry', 'Apple', 'Apple']);
      groups['Green']!.add('Lime');
      expect(groups['Green'], ['Pear', 'Kiwi', 'Lime']);
    });

    test('associateByTransformTo replaces only the keys it encounters', () {
      final index = {'Yellow': 'Lemon', 'Green': 'Lime'};
      expect(fruits.associateByTransformTo(index, color, kind), same(index));
      expect(index.keys, ['Yellow', 'Green', 'Red']);
      expect(index, {'Yellow': 'Lemon', 'Green': 'Kiwi', 'Red': 'Apple'});
    });

    test('both destinations use their own key equality', () {
      int compare(String a, String b) =>
          a.toLowerCase().compareTo(b.toLowerCase());
      final groups = SplayTreeMap<String, List<String>>(compare)
        ..['green'] = ['Lime'];
      final index = SplayTreeMap<String, String>(compare)..['green'] = 'Lime';
      fruits.groupByTransformTo(groups, color, kind);
      fruits.associateByTransformTo(index, color, kind);
      expect(groups, hasLength(2));
      expect(groups['GREEN'], ['Lime', 'Pear', 'Kiwi']);
      expect(index, hasLength(2));
      expect(index['GREEN'], 'Kiwi');
    });

    for (final group in [true, false]) {
      final name = group ? 'groupByTransform' : 'associateByTransform';
      test('$name reads once and selects the key before the value', () {
        final trace = <String>[];
        Iterable<int> source() sync* {
          trace.add('start');
          yield 1;
          yield 2;
        }

        int key(int n) {
          trace.add('key $n');
          return 0;
        }

        String value(int n) {
          trace.add('value $n');
          return '$n';
        }

        if (group) {
          expect(source().groupByTransform(key, value), {
            0: ['1', '2'],
          });
        } else {
          expect(source().associateByTransform(key, value), {0: '2'});
        }
        expect(trace, ['start', 'key 1', 'value 1', 'key 2', 'value 2']);
      });

      test('$name stops before the transform if key selection fails', () {
        String fail(_Fruit _) => throw StateError('missing key');
        String unreachable(_Fruit _) => throw ArgumentError();
        expect(
          () => group
              ? fruits.groupByTransform(fail, unreachable)
              : fruits.associateByTransform(fail, unreachable),
          throwsStateError,
        );
      });
    }

    test('a throwing transform leaves previous writes in the destination', () {
      final groups = <String, List<String>>{};
      final index = <String, String>{};
      String value(_Fruit f) =>
          f.color == 'Red' ? throw StateError('bad fruit') : f.kind;
      expect(
        () => fruits.groupByTransformTo(groups, color, value),
        throwsStateError,
      );
      expect(groups, {
        'Green': ['Pear'],
        'Red': <String>[],
      });
      expect(
        () => fruits.associateByTransformTo(index, color, value),
        throwsStateError,
      );
      expect(index, {'Green': 'Pear'});
    });
  });

  test('groupingBy creates a grouping with the key selector', () {
    final grouping = ['apple', 'avocado', 'banana'].groupingBy((e) => e[0]);
    expect(grouping, isA<Grouping<String, String>>());
    expect(grouping.keyOf('cherry'), 'c');
    expect(grouping.eachCount(), {'a': 2, 'b': 1});
  });
}
