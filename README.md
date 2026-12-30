<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/images/logo.png" width="128" height="128" alt="KTX logo">

# KTX

[![pub](https://img.shields.io/pub/v/ktx)](https://pub.dev/packages/ktx)
[![build](https://github.com/glynskyi/ktx/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/glynskyi/ktx/actions/workflows/ci.yml)
[![coverage](https://coveralls.io/repos/github/glynskyi/ktx/badge.svg?branch=master)](https://coveralls.io/github/glynskyi/ktx?branch=master)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Kotlin's collection and string functions for Dart.

KTX adds the functions of `kotlin.collections` that Dart has no built-in for,
such as `chunked`, `windowed`, `partition`, `associateWith`, `groupingBy`,
`sumOf`, `maxBy`, `zipWithNext` and `isSorted`, and those of `kotlin.text`, such
as `substringBefore`, `removePrefix` and `trimIndent`. It has 224 functions
with Kotlin's names and Kotlin's semantics, tracks the Kotlin 2.5 standard
library, works with Dart 3.8 and later, and has no dependencies.

KTX checks [contracts with Pur](#how-ktx-checks-its-contracts) in CI. The
[verification guide](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html)
shows what that means for all 257 public API entries.

```dart
import 'package:ktx/ktx.dart';

typedef Fruit = ({String name, String color, int grams});

const fruits = <Fruit>[
  (name: 'Apple', color: 'Red', grams: 180),
  (name: 'Pear', color: 'Green', grams: 170),
  (name: 'Kiwi', color: 'Green', grams: 75),
  (name: 'Cherry', color: 'Red', grams: 8),
];

void main() {
  print(fruits.sumOf((fruit) => fruit.grams)); // 433
  print(fruits.maxBy((fruit) => fruit.grams).name); // Apple
  print(fruits.groupingBy((fruit) => fruit.color).eachCount());
  // {Red: 2, Green: 2}
  print(fruits.groupByTransform((fruit) => fruit.color, (fruit) => fruit.name));
  // {Red: [Apple, Cherry], Green: [Pear, Kiwi]}
  print(fruits.sortedBy((fruit) => fruit.grams).first.name); // Cherry

  final (heavy, light) = fruits.partition((fruit) => fruit.grams > 100);
  print('${heavy.length} heavy, ${light.length} light'); // 2 heavy, 2 light

  for (final (fruit, price) in fruits.zip([1.2, 0.9, 0.5])) {
    print('${fruit.name}: $price'); // Apple: 1.2, Pear: 0.9, Kiwi: 0.5
  }

  print('photos/2026/cat.png'.substringAfterLast('/')); // cat.png
}
```

To count items across pages, pass the same map to `eachCountTo` as each
page arrives. The map keeps just one count per key.

```dart
final counts = <String, int>{};
['red', 'blue'].groupingBy((color) => color).eachCountTo(counts);
['red', 'green'].groupingBy((color) => color).eachCountTo(counts);
// {red: 2, blue: 1, green: 1}
```

For a moving average, `windowedTransform` computes one result per sliding
window without building a list of all the windows. Use `chunkedTransform`
for batches and `zipWithNextTransform` for changes between adjacent values.

```dart
const readings = [10, 14, 12, 18];

readings.windowedTransform(2, (w) => w.average); // [12.0, 13.0, 15.0]
readings.chunkedTransform(2, (batch) => batch.sum); // [24, 30]
readings.zipWithNextTransform((a, b) => b - a); // [4, -2, 6]
```

The callback receives a temporary read-only list for each window or batch.
Call `toList()` inside the callback if you need to keep it.

<p>
<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/windowed.svg" width="49%" alt="Animation: windowed(3) turns 1, 2, 3, 4, 5 into the lists 1 2 3, 2 3 4 and 3 4 5">
<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/sortedBy.svg" width="49%" alt="Animation: sortedBy puts the tiles 4, 1, 5, 3, 2 in order">
<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/groupBy.svg" width="49%" alt="Animation: groupBy puts six colored tiles into one list for each color">
<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/partition.svg" width="49%" alt="Animation: partition splits 1 to 5 into even and odd numbers">
</p>

- **[Operators](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html):**
  every function on one page, with examples and animations.
- **[Recipes](https://pub.dev/documentation/ktx/latest/topics/Recipes-topic.html):**
  35 short answers, including how to total sales across pages, group by
  one property and keep another, sort by a property or remove duplicates.
- **[Moving from dartx](https://pub.dev/documentation/ktx/latest/topics/from_dartx-topic.html):**
  what to change.
- [`example/example.dart`](https://github.com/glynskyi/ktx/blob/master/example/example.dart)
  shows the main functions in one program.

## Install

```sh
dart pub add ktx
```

Import everything with `package:ktx/ktx.dart`, or only a part:
`collections.dart`, `comparisons.dart`, `standard.dart`, `strings.dart`,
`tuples.dart`. In a file that also imports `package:collection`, import
[`with_collection.dart`](#using-ktx-with-packagecollection).

## How it behaves

- **Eager, as in Kotlin.** Functions build a new `List`, `Map` or `Set` and leave
  the receiver alone. Functions ending in `To` write into the destination you
  pass in and return it. Only `sortBy`, `sortByDescending`, `sortWith`,
  `sortDescending`, `removeAll`, `retainAll`, `removeFirstOrNull` and
  `removeLastOrNull` change a list in place. The analyzer warns when you ignore
  the copy that a function such as `sortedBy` returns.
- **Pairs are records.** `zip`, `partition`, `unzip`, `zipWithNext` and
  `Map.toList` return `(A, B)` records, so results can be destructured.
  `Pair<A, B>` is a typedef of the record type, and `.first` / `.second` work
  on any two-element record.
- **Stable sorting.** Elements that compare as equal keep their original order,
  which `List.sort` does not promise. `sortedBy` and `sortBy` call their selector
  once for each element.
- **Null sorts first.** Selectors of `sortedBy`, `compareBy` and `isSortedBy`
  may return `null`. `compareByWith(nullsLast(), selector)` puts it last.
- **Errors.** Functions without an `OrNull` suffix throw a `StateError` on an
  empty collection; a non-positive size or step throws an `ArgumentError`.
- **Characters count as in `String.length`.** Most emoji have a length of two or
  more, so `take`, `drop`, `chunked` and their relatives can cut one in two. The
  package [`characters`](https://pub.dev/packages/characters) counts what a
  reader sees as one character.

## What's inside

| Group | Functions |
|---|---|
| [Transform](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#transform) | `mapNotNull`, `mapIndexed`, `mapIndexedNotNull`, `flatMapIndexed`, `flatten`, `onEach`, `onEachIndexed`, `forEachIndexed` |
| [Filter](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#filter) | `filterNot`, `filterIndexed`, `distinctBy`, `partition` |
| [Split and pair](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#split-and-pair) | `chunked`, `chunkedTransform`, `windowed`, `windowedTransform`, `zip`, `zipWith`, `zipWithNext`, `zipWithNextTransform`, `unzip` |
| [Accumulate](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#accumulate) | `runningFold`, `runningReduce`, `scan`, `foldIndexed`, `reduceIndexed`, `reduceOrNull` |
| [Count, sum and check](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#count-sum-and-check) | `count`, `none`, `sumOf`, `sum`, `average`, `containsAll`, `allDistinct`, `allDistinctBy`, `allEqual`, `allEqualBy` |
| [Largest and smallest](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#largest-and-smallest) | `max`, `maxBy`, `maxOf`, `maxWith`, `maxOfWith`, the same for `min`, and an `OrNull` variant of each |
| [Search](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#search) | `find`, `findLast`, `firstNotNullOf`, `firstNotNullOfOrNull`, `indexOfFirst`, `indexOfLast`, `binarySearch`, `binarySearchBy` |
| [Sort](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#sort) | `sorted`, `sortedBy`, `sortedWith`, in place `sortBy`, `sortWith`, and `isSorted`, `isSortedBy`, `isSortedWith`, with `Descending` variants |
| [Comparators](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#comparators) | `compareBy`, `compareByDescending`, `compareByWith`, `thenBy`, `thenByDescending`, `reversed`, `naturalOrder`, `reverseOrder`, `nullsFirst`, `nullsLast`, `compareValues`, `compareValuesBy` |
| [Group and build maps](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#group-and-build-maps) | `associate`, `associateBy`, `associateByTransform`, `associateWith`, `toMap`, `groupBy`, `groupByTransform`, `groupingBy` with `eachCount`, `fold`, `foldWithKey`, `reduce`, `aggregate` and their `To` variants |
| [Maps](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#maps) | `mapKeys`, `mapValues`, `mapToList`, `mapNotNull`, `flatMap`, `filter`, `filterNot`, `filterKeys`, `filterValues`, `getValue`, `getOrElseIfMissing`, `onEach`, `onEachIndexed`, `toList` |
| [Search and check maps](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#search-and-check-maps) | `any`, `all`, `none`, `count`, `firstNotNullOf`, `maxBy`, `maxOf`, `maxWith`, `maxOfWith`, the same for `min`, with `OrNull` variants |
| [Lists](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#lists) | `takeLast`, `dropLast`, `takeLastWhile`, `dropLastWhile`, `slice`, `lastIndex`, `removeAll`, `retainAll`, `removeFirstOrNull`, `removeLastOrNull` |
| [Random elements](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#random-elements) | `shuffled`, `random`, `randomOrNull` |
| [Empty and null](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#empty-and-null) | `ifEmpty`, `orEmpty`, `isNullOrEmpty` |
| [Cut strings](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#cut-strings) | `substringBefore`, `substringAfter`, `substringBeforeLast`, `substringAfterLast`, `removePrefix`, `removeSuffix`, `removeSurrounding`, `take`, `drop`, `takeLast`, `dropLast` |
| [Split and compare strings](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#split-and-compare-strings) | `chunked`, `chunkedTransform`, `windowed`, `windowedTransform`, `lines`, `commonPrefixWith`, `commonSuffixWith` |
| [Change strings](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#change-strings) | `replaceBefore`, `replaceAfter`, `replaceBeforeLast`, `replaceAfterLast`, `replaceFirstChar`, `reversed`, `trimIndent`, `trimMargin`, `prependIndent` |
| [Blank and empty strings](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#blank-and-empty-strings) | `isBlank`, `isNotBlank`, `ifBlank`, `ifEmpty`, `isNullOrBlank`, `isNullOrEmpty`, `orEmpty` |
| [Builders](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#builders) | `buildList`, `buildSet`, `buildMap`, `buildString` |
| [Scope functions](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#scope-functions) | `let`, `also`, `takeIf`, `takeUnless`, `repeat` |
| [Pairs and triples](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#pairs-and-triples) | `Pair`, `Triple`, `first`, `second`, `third`, `to` |

`isSorted` and its variants are new in Kotlin 2.4. `allDistinct`, `allEqual`,
their `By` variants and `getOrElseIfMissing` are still experimental in Kotlin 2.5
and may change there.

## How KTX checks its contracts

A sort can return the right list and still skip a callback. KTX 2.2.0 did
that for a list of one item. The fix in 2.2.1 made this example work again.

```dart
var calls = 0;
final sorted = [42].sortedBy((item) {
  calls++;
  return item;
});
(sorted.single, calls); // (42, 1)
```

KTX takes inspiration from [Rattle's contracts](https://github.com/anthropics/rattle/blob/main/rattle/docs/GUIDE.md#contracts).
Look for `/// @law` above a method in `lib/`. For example, the
[`sortedBy` contract](https://github.com/glynskyi/ktx/blob/master/lib/src/collections/iterable_sort.dart)
specifies the direction, the order of ties and how often the selector runs.

```text
/// @law stableSortOf(result, this, byKey(selector, descending: false)) &&
///   calls(selector) == length
```

KTX uses [Pur](https://pub.dev/packages/pur) to check these contracts in CI.
The sorting model checks one selector call per item, preservation of
every input occurrence and the original order of ties. CI also puts the
old bug back in memory and requires the checker to catch it.

The [contract inventory](https://github.com/glynskyi/ktx/blob/master/verification/coverage.md)
lists the property checked for each member. These checks cover stated
properties under [explicit assumptions](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html).
They run alongside the Dart tests. Using KTX requires no verifier or solver.

## Kotlin functions that Dart already has

KTX does not duplicate these. Use the Dart member.

| Kotlin | Dart |
|---|---|
| `filter`, `filterIsInstance`, `filterNotNull` | `where`, `whereType<T>()`, `nonNulls` |
| `all`, `flatMap`, `joinToString` | `every`, `expand`, `join` |
| `drop`, `dropWhile`, `take`, `takeWhile` | `skip`, `skipWhile`, `take`, `takeWhile` |
| `plus` | `followedBy` or `[...a, ...b]` |
| `minus` | `a.filterNot(b.contains)`, or `[...a]..remove(e)` for one element |
| `withIndex`, `indices` | `indexed`, `Iterable.generate(list.length)` |
| `first`, `last` and `single` with a predicate | `firstWhere`, `lastWhere`, `singleWhere` |
| `indexOf` on any collection | the same on a `List`, or `indexOfFirst((x) => x == e)` |
| `distinct` | `toSet()` |
| `firstOrNull`, `lastOrNull`, `singleOrNull`, `getOrNull` | the same getters, and `elementAtOrNull` |
| `elementAtOrElse(i) { other }` | `elementAtOrNull(i) ?? other` |
| `asReversed`, `foldRight`, `reduceRight`, `reduceRightOrNull` | `list.reversed`, followed by `fold`, `reduce` or `reduceOrNull` |
| `foldRightIndexed`, `reduceRightIndexed`, `reduceRightIndexedOrNull` | `foldIndexed`, `reduceIndexed` or `reduceIndexedOrNull` on `list.reversed`; the index then counts from the end |
| `removeFirst`, `removeLast` | `removeAt(0)`, `removeLast` |
| `requireNoNulls` | `[for (final e in list) e!]` |
| `sort` | the same; `sortWith(naturalOrder())` is stable |
| `asSequence` | not needed: `map`, `where`, `expand` and `skip` are lazy |
| `intersect`, `union`, `subtract` | `intersection`, `union`, `difference` on a `Set` |
| `listOfNotNull(a, b)` | `[?a, ?b]` |
| `apply { }` | cascades: `value..a()..b()` |
| `getOrPutIfMissing` | `putIfAbsent` |
| `getOrElse`, `getOrElseIfNull` | `map[key] ?? other` |
| `getOrPut`, `getOrPutIfNull` | `map[key] ??= other` |

The same for strings:

| Kotlin | Dart |
|---|---|
| `uppercase`, `lowercase` | `toUpperCase`, `toLowerCase` |
| `trimStart`, `trimEnd`, `padStart`, `padEnd` | `trimLeft`, `trimRight`, `padLeft`, `padRight` |
| `replace` | `replaceAll` |
| `removeRange(1, 3)` | `replaceRange(1, 3, '')` |
| `text.repeat(3)` | `text * 3` |
| `toInt`, `toIntOrNull`, `toDouble`, `toDoubleOrNull` | `int.parse`, `int.tryParse`, `double.parse`, `double.tryParse` |
| `toBooleanStrict`, `toBooleanStrictOrNull` | `bool.parse`, `bool.tryParse` |

## Differences from Kotlin

Dart has no overloads, so a few signatures differ:

- `zip(other)` returns pairs; the overload with a transform is `zipWith`.
- The transform overloads of `chunked`, `windowed` and `zipWithNext` are
  `chunkedTransform`, `windowedTransform` and `zipWithNextTransform`.
  The first two also work on strings, passing each substring to the callback.
- Kotlin's `groupBy` and `associateBy` overloads with a value transform are
  `groupByTransform` and `associateByTransform`. To write into an existing map,
  use `groupByTransformTo` or `associateByTransformTo`.
- On `Grouping`, the overloads of `fold` and `foldTo` that choose an initial
  value for each key are `foldWithKey` and `foldWithKeyTo`. Both callbacks
  receive the key.
- `count`, `none` and `random` take an optional argument instead of having two
  overloads; `windowed` takes `step` and `partialWindows` as named arguments.
- `sumOf` is one generic function: the selector decides between `int`,
  `double` and `num`.
- `compareBy(comparator, selector)` is called `compareByWith`, and the infix
  function `then` is called `thenComparator`.
- A `bool` or an enum value is not comparable in Dart. Sort by
  `(e) => e.done ? 1 : 0` or by `(e) => e.level.index`.
- `max`, `min`, `maxOrNull`, `minOrNull`, `sum` and `average` are getters, the
  shape `package:collection` uses.
- `Map.map` is called `mapToList`, because Dart's own `Map.map` returns a map.
  Map callbacks receive `(key, value)` instead of an entry.
- `min` and `minOf` order doubles with `compareTo`, so they skip `NaN` where
  Kotlin returns it.
- Dart has no type for one character. The string functions take a `String` where
  Kotlin also takes a `Char`, and functions that pass each character to a
  callback, such as `filter` or `takeWhile`, are left out. Split the text first,
  with `split('')` or `characters`. There is no `ignoreCase` parameter.

## Using KTX with package:collection

Both packages extend `Iterable` and `List`, and Dart reports a call as ambiguous
when two imported extensions fit equally well. Import `with_collection.dart` and
there is nothing to hide:

```dart
import 'package:collection/collection.dart';
import 'package:ktx/with_collection.dart';
```

It has all of KTX except the names below, which then come from
`package:collection`:

`average`, `binarySearch`, `binarySearchBy`, `foldIndexed`, `forEachIndexed`,
`isSortedBy`, `mapIndexed`, `none`, `reduceIndexed`, `shuffled`, `slice`,
`sortBy`, `sortedBy`, `sum`.

Some of them work differently there. `mapIndexed` is lazy, `slice` takes a start
and an end, `sortBy` is not stable, and a number needs `sortedBy<num>`. `toMap`
on map entries is left out as well, because the next version of
`package:collection`, 1.20, adds it.

To use the KTX version of one of these names, import `ktx.dart` and name the
extension at the call:

```dart
import 'package:collection/collection.dart';
import 'package:ktx/ktx.dart';

final words = KtxIterableSort(['pear', 'fig']).sortedBy((e) => e.length);
// [fig, pear]
```

## Migrating from 1.x

Every change below is a compile-time error in old code; none changes behavior
silently. `dart fix --apply` renames the calls of `sumBy`, and those of `sortBy`
and `sortByDescending` on anything but a `List`.

| 1.x | 2.x |
|---|---|
| `list.sortBy(f)` returned a sorted copy | `list.sortedBy(f)`. `sortBy` now sorts a `List` in place and returns nothing |
| `list.sortByDescending(f)` | `list.sortedByDescending(f)` |
| `list.sumBy(f)` | `list.sumOf(f)` |
| `a.zip(b, f)` | `a.zipWith(b, f)`. `a.zip(b)` returns a list of pairs |
| `Pair(a, b)` | `(a, b)`. `Pair<A, B>` type annotations, `.first`, `.second`, equality and `toString()` are unchanged |
| `sortTo(destination, comparator)` | deprecated; use `sortedWith(comparator)` |
| extensions `ktx`, `mapKtx`, `ObjectExtension` | renamed to `Ktx...`; this matters only in `show`, `hide` or an explicit `ktx(list)` |
| Dart 2.12 | Dart 3.8 |

Sorting is now stable, as the 1.x documentation already said it was.

## Contributing

[CONTRIBUTING.md](https://github.com/glynskyi/ktx/blob/master/CONTRIBUTING.md)
explains what belongs in the package and how to run the checks.
