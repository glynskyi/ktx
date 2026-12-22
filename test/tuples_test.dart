import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  group('Pair', () {
    test('exposes first and second', () {
      const Pair<String, int> age = ('age', 42);
      expect(age.first, 'age');
      expect(age.second, 42);
    });

    test('accepts nullable values', () {
      const Pair<String, int?> age = ('age', null);
      expect(age.first, 'age');
      expect(age.second, isNull);
    });

    test('is the record type itself', () {
      const Pair<String, int> age = ('age', 42);
      const (String, int) record = age;
      expect(record, age);
      expect(age.$1, age.first);
    });

    test('has value equality', () {
      const age1 = ('age', 40 + 2);
      const age2 = ('age', 42);
      expect(age1, age2);
      expect(age1.hashCode, age2.hashCode);
      expect(age1 == ('age', 43), isFalse);
    });

    test('prints its values in parentheses', () {
      expect(('age', 42).toString(), '(age, 42)');
    });

    test('works as a map key', () {
      const age1 = ('age', 42);
      const age2 = ('age', 48);
      final map = {age1: 'person1', age2: 'person2'};
      expect(map[('age', 42)], 'person1');
      expect(map[('age', 48)], 'person2');
    });

    test('can be destructured', () {
      const Pair<String, int> age = ('age', 42);
      final (name, value) = age;
      expect(name, 'age');
      expect(value, 42);
    });

    test('toList returns both values', () {
      expect((1, 2).toList(), [1, 2]);
      expect(('a', 'b').toList(), isA<List<String>>());
    });

    test('to creates a pair', () {
      expect('age'.to(42), ('age', 42));
      expect(1.to(2).to(3), ((1, 2), 3));
      expect(null.to('x'), (null, 'x'));
    });
  });

  group('Triple', () {
    test('exposes first, second and third', () {
      const Triple<String, int, bool> row = ('age', 42, true);
      expect(row.first, 'age');
      expect(row.second, 42);
      expect(row.third, isTrue);
    });

    test('has value equality and prints its values', () {
      expect((1, 'a', null), (1, 'a', null));
      expect((1, 'a', null).toString(), '(1, a, null)');
    });

    test('toList returns all three values', () {
      expect((1, 2, 3).toList(), [1, 2, 3]);
    });
  });
}
