## 2.0.1

* Added a logo and a picture of the operators. The library code is unchanged.

## 2.0.0

A rewrite for Dart 3.14 that follows the Kotlin 2.5 standard library. The
package grows from 16 functions to about 130.

### Breaking changes

| 1.x | 2.0.0 |
|---|---|
| `sortBy(f)` and `sortByDescending(f)` returned a sorted copy | Use `sortedBy(f)` and `sortedByDescending(f)`. `sortBy` and `sortByDescending` now sort a `List` in place and return nothing, as in Kotlin |
| `sumBy(f)` | `sumOf(f)`, which returns an `int`, a `double` or a `num` depending on the selector |
| `zip(other, f)` | `zipWith(other, f)`. `zip(other)` now returns a list of pairs |
| `Pair(a, b)` | `(a, b)`. `Pair<A, B>` is now a typedef of the record type `(A, B)`; type annotations, `.first`, `.second`, equality and `toString()` are unchanged |
| Extensions `ktx`, `mapKtx`, `ObjectExtension` | Renamed to `Ktx...` names. This matters only in `show`, `hide` or an explicit application such as `ktx(list)` |
| `mapNotNull<R>` | `R` is now bounded by `Object`, so an explicit nullable type argument no longer compiles |
| Dart `>=2.12.0` | Dart `^3.14.0` |

All of these are compile-time errors in old code. None changes behavior
silently.

### Deprecated

* `sortTo`. Use `sortedWith`.

### Fixed

* Sorting is now stable. The 1.x documentation said so, but `List.sort` does
  not keep equal elements in their original order.

### Added

* Transforming: `mapIndexedNotNull`, `flatMapIndexed`, `flatten`, `filterNot`,
  `filterIndexed`, `zip` (pairs), `zipWith`, `zipWithNext`, `unzip`, `chunked`,
  `windowed`, `partition`, `distinctBy`, `runningFold`, `scan`,
  `runningReduce`, `foldIndexed`, `reduceIndexed`, `reduceOrNull`, `onEach`,
  `onEachIndexed`, `forEachIndexed`, `shuffled`, `random`, `randomOrNull`,
  `ifEmpty`, `orEmpty`, `isNullOrEmpty`.
* Aggregating and searching: `count`, `none`, `sumOf`, `sum`, `average`, `max`,
  `min`, `maxBy`, `minBy`, `maxOf`, `minOf`, `maxWith`, `minWith` (each with an
  `OrNull` variant), `find`, `findLast`, `firstNotNullOf`,
  `firstNotNullOfOrNull`, `indexOfFirst`, `indexOfLast`.
* From Kotlin 2.4: `isSorted`, `isSortedDescending`, `isSortedBy`,
  `isSortedByDescending`, `isSortedWith`, and the still experimental
  `allDistinct`, `allDistinctBy`, `allEqual`, `allEqualBy`,
  `getOrElseIfMissing`.
* Sorting: `sorted`, `sortedDescending`, `sortedBy`, `sortedByDescending`,
  `sortedWith`, and in place `sortBy`, `sortByDescending`, `sortDescending`.
* Maps and grouping: `associate`, `associateWith`, `toMap`, `groupingBy` with
  `eachCount`, `fold`, `reduce` and `aggregate`, `mapKeys`, `mapValues`,
  `mapNotNull`, `flatMap`, `filter`, `filterNot`, `filterKeys`, `filterValues`,
  `getValue`, `toList`.
* Lists: `lastIndex`, `slice`, `takeLast`, `dropLast`, `takeLastWhile`,
  `dropLastWhile`, `binarySearch`, `binarySearchBy`.
* Builders: `buildList`, `buildSet`, `buildMap`.
* Comparators, in the new `package:ktx/comparisons.dart`: `compareBy`,
  `compareByDescending`, `compareValues`, `naturalOrder`, `reverseOrder`,
  `nullsFirst`, `nullsLast`, `thenBy`, `thenByDescending`, `reversed`.
* Scope functions: `also`, `takeIf`, `takeUnless`, and `repeat`.
* Tuples: `Triple`, `third`, `toList`, `to`.

### Other

* Extensions are split into small named groups, so a name shared with
  `package:collection` can be resolved with one `hide`. See the README.
* Replaced `pedantic` with `lints`, and Travis CI with GitHub Actions.

## 1.1.6

* Added `sumBy` function

## 1.1.5

* Fixed the pub badges

## 1.1.4

* Added `mapIndexed` function

## 1.1.3

* Added the tests to cover Pair

## 1.1.2

* Updated the Travis and Coveralls badges

## 1.1.1

* Added the static analyzer rules
* Added the tests to cover null-safety

## 1.1.0

* Opted into the null safety

## 1.0.9

* Added the generic argument for `let` function

## 1.0.8

* Added `let` function

## 1.0.7

* Added `Pair` class
* Addes `zip` function

## 1.0.6

* Added `mapNotNull` function

## 1.0.5

* Added `groupBy` function

## 1.0.4

* Added `sortBy` function
* Added `sortByDescending` function

## 1.0.2

* Changed `mapToList` signature for convenience

## 1.0.1

* Added `mapToList` function

## 1.0.0

* Stabilized the collections API

## 0.0.3

* Upgraded the SDK restrictions

## 0.0.2

* Added an example for `associateBy` function

## 0.0.1

* Added `associateBy` function
