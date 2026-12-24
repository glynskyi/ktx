import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  // Bob and Dan share the highest score, Ann and Cid the lowest.
  final scores = {'ann': 3, 'bob': 8, 'cid': 3, 'dan': 8};
  final empty = <String, int>{};

  group('any, all and none', () {
    test('any needs one matching entry', () {
      expect(scores.any((key, value) => key == 'bob' && value == 8), isTrue);
      expect(scores.any((key, value) => key == 'ann' && value == 8), isFalse);
      expect(empty.any((_, _) => true), isFalse);
    });

    test('all needs every entry to match', () {
      expect(scores.all((key, value) => key.length == 3 && value > 2), isTrue);
      expect(scores.all((_, value) => value > 3), isFalse);
      expect(empty.all((_, _) => false), isTrue);
    });

    test('none needs every entry not to match', () {
      expect(scores.none((_, value) => value > 9), isTrue);
      expect(scores.none((key, _) => key == 'cid'), isFalse);
      expect(empty.none((_, _) => true), isTrue);
    });

    test('none without a predicate tells whether the map is empty', () {
      expect(empty.none(), isTrue);
      expect(scores.none(), isFalse);
    });
  });

  test('count counts the matching entries or all of them', () {
    expect(scores.count((_, value) => value > 5), 2);
    expect(scores.count((key, _) => key.startsWith('z')), 0);
    expect(scores.count(), 4);
    expect(empty.count(), 0);
  });

  group('firstNotNullOf', () {
    String? highest(String key, int value) => value > 5 ? '$key!' : null;

    test('returns the first result that is not null', () {
      final String first = scores.firstNotNullOf(highest);
      expect(first, 'bob!');
      expect(scores.firstNotNullOfOrNull(highest), 'bob!');
    });

    test('reports that there is none', () {
      expect(() => empty.firstNotNullOf(highest), throwsStateError);
      expect(() => {'a': 1}.firstNotNullOf(highest), throwsStateError);
      expect({'a': 1}.firstNotNullOfOrNull(highest), isNull);
    });
  });

  group('the largest and the smallest', () {
    int score(String key, int value) => value;
    final byScore = compareBy<MapEntry<String, int>>((entry) => entry.value);

    test('maxBy and minBy return the first entry on a tie', () {
      final MapEntry<String, int> best = scores.maxBy(score);
      expect(best.key, 'bob');
      expect(scores.maxByOrNull(score)?.key, 'bob');
      expect(scores.minBy(score).key, 'ann');
      expect(scores.minByOrNull(score)?.key, 'ann');
      expect(scores.maxBy((key, _) => key).key, 'dan');
    });

    test('maxOf and minOf return the value', () {
      expect(scores.maxOf(score), 8);
      expect(scores.maxOfOrNull(score), 8);
      expect(scores.minOf(score), 3);
      expect(scores.minOfOrNull(score), 3);
      expect(scores.maxOf((key, value) => '$key$value'), 'dan8');
    });

    test('maxWith and minWith compare entries', () {
      expect(scores.maxWith(byScore).key, 'bob');
      expect(scores.maxWithOrNull(byScore)?.key, 'bob');
      expect(scores.minWith(byScore).key, 'ann');
      expect(scores.minWithOrNull(byScore)?.key, 'ann');
    });

    test('maxOfWith and minOfWith compare values', () {
      expect(scores.maxOfWith(reverseOrder(), score), 3);
      expect(scores.maxOfWithOrNull(reverseOrder(), score), 3);
      expect(scores.minOfWith(reverseOrder(), score), 8);
      expect(scores.minOfWithOrNull(reverseOrder(), score), 8);
    });

    test('throw for an empty map', () {
      expect(() => empty.maxBy(score), throwsStateError);
      expect(() => empty.minBy(score), throwsStateError);
      expect(() => empty.maxOf(score), throwsStateError);
      expect(() => empty.minOf(score), throwsStateError);
      expect(() => empty.maxWith(byScore), throwsStateError);
      expect(() => empty.minWith(byScore), throwsStateError);
      expect(() => empty.maxOfWith(reverseOrder(), score), throwsStateError);
      expect(() => empty.minOfWith(reverseOrder(), score), throwsStateError);
    });

    test('the OrNull variants return null for an empty map', () {
      expect(empty.maxByOrNull(score), isNull);
      expect(empty.minByOrNull(score), isNull);
      expect(empty.maxOfOrNull(score), isNull);
      expect(empty.minOfOrNull(score), isNull);
      expect(empty.maxWithOrNull(byScore), isNull);
      expect(empty.minWithOrNull(byScore), isNull);
      expect(empty.maxOfWithOrNull(reverseOrder(), score), isNull);
      expect(empty.minOfWithOrNull(reverseOrder(), score), isNull);
    });
  });
}
