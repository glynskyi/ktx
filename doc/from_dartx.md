# Moving from dartx

[dartx](https://pub.dev/packages/dartx) also brings Kotlin's collection
functions to Dart, and many names are the same. This guide compares KTX 2.1 with
dartx 1.2. Each row of the tables was run with both packages.

```diff
- import 'package:dartx/dartx.dart';
+ import 'package:ktx/ktx.dart';
```

Move one file at a time: a file that imports both packages does not compile
where a name is in both.

## What works differently

- **KTX returns lists.** In dartx `mapIndexed`, `filterNot`, `chunked` and most
  other functions are lazy: they do nothing until something reads the result. In
  KTX they are done when they return. Before calling one of them on an endless
  iterable, limit it with `take`.
- **An empty collection is an error, unless the name ends in `OrNull`.** `maxBy`
  and its relatives return `null` in dartx and throw a `StateError` in KTX. Use
  `maxByOrNull` to keep the behavior.
- **The index comes first** in every callback: `(index, element)`.
- **Map callbacks take the key and the value** as two arguments instead of an
  entry.
- **Pairs are records**: `(a, b)` instead of `Pair(a, b)`. `first` and `second`
  still work.

The compiler finds most of these. Check four things yourself:

- `maxBy`, `minBy`, `maxWith` and `minWith` on a collection that can be empty.
- `onEach` that relied on running later.
- The two arguments of an indexed callback on a collection of ints.
- A result of `binarySearch` that is compared with `-1`. When the element is
  missing, KTX returns `-(insertion point) - 1`, as Kotlin does.

## Same name, same call

`associateBy`, `associateWith`, `chunked`, `containsAll`, `count`, `distinctBy`,
`dropLast`, `dropLastWhile`, `filterKeys`, `filterNot`, `filterValues`,
`flatten`, `groupBy`, `lastIndex`, `mapIndexed`, `mapIndexedNotNull`,
`mapNotNull`, `none`, `onEach`, `orEmpty`, `shuffled`, `sorted`, `sortedBy`,
`sortedByDescending`, `sortedDescending`, `sortedWith`, `takeLast`, `windowed`
and `toList` on a map. In KTX `takeLast` and `takeLastWhile` need a `List`.

## A different name or call

Here `numbers` is a `List<int>`, `words` a `List<String>` and `prices` a
`Map<String, int>`.

| dartx | KTX |
|---|---|
| `numbers.max()`, `numbers.min()` | `numbers.maxOrNull`, `numbers.minOrNull` |
| `words.maxBy((w) => w.length)` | `words.maxByOrNull((w) => w.length)` |
| `words.minBy((w) => w.length)` | `words.minByOrNull((w) => w.length)` |
| `words.maxWith((a, b) => a.compareTo(b))` | `words.maxWithOrNull((a, b) => a.compareTo(b))` |
| `numbers.sum()`, `numbers.average()` | `numbers.sum`, `numbers.average` |
| `words.sumBy((w) => w.length)` | `words.sumOf((w) => w.length)` |
| `words.averageBy((w) => w.length)` | `words.map((w) => w.length).average` |
| `words.sortedBy((w) => w.length).thenBy((w) => w)` | `words.sortedWith(compareBy((w) => w.length, (w) => w))` |
| `words.sortedBy((w) => w.length).thenByDescending((w) => w)` | `words.sortedWith(compareBy<String>((w) => w.length).thenByDescending((w) => w))` |
| `numbers.zip(words, (n, w) => '$n$w')` | `numbers.zipWith(words, (n, w) => '$n$w')` |
| `numbers.partition((n) => n > 1)[0]` | `numbers.partition((n) => n > 1).first` |
| `words.associate((w) => MapEntry(w, w.length))` | `words.associate((w) => (w, w.length))` |
| `words.filterIndexed((w, index) => index > 0)` | `words.filterIndexed((index, w) => index > 0)` |
| `words.forEachIndexed((w, index) => print('$index$w'))` | `words.forEachIndexed((index, w) => print('$index$w'))` |
| `words.firstOrNullWhere((w) => w.length == 4)` | `words.find((w) => w.length == 4)` |
| `words.lastOrNullWhere((w) => w.length == 4)` | `words.findLast((w) => w.length == 4)` |
| `words.lastWhile((w) => w.length == 4)` | `words.takeLastWhile((w) => w.length == 4)` |
| `[1, 3, 5].binarySearch(4) == -1` | `[1, 3, 5].binarySearch(4) < 0` |
| `prices.filter((e) => e.value > 2)` | `prices.filter((name, price) => price > 2)` |
| `prices.filterNot((e) => e.value > 2)` | `prices.filterNot((name, price) => price > 2)` |
| `prices.mapKeys((e) => e.key.length)` | `prices.mapKeys((name, price) => name.length)` |
| `prices.mapValues((e) => e.value * 2)` | `prices.mapValues((name, price) => price * 2)` |
| `prices.mapEntries((e) => '${e.key}: ${e.value}')` | `prices.mapToList((name, price) => '$name: $price')` |
| `prices.getOrElse('milk', () => 0)` | `prices.getOrElseIfMissing('milk', () => 0)` |
| `prices.maxBy((e) => e.value)` | `prices.entries.maxByOrNull((e) => e.value)` |
| `prices.count((e) => e.value > 2)` | `prices.entries.count((e) => e.value > 2)` |
| `Pair('a', 1).first` | `('a', 1).first` |

A `Comparator` has `thenComparator` and `reversed()` in KTX for `compose` and
`reverse()`. `average` of an empty collection is `NaN` instead of an error.

## Already in Dart

KTX leaves out what Dart itself can do.

| dartx | Dart |
|---|---|
| `numbers.filter((n) => n > 1)` | `numbers.where((n) => n > 1)` |
| `[1, null].filterNotNull()`, `[1, null].whereNotNull()` | `[1, null].nonNulls`, `[1, null].nonNulls` |
| `numbers.all((n) => n > 1)` | `numbers.every((n) => n > 1)` |
| `words.flatMap((w) => [w, w])` | `words.expand((w) => [w, w])` |
| `words.joinToString(separator: '-')` | `words.join('-')` |
| `numbers.drop(1)`, `numbers.takeFirst(2)` | `numbers.skip(1)`, `numbers.take(2)` |
| `numbers.dropWhile((n) => n > 2)`, `numbers.firstWhile((n) => n > 2)` | `numbers.skipWhile((n) => n > 2)`, `numbers.takeWhile((n) => n > 2)` |
| `numbers.slice(0, 1)` | `numbers.sublist(0, 2)` |
| `[1, 2, 1].distinct()` | `[1, 2, 1].toSet()` |
| `numbers.elementAtOrDefault(9, 0)` | `numbers.elementAtOrNull(9) ?? 0` |
| `numbers.second` | `numbers.elementAt(1)` |
| `numbers.append([7])`, `numbers.prepend([7])` | `[...numbers, 7]`, `[7, ...numbers]` |
| `numbers.intersect([1, 2])` | `numbers.toSet().intersection({1, 2})` |
| `numbers.union([1, 7])` | `{...numbers, 1, 7}` |
| `numbers.containsAny([1, 7])` | `numbers.any([1, 7].contains)` |
| `prices.all((name, price) => price > 2)` | `prices.entries.every((e) => e.value > 2)` |
| `numbers.indices` | `Iterable.generate(numbers.length)` |

`numbers.except([1])` and `numbers - [1]` become
`numbers.filterNot([1].contains)`. To swap two elements, write
`(list[0], list[1]) = (list[1], list[0])`.

## Not in KTX

KTX has only collections, comparators, scope functions and pairs. It has no
counterpart for the dartx helpers for strings, numbers, ranges, functions and
files, or for `median` and `cycle`.

`package:collection` has `splitBetween` for `chunkWhile` and `splitWhen`,
`lowerBound`, and `IterableEquality` for `contentEquals`.
[KTX works next to it](https://pub.dev/packages/ktx#using-ktx-with-packagecollection).
