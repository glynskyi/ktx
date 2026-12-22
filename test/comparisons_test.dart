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

  group('compareBy with several selectors', () {
    const people = [
      (last: 'Lee', first: 'Bo', age: 30),
      (last: 'Kim', first: 'Al', age: 25),
      (last: 'Lee', first: 'Al', age: 41),
      (last: 'Lee', first: 'Al', age: 19),
    ];

    test('uses the next selector while the results are equal', () {
      final order = people.sortedWith(
        compareBy((p) => p.last, (p) => p.first, (p) => p.age),
      );
      expect(order.map((p) => p.age), [25, 19, 41, 30]);
    });

    test('accepts five selectors', () {
      const rows = [
        (1, 1, 1, 1, 2),
        (1, 1, 1, 2, 1),
        (1, 1, 1, 1, 1),
        (0, 9, 9, 9, 9),
        (1, 0, 9, 9, 9),
        (1, 1, 0, 9, 9),
      ];
      expect(
        rows.sortedWith(
          compareBy(
            (r) => r.$1,
            (r) => r.$2,
            (r) => r.$3,
            (r) => r.$4,
            (r) => r.$5,
          ),
        ),
        [rows[3], rows[4], rows[5], rows[2], rows[0], rows[1]],
      );
    });

    test('does not call a selector that is not needed', () {
      final comparator = compareBy<int>(
        (e) => e,
        (e) => fail('the first selector decides'),
      );
      expect(comparator(1, 2), isNegative);
    });

    test('sorts by a bool and by an enum through a comparable key', () {
      const tasks = [
        (done: true, day: _Day.monday),
        (done: false, day: _Day.sunday),
        (done: false, day: _Day.monday),
      ];
      expect(
        tasks.sortedWith(compareBy((t) => t.done ? 1 : 0, (t) => t.day.index)),
        [tasks[2], tasks[1], tasks[0]],
      );
    });
  });

  group('compareValuesBy', () {
    test('compares by the first result that differs', () {
      const a = (1, 2), b = (1, 3);
      expect(compareValuesBy(a, b, (e) => e.$1), 0);
      expect(compareValuesBy(a, b, (e) => e.$1, (e) => e.$2), isNegative);
      expect(compareValuesBy(b, a, (e) => e.$1, (e) => e.$2), isPositive);
    });

    test('orders a null result first', () {
      expect(compareValuesBy<int?>(null, 1, (e) => e), isNegative);
    });

    test('can implement compareTo', () {
      final versions = [_Version(2, 0), _Version(1, 4), _Version(1, 2)];
      expect(versions.sorted().join(' '), '1.2 1.4 2.0');
      expect(versions.max.toString(), '2.0');
    });
  });

  group('compareByWith', () {
    const items = [('tea', 3), ('soup', null), ('cake', 2)];

    test('puts null last together with nullsLast', () {
      expect(items.sortedWith(compareByWith(nullsLast(), (item) => item.$2)), [
        items[2],
        items[0],
        items[1],
      ]);
      expect(
        items.sortedWith(
          compareByWith(nullsLast(reverseOrder()), (item) => item.$2),
        ),
        [items[0], items[2], items[1]],
      );
    });

    test('works for results without a natural order', () {
      const days = [_Day.sunday, _Day.monday];
      expect(
        days.sortedWith(compareByWith(Enum.compareByIndex, (day) => day)),
        [_Day.monday, _Day.sunday],
      );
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

  test('nullsFirst and nullsLast use the natural order by default', () {
    final values = <int?>[3, null, 1, null];
    expect(values.sortedWith(nullsFirst()), [null, null, 1, 3]);
    expect(values.sortedWith(nullsLast()), [1, 3, null, null]);
  });

  test('nullsFirst and nullsLast need comparable values by default', () {
    expect(() => nullsLast<Object>()(Object(), Object()), throwsA(anything));
    expect(nullsLast<Object>()(null, null), 0);
  });

  group('Comparator', () {
    test('thenComparator breaks ties with another comparator', () {
      final order = compareBy<String>(
        (word) => word.length,
      ).thenComparator((a, b) => a.compareTo(b));
      expect(['pear', 'kiwi', 'fig'].sortedWith(order), [
        'fig',
        'kiwi',
        'pear',
      ]);
    });

    test('thenDescending breaks ties with the reverse of a comparator', () {
      final order = compareBy<String>(
        (word) => word.length,
      ).thenDescending(naturalOrder());
      expect(['kiwi', 'pear', 'fig'].sortedWith(order), [
        'fig',
        'pear',
        'kiwi',
      ]);
    });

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
      final order = compareBy<String>(
        (w) => w.length,
      ).thenByDescending((w) => w);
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

enum _Day { monday, sunday }

class _Version implements Comparable<_Version> {
  _Version(this.major, this.minor);

  final int major;
  final int minor;

  @override
  int compareTo(_Version other) =>
      compareValuesBy(this, other, (v) => v.major, (v) => v.minor);

  @override
  String toString() => '$major.$minor';
}
