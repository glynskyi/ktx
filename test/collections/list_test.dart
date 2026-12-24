import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  test('lastIndex is the index of the last element', () {
    expect(['a', 'b', 'c'].lastIndex, 2);
    expect(<String>[].lastIndex, -1);
  });

  group('sortBy', () {
    test('sorts the list in place', () {
      final alphabet = ['Xi', 'Alpha', 'Beta'];
      final same = alphabet;
      alphabet.sortBy((symbol) => symbol.length);
      expect(alphabet, ['Xi', 'Beta', 'Alpha']);
      expect(alphabet, same);
    });

    test('orders a null selection first', () {
      final values = <int?>[2, null, 1]..sortBy((e) => e);
      expect(values, [null, 1, 2]);
    });

    test('handles empty and single-element lists', () {
      expect(<int>[]..sortBy((e) => e), isEmpty);
      expect([1]..sortBy((e) => e), [1]);
    });

    test('sortByDescending sorts the list in place, largest first', () {
      final alphabet = ['Xi', 'Alpha', 'Beta'];
      alphabet.sortByDescending((symbol) => symbol[0]);
      expect(alphabet, ['Xi', 'Beta', 'Alpha']);
    });

    test('sortDescending uses the reverse natural order', () {
      final numbers = [1, 3, 2]..sortDescending();
      expect(numbers, [3, 2, 1]);
      final words = ['a', 'c', 'b']..sortDescending();
      expect(words, ['c', 'b', 'a']);
    });
  });

  group('sortWith', () {
    test('sorts the list in place in the order of the comparator', () {
      final numbers = [1, 3, 2]..sortWith(reverseOrder());
      expect(numbers, [3, 2, 1]);
      expect(<int>[]..sortWith(naturalOrder()), isEmpty);
      expect([1]..sortWith(naturalOrder()), [1]);
    });

    test('keeps equal elements in their original order', () {
      final pairs = [for (var i = 0; i < 100; i++) (i % 3, i)];
      final expected = [
        for (var key = 0; key < 3; key++) ...pairs.where((e) => e.$1 == key),
      ];
      expect([...pairs]..sortWith(compareBy((e) => e.$1)), expected);
    });
  });

  test('slice picks the elements at the given indices', () {
    final letters = ['a', 'b', 'c', 'd'];
    expect(letters.slice([3, 0, 0]), ['d', 'a', 'a']);
    expect(letters.slice([]), isEmpty);
    expect(letters.slice(Iterable.generate(2, (i) => i + 1)), ['b', 'c']);
    expect(() => letters.slice([4]), throwsRangeError);
  });

  group('takeLast and dropLast', () {
    final numbers = [1, 2, 3, 4];

    test('takeLast returns the last n elements', () {
      expect(numbers.takeLast(2), [3, 4]);
      expect(numbers.takeLast(0), isEmpty);
      expect(numbers.takeLast(9), [1, 2, 3, 4]);
    });

    test('dropLast returns all but the last n elements', () {
      expect(numbers.dropLast(1), [1, 2, 3]);
      expect(numbers.dropLast(0), [1, 2, 3, 4]);
      expect(numbers.dropLast(9), isEmpty);
    });

    test('return new lists', () {
      expect(numbers.takeLast(9), isNot(same(numbers)));
      expect(numbers.dropLast(0), isNot(same(numbers)));
    });

    test('reject a negative count', () {
      expect(() => numbers.takeLast(-1), throwsArgumentError);
      expect(() => numbers.dropLast(-1), throwsArgumentError);
    });

    test('takeLastWhile returns the matching tail', () {
      expect(numbers.takeLastWhile((e) => e > 2), [3, 4]);
      expect(numbers.takeLastWhile((e) => e > 9), isEmpty);
      expect(numbers.takeLastWhile((e) => e > 0), [1, 2, 3, 4]);
      expect([5, 1, 5].takeLastWhile((e) => e > 2), [5]);
    });

    test('dropLastWhile removes the matching tail', () {
      expect(numbers.dropLastWhile((e) => e > 2), [1, 2]);
      expect(numbers.dropLastWhile((e) => e > 9), [1, 2, 3, 4]);
      expect(numbers.dropLastWhile((e) => e > 0), isEmpty);
      expect([5, 1, 5].dropLastWhile((e) => e > 2), [5, 1]);
    });
  });

  group('removeAll and retainAll', () {
    test('removeAll removes every equal element', () {
      final list = [1, 2, 3, 2];
      expect(list.removeAll([2, 5]), isTrue);
      expect(list, [1, 3]);
      expect(list.removeAll([2]), isFalse);
      expect(list.removeAll([]), isFalse);
      expect(list, [1, 3]);
    });

    test('retainAll keeps every equal element', () {
      final list = [1, 2, 3, 2];
      expect(list.retainAll({2, 5}), isTrue);
      expect(list, [2, 2]);
      expect(list.retainAll([2]), isFalse);
      expect(list.retainAll([]), isTrue);
      expect(list, isEmpty);
    });

    test('accept the list itself and a view of it', () {
      final list = [1, 2, 3, 4];
      expect(list.removeAll(list.where((e) => e.isEven)), isTrue);
      expect(list, [1, 3]);
      expect(list.retainAll(list), isFalse);
      expect(list.removeAll(list), isTrue);
      expect(list, isEmpty);
    });
  });

  group('removeFirstOrNull and removeLastOrNull', () {
    test('remove and return an element from either end', () {
      final list = ['a', 'b', 'c'];
      expect(list.removeFirstOrNull(), 'a');
      expect(list.removeLastOrNull(), 'c');
      expect(list, ['b']);
    });

    test('return null for an empty list', () {
      expect(<int>[].removeFirstOrNull(), isNull);
      expect(<int>[].removeLastOrNull(), isNull);
    });
  });

  group('onEach and ifEmpty', () {
    test('onEach returns the same list', () {
      final seen = <int>[];
      final list = [1, 2];
      final List<int> result = list.onEach(seen.add);
      expect(result, same(list));
      expect(seen, [1, 2]);
    });

    test('ifEmpty returns a list', () {
      final List<int> result = <int>[].ifEmpty(() => [0]);
      expect(result, [0]);
    });
  });

  group('binarySearch', () {
    final numbers = [1, 3, 5, 7, 9];

    test('returns the index of a present element', () {
      for (final (index, number) in numbers.indexed) {
        expect(numbers.binarySearch(number), index);
      }
    });

    test('returns the inverted insertion point of a missing element', () {
      expect(numbers.binarySearch(0), -1);
      expect(numbers.binarySearch(4), -3);
      expect(numbers.binarySearch(10), -6);
      expect(<int>[].binarySearch(1), -1);
    });

    test('uses a custom comparator', () {
      final descending = [9, 7, 5, 3, 1];
      expect(descending.binarySearch(7, comparator: reverseOrder()), 1);
      expect(descending.binarySearch(4, comparator: reverseOrder()), -4);
    });

    test('searches only the given range', () {
      expect(numbers.binarySearch(9, toIndex: 4), -5);
      expect(numbers.binarySearch(1, fromIndex: 1), -2);
      expect(numbers.binarySearch(5, fromIndex: 1, toIndex: 4), 2);
    });

    test('rejects an invalid range', () {
      expect(() => numbers.binarySearch(1, toIndex: 6), throwsRangeError);
      expect(
        () => numbers.binarySearch(1, fromIndex: 3, toIndex: 2),
        throwsRangeError,
      );
    });

    test('throws when elements are not comparable', () {
      expect(
        () => [Object(), Object()].binarySearch(Object()),
        throwsA(anything),
      );
    });
  });

  group('binarySearchBy', () {
    final words = ['fig', 'pear', 'apple', 'banana'];

    test('finds an element by its selected value', () {
      expect(words.binarySearchBy(4, (e) => e.length), 1);
      expect(words.binarySearchBy(6, (e) => e.length), 3);
    });

    test('returns the inverted insertion point when missing', () {
      expect(words.binarySearchBy(2, (e) => e.length), -1);
      expect(words.binarySearchBy(7, (e) => e.length), -5);
    });

    test('treats a null key as the smallest value', () {
      expect(<int?>[null, 1, 2].binarySearchBy(null, (e) => e), 0);
      expect([1, 2].binarySearchBy<num>(null, (e) => e), -1);
    });

    test('searches only the given range', () {
      expect(words.binarySearchBy(3, (e) => e.length, fromIndex: 1), -2);
    });
  });

  test('orEmpty replaces a null list with an empty one', () {
    List<int>? missing;
    final List<int> result = missing.orEmpty();
    expect(result, isEmpty);
    expect(result, isA<List<int>>());
  });
}
