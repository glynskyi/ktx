<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/images/logo.png" width="128" height="128" alt="KTX logo">

# KTX

[![pub](https://img.shields.io/pub/v/ktx)](https://pub.dev/packages/ktx)
[![build](https://github.com/glynskyi/ktx/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/glynskyi/ktx/actions/workflows/ci.yml)
[![coverage](https://coveralls.io/repos/github/glynskyi/ktx/badge.svg?branch=master)](https://coveralls.io/github/glynskyi/ktx?branch=master)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Kotlin's collection operators for Dart.

KTX adds the functions of `kotlin.collections` that Dart has no built-in for:
`chunked`, `windowed`, `partition`, `associateWith`, `groupingBy`, `sumOf`,
`maxBy`, `zipWithNext`, `isSorted` and more, about 130 in all, with Kotlin's
names and Kotlin's semantics. It tracks the Kotlin 2.5 standard library, is
written for Dart 3.14, and has no dependencies.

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
  print(fruits.sortedBy((fruit) => fruit.grams).first.name); // Cherry

  final (heavy, light) = fruits.partition((fruit) => fruit.grams > 100);
  print('${heavy.length} heavy, ${light.length} light'); // 2 heavy, 2 light

  for (final (fruit, price) in fruits.zip([1.2, 0.9, 0.5])) {
    print('${fruit.name}: $price'); // Apple: 1.2, Pear: 0.9, Kiwi: 0.5
  }
}
```

[`example/example.dart`](example/example.dart) has a longer tour.

![A row of six tiles, and the same tiles after chunked, partition and groupBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/images/operators.webp)

## Install

```sh
dart pub add ktx
```

KTX 2 needs Dart 3.14 or later. Import everything with
`package:ktx/ktx.dart`, or only a part: `collections.dart`, `comparisons.dart`,
`standard.dart`, `tuples.dart`.

## How it behaves

- **Eager, as in Kotlin.** Every function returns a new `List`, `Map` or `Set`
  and leaves the receiver alone. Only `sortBy`, `sortByDescending` and
  `sortDescending` change a list in place.
- **Pairs are records.** `zip`, `partition`, `unzip`, `zipWithNext` and
  `Map.toList` return `(A, B)` records, so results can be destructured.
  `Pair<A, B>` is a typedef of the record type, and `.first` / `.second` work
  on any two-element record.
- **Stable sorting.** Elements that compare as equal keep their original order,
  which `List.sort` does not promise.
- **Null sorts first.** Selectors of `sortedBy`, `compareBy` and `isSortedBy`
  may return `null`.
- **Errors.** Functions without an `OrNull` suffix throw a `StateError` on an
  empty collection; a non-positive size or step throws an `ArgumentError`.

## What's inside

### Transforming

| Function | Result |
|---|---|
| `mapNotNull`, `mapIndexedNotNull` | The non-null results of a transform |
| `mapIndexed`, `flatMapIndexed`, `filterIndexed` | Variants that also receive the index |
| `filterNot` | The elements that fail a predicate |
| `flatten` | One list from a collection of collections |
| `zip`, `zipWith`, `zipWithNext`, `unzip` | Pairs of elements, or the reverse |
| `chunked`, `windowed` | Fixed-size chunks and sliding windows |
| `partition` | Two lists: matching and not matching |
| `distinctBy` | The first element for each key |
| `runningFold`, `scan`, `runningReduce` | Every intermediate accumulation |
| `foldIndexed`, `reduceIndexed`, `reduceOrNull` | Variants of `fold` and `reduce` |
| `onEach`, `onEachIndexed`, `forEachIndexed` | Side effects during a chain |
| `shuffled`, `random`, `randomOrNull` | Random order and random elements |
| `ifEmpty`, `orEmpty`, `isNullOrEmpty` | Defaults for empty and `null` collections |

### Aggregating and searching

| Function | Result |
|---|---|
| `count`, `none` | How many elements match, and whether none do |
| `sumOf`, `sum`, `average` | Totals that keep `int` or `double` |
| `max`, `min`, `maxOrNull`, `minOrNull` | The extreme element in natural order |
| `maxBy`, `minBy` (+ `OrNull`) | The element with the extreme selector value |
| `maxOf`, `minOf` (+ `OrNull`) | The extreme selector value itself |
| `maxWith`, `minWith` (+ `OrNull`) | The extreme element of a comparator |
| `find`, `findLast` | The first or last match, or `null` |
| `firstNotNullOf`, `firstNotNullOfOrNull` | The first non-null result of a transform |
| `indexOfFirst`, `indexOfLast` | The index of a match on any iterable |

### Sorting and comparators

| Function | Result |
|---|---|
| `sorted`, `sortedDescending`, `sortedBy`, `sortedByDescending`, `sortedWith` | A sorted copy |
| `sortBy`, `sortByDescending`, `sortDescending` | Sorts a `List` in place |
| `compareBy`, `compareByDescending`, `thenBy`, `thenByDescending`, `reversed` | Build and combine comparators |
| `naturalOrder`, `reverseOrder`, `nullsFirst`, `nullsLast`, `compareValues` | Ready-made comparators |

### New in Kotlin 2.4

| Function | Result |
|---|---|
| `isSorted`, `isSortedDescending`, `isSortedBy`, `isSortedByDescending`, `isSortedWith` | Whether the elements are already in order |
| `allDistinct`, `allDistinctBy` | Whether no two elements are equal |
| `allEqual`, `allEqualBy` | Whether all elements are equal |
| `getOrElseIfMissing` | A map value, or a default only when the key is absent |

The last three rows are still marked experimental in Kotlin 2.5 and may change
there.

### Maps and grouping

| Function | Result |
|---|---|
| `associate`, `associateBy`, `associateWith` | A map built from a collection |
| `groupBy` | A map of lists |
| `groupingBy` + `eachCount`, `fold`, `reduce`, `aggregate` | Per-group results without building the groups |
| `mapKeys`, `mapValues`, `mapToList`, `mapNotNull`, `flatMap` | Transform map entries |
| `filter`, `filterNot`, `filterKeys`, `filterValues` | A map with some of the entries |
| `getValue` | A value, or a `StateError` when the key is missing |
| `toList`, `toMap` | Between a map and a list of pairs |

### Lists

| Function | Result |
|---|---|
| `takeLast`, `dropLast`, `takeLastWhile`, `dropLastWhile` | The end of a list, or all but the end |
| `slice` | The elements at given indices |
| `binarySearch`, `binarySearchBy` | An index in a sorted list |
| `lastIndex` | `length - 1` |

### Builders, scope functions and tuples

| Function | Result |
|---|---|
| `buildList`, `buildSet`, `buildMap` | An unmodifiable collection filled by a callback |
| `let`, `also`, `takeIf`, `takeUnless` | Kotlin's scope functions |
| `repeat` | Runs an action a number of times |
| `Pair`, `Triple`, `first`, `second`, `third`, `to` | Kotlin names for records |

## Kotlin functions that Dart already has

KTX does not duplicate these. Use the Dart member.

| Kotlin | Dart |
|---|---|
| `filter`, `filterIsInstance`, `filterNotNull` | `where`, `whereType<T>()`, `nonNulls` |
| `all`, `flatMap`, `joinToString` | `every`, `expand`, `join` |
| `drop`, `dropWhile`, `plus` | `skip`, `skipWhile`, `followedBy` or `[...a, ...b]` |
| `withIndex` | `indexed` |
| `firstOrNull`, `lastOrNull`, `singleOrNull`, `getOrNull` | the same getters, and `elementAtOrNull` |
| `intersect`, `union`, `subtract` | `intersection`, `union`, `difference` on a `Set` |
| `listOfNotNull(a, b)` | `[?a, ?b]` |
| `apply { }` | cascades: `value..a()..b()` |
| `getOrPutIfMissing` | `putIfAbsent` |
| `getOrElse`, `getOrElseIfNull` | `map[key] ?? other` |
| `getOrPut`, `getOrPutIfNull` | `map[key] ??= other` |

## Differences from Kotlin

Dart has no overloads, so a few signatures differ:

- `zip(other)` returns pairs; the overload with a transform is `zipWith`.
- `chunked`, `windowed` and `zipWithNext` have no transform overload. Add
  `.map(...)` instead.
- `groupBy` and `associateBy` take only a key selector. For a value transform
  use `associate` or `groupingBy`.
- `count`, `none` and `random` take an optional argument instead of having two
  overloads; `windowed` takes `step` and `partialWindows` as named arguments.
- `sumOf` is one generic function: the selector decides between `int`,
  `double` and `num`.
- `max`, `min`, `maxOrNull`, `minOrNull`, `sum` and `average` are getters, the
  shape `package:collection` uses.
- `Map.map` is called `mapToList`, because Dart's own `Map.map` returns a map.
  Map callbacks receive `(key, value)` instead of an entry.
- `Iterable.min` orders doubles with `compareTo`, so it skips `NaN` where
  Kotlin returns it.

## Using KTX with package:collection

Both packages extend `Iterable` and `List`, and some names are the same. Dart
reports a call as ambiguous when two imported extensions fit equally well.

`max`, `min`, `maxOrNull`, `minOrNull`, `sorted` and `isSorted` work with both
packages imported, and so do `sum` and `average` on ints and doubles.

The names below are ambiguous. Each group lives in its own KTX extension, so
one `hide` restores the `package:collection` version:

| Shared names | Hide |
|---|---|
| `mapIndexed`, `forEachIndexed`, `foldIndexed`, `reduceIndexed` | `KtxIterableIndexed` |
| `sortedBy`, `isSortedBy` | `KtxIterableSort` |
| `shuffled` | `KtxIterableRandom` |
| `none` | `KtxIterableCount` |
| `sum`, `average` on an `Iterable<num>` | `KtxNumIterable` |
| `sortBy` | `KtxListSort` |
| `binarySearch`, `binarySearchBy` | `KtxListSearch` |
| `slice` | `KtxListSlice` |

```dart
import 'package:collection/collection.dart';
import 'package:ktx/ktx.dart' hide KtxIterableIndexed, KtxIterableSort;
```

To keep the KTX version instead, hide the other side (for example
`hide IterableExtension, ListExtensions`), or name the extension at the call:

```dart
KtxIterableSort(fruits).sortedBy((fruit) => fruit.grams);
```

## Migrating from 1.x

Every change below is a compile-time error in old code; none changes behavior
silently.

| 1.x | 2.0 |
|---|---|
| `list.sortBy(f)` returned a sorted copy | `list.sortedBy(f)`. `sortBy` now sorts a `List` in place and returns nothing |
| `list.sortByDescending(f)` | `list.sortedByDescending(f)` |
| `list.sumBy(f)` | `list.sumOf(f)` |
| `a.zip(b, f)` | `a.zipWith(b, f)`. `a.zip(b)` returns a list of pairs |
| `Pair(a, b)` | `(a, b)`. `Pair<A, B>` type annotations, `.first`, `.second`, equality and `toString()` are unchanged |
| `sortTo(destination, comparator)` | deprecated; use `sortedWith(comparator)` |
| extensions `ktx`, `mapKtx`, `ObjectExtension` | renamed to `Ktx...`; this matters only in `show`, `hide` or an explicit `ktx(list)` |
| Dart 2.12 | Dart 3.14 |

Sorting is now stable, as the 1.x documentation already said it was.

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) explains what belongs in the package and how
to run the checks.
