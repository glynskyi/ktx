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

  test('groupingBy creates a grouping with the key selector', () {
    final grouping = ['apple', 'avocado', 'banana'].groupingBy((e) => e[0]);
    expect(grouping, isA<Grouping<String, String>>());
    expect(grouping.keyOf('cherry'), 'c');
    expect(grouping.eachCount(), {'a': 2, 'b': 1});
  });
}
