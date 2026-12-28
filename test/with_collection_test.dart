import 'dart:math';

import 'package:collection/collection.dart';
import 'package:ktx/with_collection.dart';
import 'package:test/test.dart';

/// Both packages are imported here without a single `hide`, so an ambiguous
/// call would not compile. `test/documentation_test.dart` does the same with
/// the documented examples of the other functions.
void main() {
  const words = ['pear', 'fig', 'apple'];

  test('the shared names come from package:collection', () {
    expect(words.mapIndexed((i, e) => '$i$e'), isNot(isA<List<String>>()));
    expect(words.sortedBy<num>((e) => e.length), ['fig', 'pear', 'apple']);
    expect(words.slice(1), ['fig', 'apple']);
    expect([1, 2, 3].sum, 6);
    expect([1, 2, 3].none((e) => e > 3), isTrue);
  });

  test('names that both packages have for comparable elements', () {
    // These are not ambiguous only because `Comparable<Object>`, the bound of
    // the KTX extension, is more specific than the one of package:collection.
    expect(words.sorted(), ['apple', 'fig', 'pear']);
    expect(words.isSorted(), isFalse);
    expect(words.max, 'pear');
    expect(words.maxOrNull, 'pear');
    expect(words.min, 'apple');
    expect(words.minOrNull, 'apple');
    final dates = [DateTime(2026), DateTime(2025)];
    expect(dates.sorted(), [DateTime(2025), DateTime(2026)]);
    expect(dates.max, DateTime(2026));
    expect([3, 1, 2].sorted(), [1, 2, 3]);
    expect([3, 1, 2].max, 3);
  });

  test('the names next to them still come from KTX', () {
    expect(words.count((e) => e.length > 3), 2);
    expect(words.mapIndexedTo(['x'], (i, e) => '$i$e'), hasLength(4));
    expect(words.mapIndexedNotNull((i, e) => i == 1 ? e : null), ['fig']);
    expect(words.flatMapIndexed((i, e) => List.filled(i, e)), [
      'fig',
      'apple',
      'apple',
    ]);
    expect(words.filterIndexed((i, _) => i != 1), ['pear', 'apple']);
    expect(words.map((e) => e).onEachIndexed((_, _) {}), words);
    expect(<int>[].reduceIndexedOrNull((_, a, b) => a + b), isNull);
    expect([1, 2].runningFoldIndexed(0, (i, a, e) => a + i * e), [0, 0, 2]);
    expect([1, 2].scanIndexed(0, (i, a, e) => a + i * e), [0, 0, 2]);
    expect([1, 2].runningReduceIndexed((i, a, e) => a + i * e), [1, 3]);
    expect([7].random(Random(1)), 7);
    expect(<int>[].randomOrNull(), isNull);
    expect(words.sortedWith((a, b) => a.compareTo(b)), [
      'apple',
      'fig',
      'pear',
    ]);
    expect(words.sortedByDescending((e) => e.length), ['apple', 'pear', 'fig']);
    expect(words.isSortedWith((a, b) => a.compareTo(b)), isFalse);
    expect(words.isSortedByDescending((e) => e.length), isFalse);
    expect([...words]..sortByDescending((e) => e.length), [
      'apple',
      'pear',
      'fig',
    ]);
    expect([...words]..sortWith((a, b) => a.compareTo(b)), [
      'apple',
      'fig',
      'pear',
    ]);
  });

  test('maps and strings have all functions of KTX', () {
    const prices = {'tea': 3, 'cake': 4};
    expect(prices.none((_, price) => price > 5), isTrue);
    expect(prices.count((_, price) => price > 3), 1);
    expect(prices.maxBy((_, price) => price).key, 'cake');
    expect('tea: 3'.substringBefore(':'), 'tea');
    expect('tea'.chunked(2), ['te', 'a']);
  });

  test('window transforms can use the collection aggregates', () {
    expect([1, 2, 3].chunkedTransform(2, (w) => w.sum), [3, 3]);
    expect([1, 2, 3].windowedTransform(2, (w) => w.average), [1.5, 2.5]);
    expect(words.zipWithNextTransform((a, b) => a + b), [
      'pearfig',
      'figapple',
    ]);
  });
}
