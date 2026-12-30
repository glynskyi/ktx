## 2.5.0

### Added

* `groupingBy` can now continue a calculation across pages or batches.
  Use `eachCountTo`, `foldTo`, `reduceTo` or `aggregateTo` to update an
  existing map and return it. Each call reads its input once and keeps
  existing values for keys absent from the batch.
* `foldWithKey` and `foldWithKeyTo` let you choose a starting value for
  each new key, such as a separate set for each product. The operation
  runs on every item, including the first item for that key.

Existing signatures and the Dart 3.8 minimum are unchanged. KTX has no
runtime dependencies.

## 2.4.1

### Performance

* `windowedTransform` and `chunkedTransform` now read the source range
  directly for `fold`, `sum`, `sumOf` and `average` on list inputs.
  Each window still accumulates its values from left to right.
* For other iterables, iterating a window now reads directly from the
  shared queue. The input is still read once, buffering at most one window.

## 2.4.0

### Added

* `windowedTransform` computes one result per sliding window. For example,
  `[1, 2, 6, 4].windowedTransform(2, (w) => w.average)` returns
  `[1.5, 4.0, 5.0]` without building a list of all the windows.
* `chunkedTransform` processes non-overlapping batches and includes the
  last batch even if it is shorter. Both methods also work on strings,
  passing each substring to the callback.
* `zipWithNextTransform` passes adjacent elements to a callback in order.
  Use `readings.zipWithNextTransform((a, b) => b - a)` for successive changes.

On iterables, the window or batch is a temporary read-only view. To keep
it, call `toList()` inside the callback. Lists are read directly and other
iterables buffer at most one window. The results are eager, growable lists.

Existing signatures and the Dart 3.8 minimum are unchanged. KTX has no
runtime dependencies.

## 2.3.0

### Added

* `groupByTransform` groups by one field and collects another in a single
  pass. For example, `fruits.groupByTransform((f) => f.color, (f) => f.name)`
  collects fruit names by color in input order.
* `associateByTransform` keeps the last transformed value for each key.
  Keys stay in order of first appearance.
* `groupByTransformTo` and `associateByTransformTo` write into an existing
  map and return it. The first appends to existing lists and the second
  replaces values for matching keys.

Existing calls keep their signatures. The minimum Dart SDK remains 3.8
and KTX still has no runtime dependencies.

### Verification

