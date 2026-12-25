import 'dart:collection';

import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  group('count', () {
    test('counts the elements that satisfy the predicate', () {
      expect([1, 2, 3, 4].count((e) => e.isEven), 2);
      expect(<int>[].count((e) => e.isEven), 0);
    });

    test('counts all elements without a predicate', () {
      expect([1, 2, 3].count(), 3);
      expect(<int>[].count(), 0);
    });
  });

  group('none', () {
    test('is true when no element satisfies the predicate', () {
      expect([1, 3, 5].none((e) => e.isEven), isTrue);
      expect([1, 2].none((e) => e.isEven), isFalse);
      expect(<int>[].none((e) => e.isEven), isTrue);
    });

    test('checks for emptiness without a predicate', () {
      expect(<int>[].none(), isTrue);
      expect([1].none(), isFalse);
    });
  });

  group('sumOf', () {
    test('is zero for an empty collection', () {
      expect(<String>[].sumOf((fruit) => fruit.length), 0);
    });

    test('sums a single element', () {
      expect(['Apple'].sumOf((fruit) => fruit.length), 5);
    });

    test('sums several elements', () {
      expect(['Apple', 'Pear'].sumOf((fruit) => fruit.length), 9);
    });

    test('returns an int for an int selector', () {
      final int total = ['Apple', 'Pear'].sumOf((fruit) => fruit.length);
      expect(total, isA<int>());
    });

    test('returns a double for a double selector', () {
      final double total = ['Apple', 'Pear'].sumOf((fruit) => fruit.length / 2);
      expect(total, 4.5);
      expect(<String>[].sumOf((fruit) => fruit.length / 2), isA<double>());
      expect(<String>[].sumOf((fruit) => fruit.length / 2), 0.0);
    });

    test('accepts a selector that mixes ints and doubles', () {
      expect([1, 2, 3].sumOf<num>((e) => e.isEven ? e : e / 2), 4.0);
    });
  });

  group('sum and average', () {
    test('sum keeps the element type', () {
      final int ints = [1, 2, 3].sum;
      final double doubles = [0.5, 1.5].sum;
      final num mixed = <num>[1, 2.5].sum;
      expect(ints, 6);
      expect(doubles, 2.0);
      expect(mixed, 3.5);
    });

    test('sum of an empty collection is zero of the element type', () {
      expect(<int>[].sum, isA<int>());
      expect(<int>[].sum, 0);
      expect(<double>[].sum, isA<double>());
      expect(<double>[].sum, 0.0);
      expect(<num>[].sum, 0);
    });

    test('average divides the sum by the count', () {
      expect([1, 2, 3, 4].average, 2.5);
      expect([1.5, 2.5].average, 2.0);
      expect(<num>[1, 2.0].average, 1.5);
    });

    test('average of an empty collection is NaN', () {
      expect(<int>[].average, isNaN);
    });
  });

  group('find', () {
    test('returns the first match or null', () {
      expect([1, 2, 3, 4].find((e) => e.isEven), 2);
      expect([1, 3].find((e) => e.isEven), isNull);
      expect(<int>[].find((e) => e.isEven), isNull);
    });

    test('findLast returns the last match or null', () {
      expect([1, 2, 3, 4].findLast((e) => e.isEven), 4);
      expect([1, 3].findLast((e) => e.isEven), isNull);
    });

    test('findLast works on a lazy iterable', () {
      final lazy = Iterable.generate(5, (i) => i + 1);
      expect(lazy.findLast((e) => e.isEven), 4);
      expect(lazy.findLast((e) => e > 9), isNull);
    });

    test('findLast scans a list from the end', () {
      final visited = <int>[];
      [1, 2, 3, 4].findLast((e) {
        visited.add(e);
        return e == 3;
      });
      expect(visited, [4, 3]);
    });
  });

  group('firstNotNullOf', () {
    test('returns the first non-null result', () {
      expect(['x', '7', '9'].firstNotNullOf(int.tryParse), 7);
    });

    test('stops at the first non-null result', () {
      final visited = <String>[];
      ['x', '7', '9'].firstNotNullOf((e) {
        visited.add(e);
        return int.tryParse(e);
      });
      expect(visited, ['x', '7']);
    });

    test('throws when every result is null', () {
      expect(() => ['x'].firstNotNullOf(int.tryParse), throwsStateError);
      expect(() => <String>[].firstNotNullOf(int.tryParse), throwsStateError);
    });

    test('firstNotNullOfOrNull returns null when every result is null', () {
      expect(['x', 'y'].firstNotNullOfOrNull(int.tryParse), isNull);
      expect(['x', '3'].firstNotNullOfOrNull(int.tryParse), 3);
    });
  });

  test('indexOfFirst returns the first matching index or -1', () {
    expect([1, 2, 3, 4].indexOfFirst((e) => e.isEven), 1);
    expect([1, 3].indexOfFirst((e) => e.isEven), -1);
    expect({5, 6}.indexOfFirst((e) => e == 6), 1);
  });

  test('indexOfLast returns the last matching index or -1', () {
    expect([1, 2, 3, 4].indexOfLast((e) => e.isEven), 3);
    expect([1, 3].indexOfLast((e) => e.isEven), -1);
    expect({5, 6, 8}.indexOfLast((e) => e.isEven), 2);
  });

  test('indexOfLast searches a list from the end', () {
    final visited = <int>[];
    final index = [1, 2, 3, 4].indexOfLast((e) {
      visited.add(e);
      return e.isOdd;
    });
    expect(index, 2);
    expect(visited, [4, 3]);
  });

  group('maxBy and minBy', () {
    final words = ['fig', 'apple', 'pear', 'grape', 'kiwi'];

    test('return the element with the extreme selector value', () {
      expect(words.maxBy((e) => e.length), 'apple');
      expect(words.minBy((e) => e.length), 'fig');
    });

    test('return the first of several equal candidates', () {
      expect(['bb', 'aa', 'c'].maxBy((e) => e.length), 'bb');
      expect(['c', 'bb', 'a'].minBy((e) => e.length), 'c');
    });

    test('call the selector once for each element', () {
      var calls = 0;
      words.maxBy((e) {
        calls++;
        return e.length;
      });
      expect(calls, words.length);
    });

    test('throw on an empty collection', () {
      expect(() => <String>[].maxBy((e) => e.length), throwsStateError);
      expect(() => <String>[].minBy((e) => e.length), throwsStateError);
    });

    test('OrNull variants return null on an empty collection', () {
      expect(<String>[].maxByOrNull((e) => e.length), isNull);
      expect(<String>[].minByOrNull((e) => e.length), isNull);
      expect(words.maxByOrNull((e) => e.length), 'apple');
      expect(words.minByOrNull((e) => e.length), 'fig');
    });

    test('can return a null element of a nullable collection', () {
      expect(<int?>[null, -1].maxBy((e) => e ?? 0), isNull);
      expect(<int?>[1, null].minBy((e) => e ?? 0), isNull);
    });
  });

  group('maxOf and minOf', () {
    test('return the extreme selector value', () {
      expect(['fig', 'apple'].maxOf((e) => e.length), 5);
      expect(['fig', 'apple'].minOf((e) => e.length), 3);
      expect(['fig', 'apple'].maxOf((e) => e), 'fig');
    });

    test('throw on an empty collection', () {
      expect(() => <String>[].maxOf((e) => e.length), throwsStateError);
      expect(() => <String>[].minOf((e) => e.length), throwsStateError);
    });

    test('OrNull variants return null on an empty collection', () {
      expect(<String>[].maxOfOrNull((e) => e.length), isNull);
      expect(<String>[].minOfOrNull((e) => e.length), isNull);
      expect(['fig', 'apple'].maxOfOrNull((e) => e.length), 5);
      expect(['fig', 'apple'].minOfOrNull((e) => e.length), 3);
    });
  });

  group('maxOfWith and minOfWith', () {
    const words = ['fig', 'apple', 'pear'];

    test('return the extreme selector value of the comparator', () {
      expect(words.maxOfWith(naturalOrder(), (e) => e.length), 5);
      expect(words.maxOfWith(reverseOrder(), (e) => e.length), 3);
      expect(words.minOfWith(naturalOrder(), (e) => e.length), 3);
      expect(words.minOfWith(reverseOrder(), (e) => e.length), 5);
    });

    test('accept values without a natural order', () {
      final byLength = compareBy<List<int>>((list) => list.length);
      expect(words.maxOfWith(byLength, (e) => e.codeUnits), 'apple'.codeUnits);
    });

    test('throw on an empty collection', () {
      expect(
        () => <String>[].maxOfWith(naturalOrder(), (e) => e.length),
        throwsStateError,
      );
      expect(
        () => <String>[].minOfWith(naturalOrder(), (e) => e.length),
        throwsStateError,
      );
    });

    test('OrNull variants return null on an empty collection', () {
      expect(
        <String>[].maxOfWithOrNull(naturalOrder(), (e) => e.length),
        isNull,
      );
      expect(
        <String>[].minOfWithOrNull(naturalOrder(), (e) => e.length),
        isNull,
      );
      expect(words.maxOfWithOrNull(naturalOrder(), (e) => e.length), 5);
      expect(words.minOfWithOrNull(naturalOrder(), (e) => e.length), 3);
    });
  });

  group('containsAll', () {
    test('is true when every element is present', () {
      expect([1, 2, 3].containsAll([3, 1, 1]), isTrue);
      expect([1, 2, 3].containsAll([3, 4]), isFalse);
      expect([1, 2, 3].containsAll([]), isTrue);
      expect(<int>[].containsAll([1]), isFalse);
      expect(<int>[].containsAll([]), isTrue);
    });

    test('finds a few elements in a longer list', () {
      final numbers = List.generate(20, (index) => index % 10);
      expect(numbers.containsAll([9, 0, 9]), isTrue);
      expect(numbers.containsAll({3}), isTrue);
      expect(numbers.containsAll([9, 10]), isFalse);
      expect(numbers.containsAll([]), isTrue);
    });

    test('a list uses its own equality even for a custom set of requests', () {
      final requests = LinkedHashSet<String>(
        equals: (a, b) => a.toLowerCase() == b.toLowerCase(),
        hashCode: (s) => s.toLowerCase().hashCode,
      )..add('A');
      expect(requests.contains('a'), isTrue);
      for (final values in [
        ['a'],
        ['a', 'b'],
        ['a', 'b', 'c'],
      ]) {
        expect(values.containsAll(requests), isFalse);
        expect(values.containsAll(requests), requests.every(values.contains));
      }
      expect(['a', 'A'].containsAll(requests), isTrue);
    });

    test('works on a lazy iterable and on a set typed as an iterable', () {
      expect([1, 2, 3].map((e) => e * 2).containsAll([6, 2]), isTrue);
      const Iterable<String> letters = {'a', 'b'};
      expect(letters.containsAll(['b', 'a']), isTrue);
    });
  });

  group('maxWith and minWith', () {
    final byLength = compareBy<String>((e) => e.length);

    test('return the extreme element of the comparator', () {
      expect(['fig', 'apple', 'pear'].maxWith(byLength), 'apple');
      expect(['apple', 'fig', 'pear'].minWith(byLength), 'fig');
    });

    test('return the first of several equal candidates', () {
      expect(['bb', 'aa'].maxWith(byLength), 'bb');
      expect(['bb', 'aa'].minWith(byLength), 'bb');
    });

    test('throw on an empty collection', () {
      expect(() => <String>[].maxWith(byLength), throwsStateError);
      expect(() => <String>[].minWith(byLength), throwsStateError);
    });

    test('OrNull variants return null on an empty collection', () {
      expect(<String>[].maxWithOrNull(byLength), isNull);
      expect(<String>[].minWithOrNull(byLength), isNull);
      expect(['fig', 'apple'].maxWithOrNull(byLength), 'apple');
      expect(['fig', 'apple'].minWithOrNull(byLength), 'fig');
    });
  });

  group('allDistinct and allEqual', () {
    test('allDistinct is true when no element repeats', () {
      expect([1, 2, 3].allDistinct(), isTrue);
      expect([1, 2, 1].allDistinct(), isFalse);
      expect(<int>[].allDistinct(), isTrue);
      expect([1].allDistinct(), isTrue);
    });

    test('allDistinct compares records by value', () {
      expect([(1, 'a'), (1, 'a')].allDistinct(), isFalse);
    });

    test('allDistinctBy compares the selected values', () {
      expect(['fig', 'pear', 'apple'].allDistinctBy((e) => e.length), isTrue);
      expect(['fig', 'pear', 'kiwi'].allDistinctBy((e) => e.length), isFalse);
      expect(<String>[].allDistinctBy((e) => e.length), isTrue);
    });

    test('allEqual is true when every element equals the first', () {
      expect([7, 7, 7].allEqual(), isTrue);
      expect([7, 7, 8].allEqual(), isFalse);
      expect(<int>[].allEqual(), isTrue);
      expect([7].allEqual(), isTrue);
    });

    test('allEqualBy compares the selected values', () {
      expect(['pear', 'kiwi'].allEqualBy((e) => e.length), isTrue);
      expect(['pear', 'fig'].allEqualBy((e) => e.length), isFalse);
      expect(<String>[].allEqualBy((e) => e.length), isTrue);
    });
  });
}
