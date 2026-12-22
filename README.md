<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/images/logo.png" width="128" height="128" alt="KTX logo">

# KTX

[![pub](https://img.shields.io/pub/v/ktx)](https://pub.dev/packages/ktx)
[![build](https://github.com/glynskyi/ktx/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/glynskyi/ktx/actions/workflows/ci.yml)
[![coverage](https://coveralls.io/repos/github/glynskyi/ktx/badge.svg?branch=master)](https://coveralls.io/github/glynskyi/ktx?branch=master)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Kotlin's collection operators for Dart.

KTX adds the functions of `kotlin.collections` that Dart has no built-in for:
`chunked`, `windowed`, `partition`, `associateWith`, `groupingBy`, `sumOf`,
`maxBy`, `zipWithNext`, `isSorted` and more, about 150 in all, with Kotlin's
names and Kotlin's semantics. It tracks the Kotlin 2.5 standard library, works
with Dart 3.8 and later, and has no dependencies.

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

<p>
<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/windowed.svg" width="49%" alt="Animation: windowed(3) turns 1, 2, 3, 4, 5 into the lists 1 2 3, 2 3 4 and 3 4 5">
<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/sortedBy.svg" width="49%" alt="Animation: sortedBy puts the tiles 4, 1, 5, 3, 2 in order">
<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/groupBy.svg" width="49%" alt="Animation: groupBy puts six colored tiles into one list for each color">
<img src="https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/partition.svg" width="49%" alt="Animation: partition splits 1 to 5 into even and odd numbers">
</p>

- **[Operators](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html):**
  every function on one page, with examples and animations.
- **[Recipes](https://pub.dev/documentation/ktx/latest/topics/Recipes-topic.html):**
  29 short answers, such as how to sort by a property, remove duplicates or
  compare two lists.
- **[Moving from dartx](https://pub.dev/documentation/ktx/latest/topics/from_dartx-topic.html):**
  what to change.
- [`example/example.dart`](example/example.dart): a tour in one program.

## Install

```sh
dart pub add ktx
```

Import everything with `package:ktx/ktx.dart`, or only a part:
`collections.dart`, `comparisons.dart`, `standard.dart`, `tuples.dart`. In a file
that also imports `package:collection`, import
[`with_collection.dart`](#using-ktx-with-packagecollection).

## How it behaves

- **Eager, as in Kotlin.** Functions build a new `List`, `Map` or `Set` and leave
  the receiver alone. Only `sortBy`, `sortByDescending`,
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

## What's inside

| Group | Functions |
|---|---|
| [Transform](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#transform) | `mapNotNull`, `mapIndexed`, `mapIndexedNotNull`, `flatMapIndexed`, `flatten`, `onEach`, `onEachIndexed`, `forEachIndexed` |
| [Filter](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#filter) | `filterNot`, `filterIndexed`, `distinctBy`, `partition` |
| [Split and pair](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#split-and-pair) | `chunked`, `windowed`, `zip`, `zipWith`, `zipWithNext`, `unzip` |
| [Accumulate](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#accumulate) | `runningFold`, `runningReduce`, `scan`, `foldIndexed`, `reduceIndexed`, `reduceOrNull` |
| [Count, sum and check](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#count-sum-and-check) | `count`, `none`, `sumOf`, `sum`, `average`, `containsAll`, `allDistinct`, `allDistinctBy`, `allEqual`, `allEqualBy` |
| [Largest and smallest](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#largest-and-smallest) | `max`, `maxBy`, `maxOf`, `maxWith`, `maxOfWith`, the same for `min`, and an `OrNull` variant of each |
| [Search](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#search) | `find`, `findLast`, `firstNotNullOf`, `firstNotNullOfOrNull`, `indexOfFirst`, `indexOfLast`, `binarySearch`, `binarySearchBy` |
| [Sort](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#sort) | `sorted`, `sortedBy`, `sortedWith`, in place `sortBy`, and `isSorted`, `isSortedBy`, `isSortedWith`, with `Descending` variants |
| [Comparators](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#comparators) | `compareBy`, `compareByDescending`, `compareByWith`, `thenBy`, `thenByDescending`, `reversed`, `naturalOrder`, `reverseOrder`, `nullsFirst`, `nullsLast`, `compareValues`, `compareValuesBy` |
| [Group and build maps](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#group-and-build-maps) | `associate`, `associateBy`, `associateWith`, `toMap`, `groupBy`, `groupingBy` with `eachCount`, `fold`, `reduce` and `aggregate` |
| [Maps](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#maps) | `mapKeys`, `mapValues`, `mapToList`, `mapNotNull`, `flatMap`, `filter`, `filterNot`, `filterKeys`, `filterValues`, `getValue`, `getOrElseIfMissing`, `toList` |
| [Lists](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#lists) | `takeLast`, `dropLast`, `takeLastWhile`, `dropLastWhile`, `slice`, `lastIndex`, `removeAll`, `retainAll`, `removeFirstOrNull`, `removeLastOrNull` |
| [Random elements](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#random-elements) | `shuffled`, `random`, `randomOrNull` |
| [Empty and null](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#empty-and-null) | `ifEmpty`, `orEmpty`, `isNullOrEmpty` |
| [Builders](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#builders) | `buildList`, `buildSet`, `buildMap` |
| [Scope functions](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#scope-functions) | `let`, `also`, `takeIf`, `takeUnless`, `repeat` |
| [Pairs and triples](https://pub.dev/documentation/ktx/latest/topics/Operators-topic.html#pairs-and-triples) | `Pair`, `Triple`, `first`, `second`, `third`, `to` |

`isSorted` and its variants are new in Kotlin 2.4. `allDistinct`, `allEqual`,
their `By` variants and `getOrElseIfMissing` are still experimental in Kotlin 2.5
and may change there.

## Kotlin functions that Dart already has

KTX does not duplicate these. Use the Dart member.

| Kotlin | Dart |
|---|---|
| `filter`, `filterIsInstance`, `filterNotNull` | `where`, `whereType<T>()`, `nonNulls` |
| `all`, `flatMap`, `joinToString` | `every`, `expand`, `join` |
| `drop`, `dropWhile`, `take`, `takeWhile` | `skip`, `skipWhile`, `take`, `takeWhile` |
| `plus` | `followedBy` or `[...a, ...b]` |
| `withIndex`, `indices` | `indexed`, `Iterable.generate(list.length)` |
| `distinct` | `toSet()` |
| `firstOrNull`, `lastOrNull`, `singleOrNull`, `getOrNull` | the same getters, and `elementAtOrNull` |
| `elementAtOrElse(i) { other }` | `elementAtOrNull(i) ?? other` |
| `asReversed`, `foldRight`, `reduceRight`, `reduceRightOrNull` | `list.reversed`, followed by `fold`, `reduce` or `reduceOrNull` |
| `foldRightIndexed`, `reduceRightIndexed`, `reduceRightIndexedOrNull` | `foldIndexed`, `reduceIndexed` or `reduceIndexedOrNull` on `list.reversed`; the index then counts from the end |
| `removeFirst`, `removeLast` | `removeAt(0)`, `removeLast` |
| `requireNoNulls` | `[for (final e in list) e!]` |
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
- `compareBy(comparator, selector)` is called `compareByWith`, and the infix
  function `then` is called `thenComparator`.
- A `bool` or an enum value is not comparable in Dart. Sort by
  `(e) => e.done ? 1 : 0` or by `(e) => e.level.index`.
- `max`, `min`, `maxOrNull`, `minOrNull`, `sum` and `average` are getters, the
  shape `package:collection` uses.
- `Map.map` is called `mapToList`, because Dart's own `Map.map` returns a map.
  Map callbacks receive `(key, value)` instead of an entry.
- `Iterable.min` orders doubles with `compareTo`, so it skips `NaN` where
  Kotlin returns it.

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

[CONTRIBUTING.md](CONTRIBUTING.md) explains what belongs in the package and how
to run the checks.
