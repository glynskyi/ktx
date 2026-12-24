import 'package:ktx/ktx.dart';
import 'package:ktx/with_collection.dart' as compat;
import 'package:test/test.dart';

void main() {
  test(
    'sorting evaluates the selector once per occurrence, even on a singleton',
    () {
      for (final n in [0, 1, 2, 15, 16, 17, 33]) {
        final values = List<int>.generate(n, (i) => n - i);
        final seen = <int>[];
        int key(int item) {
          seen.add(item);
          return item % 3;
        }

        void checkCalls() {
          expect(seen, values, reason: 'length $n');
          seen.clear();
        }

        expect(values.sortedBy(key), hasLength(n));
        checkCalls();
        expect(KtxIterableSort(values).sortedByDescending(key), hasLength(n));
        checkCalls();
        [...values].sortBy(key);
        checkCalls();
        KtxListSort([...values]).sortByDescending(key);
        checkCalls();
        expect(
          compat.KtxIterableWithCollection(values).sortedByDescending(key),
          hasLength(n),
        );
        checkCalls();
        compat.KtxListWithCollection([...values]).sortByDescending(key);
        checkCalls();
      }
    },
  );

  test('a throwing selector propagates before a singleton can be mutated', () {
    final values = [42];
    expect(
      () => values.sortBy<int>((_) => throw StateError('bad key')),
      throwsStateError,
    );
    expect(values, [42]);
  });
}
