import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  final scores = {'ann': 3, 'bob': 8, 'cid': 5};

  group('mapToList', () {
    test('converts a map to a list', () {
      final numbers = {1: '1', 2: '2', 3: '3'};
      expect(numbers.mapToList((key, value) => '$key' == value), [
        true,
        true,
        true,
      ]);
    });

    test('keeps the entry order', () {
      expect(scores.mapToList((key, value) => '$key=$value'), [
        'ann=3',
        'bob=8',
        'cid=5',
      ]);
    });

    test('mapToListTo appends to the destination', () {
      final destination = ['x'];
      final result = {'a': 1}.mapToListTo(destination, (k, v) => '$k$v');
      expect(result, same(destination));
      expect(destination, ['x', 'a1']);
    });
  });

  test('mapNotNull drops null results', () {
    final names = scores.mapNotNull((key, value) => value > 4 ? key : null);
    expect(names, ['bob', 'cid']);
    expect(names, isA<List<String>>());
  });

  test('flatMap joins the produced collections', () {
    expect({'a': 2, 'b': 0, 'c': 1}.flatMap((k, v) => List.filled(v, k)), [
      'a',
      'a',
      'c',
    ]);
  });

  group('mapKeys and mapValues', () {
    test('mapKeys replaces the keys', () {
      expect(scores.mapKeys((key, _) => key.toUpperCase()), {
        'ANN': 3,
        'BOB': 8,
        'CID': 5,
      });
    });

    test('mapKeys lets the last entry win on a key collision', () {
      expect(scores.mapKeys((key, _) => key.length), {3: 5});
    });

    test('mapValues replaces the values', () {
      final Map<String, String> labels = scores.mapValues(
        (key, value) => '$key:$value',
      );
      expect(labels, {'ann': 'ann:3', 'bob': 'bob:8', 'cid': 'cid:5'});
    });

    test('return new maps', () {
      final copy = scores.mapValues((_, value) => value);
      expect(copy, scores);
      expect(copy, isNot(same(scores)));
    });
  });

  group('filter', () {
    test('filter keeps the matching entries', () {
      expect(scores.filter((key, value) => key != 'ann' && value > 5), {
        'bob': 8,
      });
    });

    test('filterNot keeps the entries that fail the predicate', () {
      expect(scores.filterNot((_, value) => value > 4), {'ann': 3});
    });

    test('filterKeys tests only the key', () {
      expect(scores.filterKeys((key) => key.startsWith('c')), {'cid': 5});
    });

    test('filterValues tests only the value', () {
      expect(scores.filterValues((value) => value.isOdd), {'ann': 3, 'cid': 5});
    });

    test('do not change the source', () {
      expect(scores.filter((_, _) => false), isEmpty);
      expect(scores, hasLength(3));
    });
  });

  group('getValue', () {
    test('returns the value of a present key', () {
      expect(scores.getValue('bob'), 8);
    });

    test('returns a stored null', () {
      expect(<String, int?>{'a': null}.getValue('a'), isNull);
    });

    test('throws for a missing key', () {
      expect(() => scores.getValue('zed'), throwsStateError);
      expect(() => <String, int?>{}.getValue('a'), throwsStateError);
    });
  });

  group('getOrElseIfMissing', () {
    test('returns the value of a present key', () {
      expect(scores.getOrElseIfMissing('bob', () => fail('not called')), 8);
    });

    test('returns the default for a missing key', () {
      expect(scores.getOrElseIfMissing('zed', () => 0), 0);
    });

    test('returns a stored null instead of the default', () {
      final map = <String, int?>{'a': null};
      expect(map.getOrElseIfMissing('a', () => 1), isNull);
      expect(map['a'] ?? 1, 1);
    });
  });

  test('toList returns key-value pairs', () {
    final pairs = {'a': 1, 'b': 2}.toList();
    expect(pairs, [('a', 1), ('b', 2)]);
    expect(pairs.first.first, 'a');
    expect(pairs.toMap(), {'a': 1, 'b': 2});
  });

  group('onEach', () {
    test('calls the action for each entry and returns the map', () {
      final seen = <String>[];
      final Map<String, int> result = scores.onEach((k, v) => seen.add('$k$v'));
      expect(result, same(scores));
      expect(seen, ['ann3', 'bob8', 'cid5']);
    });

    test('onEachIndexed also passes the index', () {
      final seen = <String>[];
      final Map<String, int> result = scores.onEachIndexed(
        (index, key, value) => seen.add('$index$key$value'),
      );
      expect(result, same(scores));
      expect(seen, ['0ann3', '1bob8', '2cid5']);
    });
  });

  group('empty and null handling', () {
    test('ifEmpty returns the default only when empty', () {
      expect(<String, int>{}.ifEmpty(() => {'none': 0}), {'none': 0});
      expect(scores.ifEmpty(() => fail('not called')), same(scores));
    });

    test('orEmpty replaces null with an empty map', () {
      Map<String, int>? missing;
      final Map<String, int> result = missing.orEmpty();
      expect(result, isEmpty);
      expect(_nullable(scores).orEmpty(), same(scores));
    });

    test('isNullOrEmpty is true for null and for empty', () {
      Map<String, int>? missing;
      expect(missing.isNullOrEmpty(), isTrue);
      expect(<String, int>{}.isNullOrEmpty(), isTrue);
      expect(scores.isNullOrEmpty(), isFalse);
    });
  });
}

/// Hides from flow analysis that [value] is not null.
T? _nullable<T>(T value) => value;
