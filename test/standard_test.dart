import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  group('let', () {
    test('returns the result of the block', () {
      const a = 2;
      const b = 3;
      expect(a.let((it) => it * b), 6);
    });

    test('can change the type', () {
      final String text = 42.let((it) => 'n=$it');
      expect(text, 'n=42');
    });

    test('is skipped on null with ?.', () {
      const String? source = null;
      expect(source?.let((it) => it.length), isNull);
    });

    test('receives null when called directly on a nullable value', () {
      const String? source = null;
      expect(source.let((it) => it == null), isTrue);
    });
  });

  group('also', () {
    test('runs the block and returns the receiver', () {
      final seen = <List<int>>[];
      final list = [1, 2];
      final result = list.also(seen.add);
      expect(result, same(list));
      expect(seen.single, same(list));
    });
  });

  group('takeIf', () {
    test('returns the receiver when the predicate holds', () {
      expect(4.takeIf((it) => it.isEven), 4);
    });

    test('returns null when the predicate fails', () {
      expect(3.takeIf((it) => it.isEven), isNull);
    });
  });

  group('takeUnless', () {
    test('returns null when the predicate holds', () {
      expect(4.takeUnless((it) => it.isEven), isNull);
    });

    test('returns the receiver when the predicate fails', () {
      expect(3.takeUnless((it) => it.isEven), 3);
    });
  });

  group('repeat', () {
    test('passes each zero-based index', () {
      final indices = <int>[];
      repeat(3, indices.add);
      expect(indices, [0, 1, 2]);
    });

    test('does nothing for zero or negative times', () {
      var calls = 0;
      repeat(0, (_) => calls++);
      repeat(-2, (_) => calls++);
      expect(calls, 0);
    });
  });
}
