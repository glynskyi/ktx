import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  group('compareValues', () {
    test('uses the natural order', () {
      expect(compareValues(1, 2), isNegative);
      expect(compareValues('b', 'a'), isPositive);
      expect(compareValues(2, 2), 0);
    });

    test('compares ints with doubles', () {
      expect(compareValues<num>(1, 1.5), isNegative);
    });

    test('orders null before any value', () {
      expect(compareValues<num>(null, 0), -1);
      expect(compareValues<num>(0, null), 1);
      expect(compareValues<num>(null, null), 0);
    });
  });

  group('compareBy', () {
    test('orders by the selected value', () {
      final words = ['pear', 'fig', 'apple']
        ..sort(compareBy((word) => word.length));
      expect(words, ['fig', 'pear', 'apple']);
    });

    test('orders a null selection first', () {
      final values = <int?>[2, null, 1]..sort(compareBy((value) => value));
      expect(values, [null, 1, 2]);
    });
  });

  group('compareByDescending', () {
    test('orders by the selected value, largest first', () {
      final words = ['pear', 'fig', 'apple']
        ..sort(compareByDescending((word) => word.length));
      expect(words, ['apple', 'pear', 'fig']);
    });

    test('orders a null selection last', () {
      final values = <int?>[2, null, 1]
        ..sort(compareByDescending((value) => value));
      expect(values, [2, 1, null]);
    });
  });

  test('naturalOrder sorts ascending', () {
    expect([3, 1, 2]..sort(naturalOrder()), [1, 2, 3]);
    expect(['b', 'a']..sort(naturalOrder()), ['a', 'b']);
  });

  test('reverseOrder sorts descending', () {
    expect([3, 1, 2]..sort(reverseOrder()), [3, 2, 1]);
  });

  test('nullsFirst puts null before other values', () {
    final values = <int?>[3, null, 1, null]..sort(nullsFirst(naturalOrder()));
    expect(values, [null, null, 1, 3]);
  });

  test('nullsLast puts null after other values', () {
    final values = <int?>[3, null, 1, null]..sort(nullsLast(naturalOrder()));
    expect(values, [1, 3, null, null]);
  });

  group('Comparator', () {
    test('thenBy breaks ties with a second selector', () {
      final order = compareBy<String>((w) => w.length).thenBy((w) => w);
      expect(['pear', 'kiwi', 'fig', 'date']..sort(order), [
        'fig',
        'date',
        'kiwi',
        'pear',
      ]);
    });

    test('thenByDescending breaks ties largest first', () {
      final order = compareBy<String>((w) => w.length)
          .thenByDescending((w) => w);
      expect(['kiwi', 'pear', 'fig', 'date']..sort(order), [
        'fig',
        'pear',
        'kiwi',
        'date',
      ]);
    });

    test('thenBy is not consulted when the first comparator decides', () {
      var calls = 0;
      final order = compareBy<String>((w) => w.length).thenBy((w) {
        calls++;
        return w;
      });
      expect(order('fig', 'apple'), isNegative);
      expect(calls, 0);
    });

    test('reversed inverts the order', () {
      final order = compareBy<String>((w) => w.length).reversed();
      expect(['fig', 'apple', 'pear']..sort(order), ['apple', 'pear', 'fig']);
    });
  });
}