* Read the contract directly above each public member in `lib/`. The
  [inventory](https://github.com/glynskyi/ktx/blob/2.3.0/verification/coverage.md)
  now links to the corresponding `@law`. The binary search also records
  which indices are ruled out and how the remaining interval shrinks.
* Check the inline laws with Pur 0.20.0 in CI. Both solvers must detect
  13 deliberately false specifications with the implementations unchanged.

## 2.2.2

### Verification

* KTX now checks contracts with [Pur](https://pub.dev/packages/pur) in CI.
  The approach was inspired by the [Rattle language](https://github.com/anthropics/rattle).
  The [inventory](https://github.com/glynskyi/ktx/blob/2.2.2/verification/coverage.md)
  lists the properties checked for all 242 public API entries, including
  selector calls and stable sorting. See the [verification guide](https://pub.dev/documentation/ktx/2.2.2/topics/Verification-topic.html)
  for assumptions and examples.
* The checks caught an equality issue in the new `containsAll` optimization
  before release. A list uses its own equality even if the requested set
  treats `'A'` and `'a'` as equal.
* The minimum Dart SDK remains 3.8. KTX has no runtime dependencies.

### Faster

The results stay the same. The numbers are for 1,000 elements in a native build,
such as a Flutter app on a phone.

* Records: many functions checked the type of each record they stored, which
  often took longer than all their other work. Sorting the result of `zip` is up
  to 20 times faster, `zip` and `zipWithNext` over 20 times, and `partition` and
  `groupBy` for records over 10 times. `eachCount`, `distinctBy` and
  `associateBy` with a record as the key are 5 to 15 times faster.
* `mapIndexed`, `filterIndexed`, `forEachIndexed`, `indexOfFirst` and `zipWith`
  are 2 to 3 times faster, and most of them on the web too.
* `max`, `min`, `maxBy`, `maxWith` and their relatives are up to 1.7 times
  faster.
* `containsAll` for a few elements of a long list is 3 times faster. `random`
  for a set, `binarySearch` and `buildMap` are at least 4 times faster.
* Strings: `reversed` is 4 times faster, and `lines`, `trimIndent`, `trimMargin`
  and `prependIndent` about 1.5 times. `isBlank` stops at the first letter
  instead of copying the text.

## 2.2.1

* Fixed `sortedBy`, `sortedByDescending`, `sortBy` and `sortByDescending` for a
  collection with a single element. They did not call the selector, although the
  documentation promises one call for each element. A selector that throws for
  that element now throws there too, as it does in a longer collection.

## 2.2.0

### Added

* Strings: 33 functions of `kotlin.text`, also in `package:ktx/strings.dart`.
  * Cut: `substringBefore`, `substringAfter`, `substringBeforeLast`,
    `substringAfterLast`, `removePrefix`, `removeSuffix`, `removeSurrounding`,
    `take`, `drop`, `takeLast`, `dropLast`.
  * Split and compare: `chunked`, `windowed`, `lines`, `commonPrefixWith`,
    `commonSuffixWith`.
  * Change: `replaceBefore`, `replaceAfter`, `replaceBeforeLast`,
    `replaceAfterLast`, `replaceFirstChar`, `reversed`, `trimIndent`,
    `trimMargin`, `prependIndent`.
  * Blank and empty: `isBlank`, `isNotBlank`, `ifBlank`, `ifEmpty`,
    `isNullOrBlank`, `isNullOrEmpty`, `orEmpty`.
  * `buildString`.
* Maps: `any`, `all`, `none`, `count`, `onEach` and `onEachIndexed`, and each
  with an `OrNull` variant `firstNotNullOf`, `maxBy`, `maxOf`, `maxWith`,
  `maxOfWith`, `minBy`, `minOf`, `minWith` and `minOfWith`. These needed
  `.entries` before.
* Lists: `sortWith`, which sorts in place and keeps equal elements in order.

If your project has its own extension on `String` with one of these names, the
analyzer reports the call as ambiguous. Remove your version, or import KTX with
`hide KtxString` or `hide KtxNullableString`. For an extension on `Map` it is
`hide KtxMapAggregate`.

### Changed

* `onEach` and `onEachIndexed` compute a lazy iterable, such as the result of
  `map`, once and return a list of what they computed. They used to return the
  iterable itself, so its functions ran again for whoever read the result. Lists,
  sets and queues are still returned as they are.

### Fixed

* Sorting, `maxBy`, `compareBy` and the other functions that compare accept a
  selector of the type `Comparable`, as in
  `rows.sortedBy((row) => row[column] as Comparable)`. That did not compile.
* `reduceIndexedOrNull` threw or gave a wrong result for an iterable that can be
  read only once.
* `windowed` with `partialWindows` threw a `RangeError` for a size close to the
  largest `int`.
* `indexOfLast` on a list searches from the end, so it stops at the first match.

## 2.1.1

* Rewrote the package description and changed the topics, to make the package
  easier to find on pub.dev. The library code is unchanged.

## 2.1.0

### Faster sorting

* Sorting 1,000 elements is at least 15 times faster in a native build, and 1.3
  to 3 times faster in a web build. 2.0 kept equal elements in order by sorting
  a list of records; now a merge sort does it. This applies to `sorted`,
  `sortedBy`, `sortedWith`, `sortBy` and their `Descending` variants.
* `sortedBy`, `sortBy` and their `Descending` variants call the selector once
  for each element instead of twice for each comparison.

### Works with more projects

* The minimum version of Dart is 3.8 instead of 3.14.
* `package:ktx/with_collection.dart` has all of KTX except the names that
  `package:collection` also has. Import it next to that package, and there is
  nothing to hide.
* `dart fix --apply` updates calls from KTX 1.x: `sumBy`, `sortBy` and
  `sortByDescending`. See the README for what it cannot change.

### Added

* Collections: `containsAll`, `reduceIndexedOrNull`, `runningFoldIndexed`,
  `runningReduceIndexed`, `scanIndexed`, `maxOfWith` and `minOfWith` (each with
  an `OrNull` variant), and `toMap` on map entries.
* Lists: `removeAll`, `retainAll`, `removeFirstOrNull`, `removeLastOrNull`.
* Comparators: `compareValuesBy`, `compareByWith`, `thenComparator`,
  `thenDescending`. `compareBy` takes up to five selectors. `nullsFirst` and
  `nullsLast` work without a comparator, so
  `sortedWith(compareByWith(nullsLast(), selector))` sorts by a property with
  `null` last.

### Changed

* The analyzer reports `unused_result` when the result of a function that
  returns a changed copy, such as `sortedBy` or `filterNot`, is ignored. That is
  a new warning for code like `list.sortedBy(...);`, which never had an effect.

### Documentation

* A page with every function, an example for each and 21 animations.
* Recipes for 29 common questions, and a guide for moving from `dartx`.
* The README lists the Dart equivalent of 15 more Kotlin functions.
* A test runs every example and compares the results with the documentation.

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
