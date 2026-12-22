<!-- Written by tool/generate.dart from the doc comments. Do not edit. -->

# Operators

Everything in KTX on one page: 151 functions, each with an example that a test
runs. A comment in an example is what `print` shows. The link below an example
leads to the signature.

- **[Transform](#transform):** [mapNotNull](#mapnotnull), [mapNotNullTo](#mapnotnullto), [mapIndexed](#mapindexed), [mapIndexedTo](#mapindexedto), [mapIndexedNotNull](#mapindexednotnull), [flatMapIndexed](#flatmapindexed), [flatten](#flatten), [onEach](#oneach), [onEachIndexed](#oneachindexed), [forEachIndexed](#foreachindexed)
- **[Filter](#filter):** [filterNot](#filternot), [filterIndexed](#filterindexed), [distinctBy](#distinctby), [partition](#partition)
- **[Split and pair](#split-and-pair):** [chunked](#chunked), [windowed](#windowed), [zip](#zip), [zipWith](#zipwith), [zipWithNext](#zipwithnext), [unzip](#unzip)
- **[Accumulate](#accumulate):** [reduceOrNull](#reduceornull), [reduceIndexed](#reduceindexed), [reduceIndexedOrNull](#reduceindexedornull), [foldIndexed](#foldindexed), [runningFold](#runningfold), [runningFoldIndexed](#runningfoldindexed), [runningReduce](#runningreduce), [runningReduceIndexed](#runningreduceindexed), [scan](#scan), [scanIndexed](#scanindexed)
- **[Count, sum and check](#count-sum-and-check):** [count](#count), [none](#none), [sumOf](#sumof), [sum](#sum), [average](#average), [containsAll](#containsall), [allDistinct](#alldistinct), [allDistinctBy](#alldistinctby), [allEqual](#allequal), [allEqualBy](#allequalby)
- **[Largest and smallest](#largest-and-smallest):** [max](#max), [maxOrNull](#maxornull), [maxBy](#maxby), [maxByOrNull](#maxbyornull), [maxOf](#maxof), [maxOfOrNull](#maxofornull), [maxWith](#maxwith), [maxWithOrNull](#maxwithornull), [maxOfWith](#maxofwith), [maxOfWithOrNull](#maxofwithornull), [min](#min), [minOrNull](#minornull), [minBy](#minby), [minByOrNull](#minbyornull), [minOf](#minof), [minOfOrNull](#minofornull), [minWith](#minwith), [minWithOrNull](#minwithornull), [minOfWith](#minofwith), [minOfWithOrNull](#minofwithornull)
- **[Search](#search):** [find](#find), [findLast](#findlast), [firstNotNullOf](#firstnotnullof), [firstNotNullOfOrNull](#firstnotnullofornull), [indexOfFirst](#indexoffirst), [indexOfLast](#indexoflast), [binarySearch](#binarysearch), [binarySearchBy](#binarysearchby)
- **[Sort](#sort):** [sorted](#sorted), [sortedDescending](#sorteddescending), [sortedBy](#sortedby), [sortedByDescending](#sortedbydescending), [sortedWith](#sortedwith), [sortBy](#sortby), [sortByDescending](#sortbydescending), [sortDescending](#sortdescending), [isSorted](#issorted), [isSortedDescending](#issorteddescending), [isSortedBy](#issortedby), [isSortedByDescending](#issortedbydescending), [isSortedWith](#issortedwith)
- **[Comparators](#comparators):** [compareBy](#compareby), [compareByDescending](#comparebydescending), [compareByWith](#comparebywith), [thenBy](#thenby), [thenByDescending](#thenbydescending), [thenComparator](#thencomparator), [thenDescending](#thendescending), [reversed](#reversed), [naturalOrder](#naturalorder), [reverseOrder](#reverseorder), [nullsFirst](#nullsfirst), [nullsLast](#nullslast), [compareValues](#comparevalues), [compareValuesBy](#comparevaluesby)
- **[Group and build maps](#group-and-build-maps):** [associate](#associate), [associateBy](#associateby), [associateByTo](#associatebyto), [associateWith](#associatewith), [toMap](#tomap), [groupBy](#groupby), [groupByTo](#groupbyto), [groupingBy](#groupingby), [eachCount](#eachcount-grouping), [fold](#fold-grouping), [reduce](#reduce-grouping), [aggregate](#aggregate-grouping)
- **[Maps](#maps):** [mapKeys](#mapkeys), [mapValues](#mapvalues), [mapToList](#maptolist), [mapToListTo](#maptolistto), [mapNotNull](#mapnotnull-map), [flatMap](#flatmap-map), [filter](#filter-map), [filterNot](#filternot-map), [filterKeys](#filterkeys), [filterValues](#filtervalues), [getValue](#getvalue), [getOrElseIfMissing](#getorelseifmissing), [toList](#tolist-map)
- **[Lists](#lists):** [lastIndex](#lastindex), [takeLast](#takelast), [dropLast](#droplast), [takeLastWhile](#takelastwhile), [dropLastWhile](#droplastwhile), [slice](#slice), [removeAll](#removeall), [retainAll](#retainall), [removeFirstOrNull](#removefirstornull), [removeLastOrNull](#removelastornull)
- **[Random elements](#random-elements):** [shuffled](#shuffled), [random](#random), [randomOrNull](#randomornull)
- **[Empty and null](#empty-and-null):** [ifEmpty](#ifempty), [orEmpty](#orempty), [isNullOrEmpty](#isnullorempty)
- **[Builders](#builders):** [buildList](#buildlist), [buildSet](#buildset), [buildMap](#buildmap)
- **[Scope functions](#scope-functions):** [let](#let), [also](#also), [takeIf](#takeif), [takeUnless](#takeunless), [repeat](#repeat)
- **[Pairs and triples](#pairs-and-triples):** [Pair](#pair), [Triple](#triple), [first](#first), [second](#second), [third](#third), [to](#to), [toList](#tolist-pair)

## Transform

### mapNotNull

Returns a list with only the non-null results of applying `transform` to
each element.

```dart
['1', 'x', '3'].mapNotNull(int.tryParse); // [1, 3]
```

![Animated example of mapNotNull](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/mapNotNull.svg)

[`mapNotNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/mapNotNull.html)

### mapNotNullTo

Applies `transform` to each element and appends only the non-null results
to `destination`, which is returned.

```dart
['2', 'x'].mapNotNullTo([1], int.tryParse); // [1, 2]
```

[`mapNotNullTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/mapNotNullTo.html)

### mapIndexed

Returns a list with the results of applying `transform` to each element
and its index.

```dart
['a', 'b'].mapIndexed((index, e) => '$index$e'); // [0a, 1b]
```

![Animated example of mapIndexed](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/mapIndexed.svg)

[`mapIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/mapIndexed.html)

### mapIndexedTo

Applies `transform` to each element and its index and appends the results
to `destination`, which is returned.

```dart
['b', 'c'].mapIndexedTo(['a'], (index, e) => '$index$e'); // [a, 0b, 1c]
```

[`mapIndexedTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/mapIndexedTo.html)

### mapIndexedNotNull

Returns a list with only the non-null results of applying `transform` to
each element and its index.

```dart
['a', 'b', 'c'].mapIndexedNotNull((i, e) => i.isEven ? e : null); // [a, c]
```

[`mapIndexedNotNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/mapIndexedNotNull.html)

### flatMapIndexed

Returns a single list with all elements produced by applying `transform`
to each element and its index.

```dart
['a', 'b'].flatMapIndexed((i, e) => List.filled(i + 1, e)); // [a, b, b]
```

[`flatMapIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/flatMapIndexed.html)

### flatten

Returns a single list with all elements of all nested collections.

```dart
[[1, 2], [3]].flatten(); // [1, 2, 3]
```

![Animated example of flatten](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/flatten.svg)

[`flatten` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableOfIterables/flatten.html)

### onEach

Calls `action` on each element and returns this collection.

A list or a set returns itself with its own type.

```dart
[1, 2].map((e) => e * 2).onEach(print).toList(); // 2, 4
```

[`onEach` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/onEach.html)

### onEachIndexed

Calls `action` on each element together with its index and returns this
collection.

A list or a set returns itself with its own type.

```dart
['a', 'b'].onEachIndexed((index, e) => print('$index: $e')); // 0: a, 1: b
```

[`onEachIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/onEachIndexed.html)

### forEachIndexed

Calls `action` on each element together with its index.

```dart
['a', 'b'].forEachIndexed((index, e) => print('$index: $e')); // 0: a, 1: b
```

[`forEachIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/forEachIndexed.html)

## Filter

### filterNot

Returns a list with the elements that do not satisfy `predicate`.

```dart
[1, 2, 3, 4].filterNot((e) => e.isEven); // [1, 3]
```

![Animated example of filterNot](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/filterNot.svg)

[`filterNot` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/filterNot.html)

### filterIndexed

Returns a list with the elements that satisfy `predicate`, which also
receives the index of each element.

```dart
['a', 'b', 'c'].filterIndexed((index, _) => index != 1); // [a, c]
```

[`filterIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/filterIndexed.html)

### distinctBy

Returns a list with only the first element for each distinct key returned
by `selector`.

```dart
['apple', 'avocado', 'banana'].distinctBy((e) => e[0]); // [apple, banana]
```

![Animated example of distinctBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/distinctBy.svg)

[`distinctBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/distinctBy.html)

### partition

Splits this collection into a pair of lists: the elements that satisfy
`predicate` and the elements that do not.

```dart
final (even, odd) = [1, 2, 3, 4].partition((e) => e.isEven);
// ([2, 4], [1, 3])
```

![Animated example of partition](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/partition.svg)

[`partition` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/partition.html)

## Split and pair

### chunked

Splits this collection into lists of at most `size` elements.

The last list may have fewer elements than `size`. Throws an
`ArgumentError` when `size` is not positive.

```dart
[1, 2, 3, 4, 5].chunked(2); // [[1, 2], [3, 4], [5]]
```

![Animated example of chunked](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/chunked.svg)

[`chunked` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/chunked.html)

### windowed

Returns a list of snapshots of a window of the given `size` sliding along
this collection with the given `step`.

Trailing windows with fewer than `size` elements are dropped unless
`partialWindows` is `true`. Throws an `ArgumentError` when `size` or
`step` is not positive.

```dart
[1, 2, 3, 4].windowed(2); // [[1, 2], [2, 3], [3, 4]]
[1, 2, 3, 4].windowed(3, step: 2, partialWindows: true); // [[1, 2, 3], [3, 4]]
```

![Animated example of windowed](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/windowed.svg)

[`windowed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/windowed.html)

### zip

Returns a list of pairs built from the elements of this collection and
`other` with the same index.

The result has the length of the shorter collection.

```dart
['Ann', 'Bob'].zip([31, 27]); // [(Ann, 31), (Bob, 27)]

for (final (name, age) in ['Ann', 'Bob'].zip([31, 27])) {
  print('$name is $age'); // Ann is 31, Bob is 27
}
```

![Animated example of zip](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/zip.svg)

[`zip` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/zip.html)

### zipWith

Returns a list of values built by applying `transform` to the elements of
this collection and `other` with the same index.

The result has the length of the shorter collection.

```dart
[1, 2, 3].zipWith([10, 20], (a, b) => a + b); // [11, 22]
```

[`zipWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/zipWith.html)

### zipWithNext

Returns a list of pairs of each two adjacent elements.

The result is empty when this collection has fewer than two elements.

```dart
[1, 2, 3].zipWithNext(); // [(1, 2), (2, 3)]
```

![Animated example of zipWithNext](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/zipWithNext.svg)

[`zipWithNext` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/zipWithNext.html)

### unzip

Returns a pair of lists: the first values of every pair and the second
values of every pair.

```dart
final (names, ages) = [('Ann', 31), ('Bob', 27)].unzip();
// ([Ann, Bob], [31, 27])
```

![Animated example of unzip](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/unzip.svg)

[`unzip` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableOfPairs/unzip.html)

## Accumulate

### reduceOrNull

Like `Iterable.reduce`, but returns `null` instead of throwing when this
collection is empty.

```dart
<int>[].reduceOrNull((a, b) => a + b); // null
```

[`reduceOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/reduceOrNull.html)

### reduceIndexed

Accumulates a value starting with the first element and applying
`operation` from left to right to the current accumulator, each following
element and its index.

Throws a `StateError` when this collection is empty.

```dart
[1, 2, 3].reduceIndexed((index, sum, e) => sum + index * e); // 9
```

[`reduceIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/reduceIndexed.html)

### reduceIndexedOrNull

Like `reduceIndexed`, but returns `null` instead of throwing when this
collection is empty.

```dart
<int>[].reduceIndexedOrNull((index, sum, e) => sum + index * e); // null
```

[`reduceIndexedOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/reduceIndexedOrNull.html)

### foldIndexed

Accumulates a value starting with `initial` and applying `operation` from
left to right to the current accumulator, each element and its index.

```dart
[10, 20].foldIndexed(0, (index, sum, e) => sum + index * e); // 20
```

[`foldIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/foldIndexed.html)

### runningFold

Returns a list with every successive accumulation value, starting with
`initial`.

The result always has one more element than this collection.

```dart
[1, 2, 3].runningFold(0, (sum, e) => sum + e); // [0, 1, 3, 6]
```

![Animated example of runningFold](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/runningFold.svg)

[`runningFold` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/runningFold.html)

### runningFoldIndexed

Returns a list with every successive accumulation value, starting with
`initial`. The `operation` also receives the index of each element.

The result always has one more element than this collection.

```dart
['a', 'b'].runningFoldIndexed('', (index, text, e) => '$text$index$e');
// [, 0a, 0a1b]
```

[`runningFoldIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/runningFoldIndexed.html)

### runningReduce

Returns a list with every successive accumulation value, starting with
the first element.

The result has as many elements as this collection.

```dart
[1, 2, 3].runningReduce((sum, e) => sum + e); // [1, 3, 6]
```

[`runningReduce` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/runningReduce.html)

### runningReduceIndexed

Returns a list with every successive accumulation value, starting with
the first element. The `operation` also receives the index of each
following element.

The result has as many elements as this collection.

```dart
[1, 2, 3].runningReduceIndexed((index, sum, e) => sum + index * e); // [1, 3, 9]
```

[`runningReduceIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/runningReduceIndexed.html)

### scan

The same as `runningFold`.

```dart
[1, 2, 3].scan(0, (sum, e) => sum + e); // [0, 1, 3, 6]
```

[`scan` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/scan.html)

### scanIndexed

The same as `runningFoldIndexed`.

```dart
[5, 5, 5].scanIndexed(0, (index, sum, e) => sum + index * e); // [0, 0, 5, 15]
```

[`scanIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/scanIndexed.html)

## Count, sum and check

### count

Returns the number of elements that satisfy `predicate`, or the number of
all elements when no predicate is given.

```dart
[1, 2, 3, 4].count((e) => e.isEven); // 2
```

[`count` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableCount/count.html)

### none

Whether no element satisfies `predicate`, or whether this collection is
empty when no predicate is given.

```dart
[1, 3, 5].none((e) => e.isEven); // true
```

[`none` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableCount/none.html)

### sumOf

Returns the sum of the values produced by `selector` for each element.

The result is an `int` when `selector` returns ints and a `double` when
it returns doubles; an empty collection gives zero of that type.

```dart
['apple', 'fig'].sumOf((e) => e.length); // 8
[1, 2].sumOf((e) => e / 2); // 1.5
```

![Animated example of sumOf](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/sumOf.svg)

[`sumOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/sumOf.html)

### sum

The sum of all elements.

The result has the element type, so a list of ints sums to an `int`. An
empty collection gives zero.

```dart
[1, 2, 3].sum; // 6
[0.5, 1.5].sum; // 2.0
```

[`sum` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNumIterable/sum.html)

### average

The average of all elements, or `NaN` when this collection is empty.

```dart
[1, 2, 4].average; // 2.3333333333333335
```

[`average` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNumIterable/average.html)

### containsAll

Whether this collection contains every one of `elements`.

```dart
[1, 2, 3].containsAll([3, 1]); // true
[1, 2, 3].containsAll([3, 4]); // false
```

[`containsAll` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/containsAll.html)

### allDistinct

Whether no two elements are equal.

Elements are compared with `==`; an empty collection has only distinct
elements. Experimental in Kotlin 2.5, so it may still change upstream.

```dart
[1, 2, 3].allDistinct(); // true
[1, 2, 1].allDistinct(); // false
```

[`allDistinct` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/allDistinct.html)

### allDistinctBy

Whether `selector` produces a different value for every element.

Values are compared with `==`. Experimental in Kotlin 2.5, so it may
still change upstream.

```dart
['fig', 'pear', 'kiwi'].allDistinctBy((e) => e.length); // false
```

[`allDistinctBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/allDistinctBy.html)

### allEqual

Whether all elements are equal to each other.

The first element is compared with every other one using `==`; an empty
collection has only equal elements. Experimental in Kotlin 2.5, so it may
still change upstream.

```dart
[7, 7, 7].allEqual(); // true
```

[`allEqual` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/allEqual.html)

### allEqualBy

Whether `selector` produces the same value for every element.

Values are compared with `==`. Experimental in Kotlin 2.5, so it may
still change upstream.

```dart
['pear', 'kiwi'].allEqualBy((e) => e.length); // true
```

[`allEqualBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/allEqualBy.html)

## Largest and smallest

### max

The largest element.

Throws a `StateError` when this collection is empty.

```dart
[3, 9, 2].max; // 9
```

[`max` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/max.html)

### maxOrNull

The largest element, or `null` when this collection is empty.

```dart
<int>[].maxOrNull; // null
```

[`maxOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/maxOrNull.html)

### maxBy

Returns the first element with the largest value of `selector`.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple', 'pear'].maxBy((e) => e.length); // apple
```

![Animated example of maxBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/maxBy.svg)

[`maxBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxBy.html)

### maxByOrNull

Returns the first element with the largest value of `selector`, or `null`
when this collection is empty.

```dart
<String>[].maxByOrNull((e) => e.length); // null
```

[`maxByOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxByOrNull.html)

### maxOf

Returns the largest value produced by `selector`.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].maxOf((e) => e.length); // 5
```

[`maxOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxOf.html)

### maxOfOrNull

Returns the largest value produced by `selector`, or `null` when this
collection is empty.

```dart
<String>[].maxOfOrNull((e) => e.length); // null
```

[`maxOfOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxOfOrNull.html)

### maxWith

Returns the first element that `comparator` orders last.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].maxWith(compareBy((e) => e.length)); // apple
```

[`maxWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxWith.html)

### maxWithOrNull

Returns the first element that `comparator` orders last, or `null` when
this collection is empty.

```dart
<String>[].maxWithOrNull(compareBy((e) => e.length)); // null
```

[`maxWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxWithOrNull.html)

### maxOfWith

Returns the value of `selector` that `comparator` orders last.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].maxOfWith(reverseOrder(), (e) => e.length); // 3
```

[`maxOfWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxOfWith.html)

### maxOfWithOrNull

Returns the value of `selector` that `comparator` orders last, or `null`
when this collection is empty.

```dart
<String>[].maxOfWithOrNull(reverseOrder(), (e) => e.length); // null
```

[`maxOfWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxOfWithOrNull.html)

### min

The smallest element.

Throws a `StateError` when this collection is empty.

```dart
[3, 9, 2].min; // 2
```

[`min` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/min.html)

### minOrNull

The smallest element, or `null` when this collection is empty.

```dart
<int>[].minOrNull; // null
```

[`minOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/minOrNull.html)

### minBy

Returns the first element with the smallest value of `selector`.

Throws a `StateError` when this collection is empty.

```dart
['apple', 'fig', 'pear'].minBy((e) => e.length); // fig
```

[`minBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minBy.html)

### minByOrNull

Returns the first element with the smallest value of `selector`, or
`null` when this collection is empty.

```dart
<String>[].minByOrNull((e) => e.length); // null
```

[`minByOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minByOrNull.html)

### minOf

Returns the smallest value produced by `selector`.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].minOf((e) => e.length); // 3
```

[`minOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minOf.html)

### minOfOrNull

Returns the smallest value produced by `selector`, or `null` when this
collection is empty.

```dart
<String>[].minOfOrNull((e) => e.length); // null
```

[`minOfOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minOfOrNull.html)

### minWith

Returns the first element that `comparator` orders first.

Throws a `StateError` when this collection is empty.

```dart
['apple', 'fig'].minWith(compareBy((e) => e.length)); // fig
```

[`minWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minWith.html)

### minWithOrNull

Returns the first element that `comparator` orders first, or `null` when
this collection is empty.

```dart
<String>[].minWithOrNull(compareBy((e) => e.length)); // null
```

[`minWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minWithOrNull.html)

### minOfWith

Returns the value of `selector` that `comparator` orders first.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].minOfWith(reverseOrder(), (e) => e.length); // 5
```

[`minOfWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minOfWith.html)

### minOfWithOrNull

Returns the value of `selector` that `comparator` orders first, or `null`
when this collection is empty.

```dart
<String>[].minOfWithOrNull(reverseOrder(), (e) => e.length); // null
```

[`minOfWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minOfWithOrNull.html)

## Search

### find

Returns the first element that satisfies `predicate`, or `null` when
there is none.

```dart
[1, 2, 3, 4].find((e) => e.isEven); // 2
```

[`find` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/find.html)

### findLast

Returns the last element that satisfies `predicate`, or `null` when there
is none.

```dart
[1, 2, 3, 4].findLast((e) => e.isEven); // 4
```

[`findLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/findLast.html)

### firstNotNullOf

Returns the first non-null value produced by `transform`.

Throws a `StateError` when `transform` returns `null` for every element.

```dart
['x', '7', '9'].firstNotNullOf(int.tryParse); // 7
```

[`firstNotNullOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/firstNotNullOf.html)

### firstNotNullOfOrNull

Returns the first non-null value produced by `transform`, or `null` when
it returns `null` for every element.

```dart
['x', 'y'].firstNotNullOfOrNull(int.tryParse); // null
```

[`firstNotNullOfOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/firstNotNullOfOrNull.html)

### indexOfFirst

Returns the index of the first element that satisfies `predicate`, or
`-1` when there is none.

```dart
[1, 2, 3, 4].indexOfFirst((e) => e.isEven); // 1
```

[`indexOfFirst` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/indexOfFirst.html)

### indexOfLast

Returns the index of the last element that satisfies `predicate`, or `-1`
when there is none.

```dart
[1, 2, 3, 4].indexOfLast((e) => e.isEven); // 3
```

[`indexOfLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/indexOfLast.html)

### binarySearch

Searches this list, or the range from `fromIndex` to `toIndex`, for
`element` using binary search.

The list must be sorted in the order of `comparator`, which defaults to
the natural order of the elements. Returns the index of the element when
it is found; otherwise returns `-(insertion point) - 1`, where the
insertion point is the index at which the element should be inserted to
keep the list sorted.

```dart
[1, 3, 5, 7].binarySearch(5); // 2
[1, 3, 5, 7].binarySearch(4); // -3
```

[`binarySearch` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxListSearch/binarySearch.html)

### binarySearchBy

Searches this list, or the range from `fromIndex` to `toIndex`, for an
element whose `selector` value equals `key`, using binary search.

The list must be sorted by the value of `selector`. Returns the index of
the element when it is found; otherwise returns `-(insertion point) - 1`.

```dart
['fig', 'pear', 'apple'].binarySearchBy(4, (e) => e.length); // 1
```

[`binarySearchBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxListSearch/binarySearchBy.html)

## Sort

### sorted

Returns a new list with the elements in ascending natural order.

When `comparator` is given it is used instead of the natural order, which
is the same as `sortedWith`.

```dart
[3, 1, 2].sorted(); // [1, 2, 3]
```

[`sorted` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/sorted.html)

### sortedDescending

Returns a new list with the elements in descending natural order.

```dart
[3, 1, 2].sortedDescending(); // [3, 2, 1]
```

[`sortedDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/sortedDescending.html)

### sortedBy

Returns a new list with the elements ordered by the value of `selector`,
smallest first.

A `null` value sorts before any other. `selector` is called once for each
element.

A `bool` or an enum value cannot be compared in Dart: use `? 1 : 0` or its
`index` as the key.

```dart
['Xi', 'Alpha', 'Beta'].sortedBy((e) => e.length); // [Xi, Beta, Alpha]
```

![Animated example of sortedBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/sortedBy.svg)

[`sortedBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/sortedBy.html)

### sortedByDescending

Returns a new list with the elements ordered by the value of `selector`,
largest first.

A `null` value sorts after any other. `selector` is called once for each
element.

```dart
['Xi', 'Alpha', 'Beta'].sortedByDescending((e) => e.length); // [Alpha, Beta, Xi]
```

[`sortedByDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/sortedByDescending.html)

### sortedWith

Returns a new list with the elements ordered by `comparator`.

```dart
['pear', 'fig'].sortedWith(compareBy((e) => e.length)); // [fig, pear]
```

[`sortedWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/sortedWith.html)

### sortBy

Sorts this list in place by the value of `selector`, smallest first.

A `null` value sorts before any other. The sort is stable, and `selector`
is called once for each element. Use `sortedBy` to get a sorted copy
instead.

```dart
final words = ['pear', 'fig'];
words.sortBy((e) => e.length); // words is now [fig, pear]
```

[`sortBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxListSort/sortBy.html)

### sortByDescending

Sorts this list in place by the value of `selector`, largest first.

A `null` value sorts after any other. The sort is stable, and `selector`
is called once for each element. Use `sortedByDescending` to get a sorted
copy instead.

```dart
final words = ['fig', 'pear'];
words.sortByDescending((e) => e.length); // words is now [pear, fig]
```

[`sortByDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxListSort/sortByDescending.html)

### sortDescending

Sorts this list in place in descending natural order.

The sort is stable.

```dart
final numbers = [1, 3, 2];
numbers.sortDescending(); // numbers is now [3, 2, 1]
```

[`sortDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableList/sortDescending.html)

### isSorted

Whether the elements are in ascending natural order.

Each element must be not greater than the next one. An empty collection
is sorted. When `comparator` is given it is used instead of the natural
order, which is the same as `isSortedWith`. Added to Kotlin in 2.4.

```dart
[1, 2, 2, 5].isSorted(); // true
```

[`isSorted` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/isSorted.html)

### isSortedDescending

Whether the elements are in descending natural order.

Each element must be not less than the next one. An empty collection is
sorted. Added to Kotlin in 2.4.

```dart
[5, 2, 2, 1].isSortedDescending(); // true
```

[`isSortedDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/isSortedDescending.html)

### isSortedBy

Whether the values produced by `selector` are in ascending order.

Each value must be not greater than the next one; a `null` value is less
than any other. An empty collection is sorted. Added to Kotlin in 2.4.

```dart
['fig', 'pear', 'apple'].isSortedBy((e) => e.length); // true
```

[`isSortedBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/isSortedBy.html)

### isSortedByDescending

Whether the values produced by `selector` are in descending order.

Each value must be not less than the next one; a `null` value is less
than any other. An empty collection is sorted. Added to Kotlin in 2.4.

```dart
['apple', 'pear', 'fig'].isSortedByDescending((e) => e.length); // true
```

[`isSortedByDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/isSortedByDescending.html)

### isSortedWith

Whether the elements are in the order imposed by `comparator`.

Each element must be not greater than the next one. An empty collection
is sorted. Added to Kotlin in 2.4.

```dart
['fig', 'apple'].isSortedWith(compareBy((e) => e.length)); // true
```

[`isSortedWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/isSortedWith.html)

## Comparators

### compareBy

Creates a comparator that orders values by the result of `selector` and,
while the results are equal, by `second`, `third`, `fourth` and `fifth`.

A `null` result sorts before any other value. Use `compareByWith` and
`nullsLast` to sort it after them.

```dart
final byLength = compareBy<String>((word) => word.length);
['pear', 'fig'].sortedWith(byLength); // [fig, pear]

final byLengthThenName = compareBy<String>((w) => w.length, (w) => w);
['pear', 'kiwi', 'fig'].sortedWith(byLengthThenName); // [fig, kiwi, pear]
```

[`compareBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/compareBy.html)

### compareByDescending

Creates a comparator that orders values by the result of `selector`,
largest first.

```dart
final longestFirst = compareByDescending<String>((word) => word.length);
['fig', 'pear'].sortedWith(longestFirst); // [pear, fig]
```

[`compareByDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/compareByDescending.html)

### compareByWith

Creates a comparator that orders values by the result of `selector`, and
compares the results with `comparator`.

This is Kotlin's `compareBy(comparator, selector)`. It helps when the
natural order of the results is not the one you need, or when they have
none.

```dart
final menu = [('tea', 3), ('soup', null), ('cake', 2)];
menu.sortedWith(compareByWith(nullsLast(), (item) => item.$2));
// [(cake, 2), (tea, 3), (soup, null)]
```

[`compareByWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/compareByWith.html)

### thenBy

Returns a comparator that uses this comparator first and, when it reports
two values as equal, orders them by the result of `selector`.

```dart
final order = compareBy<String>((w) => w.length).thenBy((w) => w);
['pear', 'kiwi', 'fig'].sortedWith(order); // [fig, kiwi, pear]
```

[`thenBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparator/thenBy.html)

### thenByDescending

Returns a comparator that uses this comparator first and, when it reports
two values as equal, orders them by the result of `selector`, largest
first.

```dart
final order = compareBy<String>((w) => w.length)
    .thenByDescending((w) => w);
['kiwi', 'pear', 'fig'].sortedWith(order); // [fig, pear, kiwi]
```

[`thenByDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparator/thenByDescending.html)

### thenComparator

Returns a comparator that uses this comparator first and, when it reports
two values as equal, `comparator`.

This is also Kotlin's `then`, which `package:collection` has for the same
purpose.

```dart
final order = compareBy<String>((w) => w.length)
    .thenComparator((a, b) => a.compareTo(b));
['pear', 'kiwi', 'fig'].sortedWith(order); // [fig, kiwi, pear]
```

[`thenComparator` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparator/thenComparator.html)

### thenDescending

Returns a comparator that uses this comparator first and, when it reports
two values as equal, the reverse order of `comparator`.

```dart
final order = compareBy<String>((w) => w.length)
    .thenDescending(naturalOrder());
['kiwi', 'pear', 'fig'].sortedWith(order); // [fig, pear, kiwi]
```

[`thenDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparator/thenDescending.html)

### reversed

Returns a comparator that imposes the reverse order of this comparator.

```dart
final longestFirst = compareBy<String>((w) => w.length).reversed();
['fig', 'pear'].sortedWith(longestFirst); // [pear, fig]
```

[`reversed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparator/reversed.html)

### naturalOrder

Returns a comparator that uses the natural order of `T`.

```dart
[3, 1, 2].sortedWith(naturalOrder()); // [1, 2, 3]
```

[`naturalOrder` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/naturalOrder.html)

### reverseOrder

Returns a comparator that uses the reverse of the natural order of `T`.

```dart
[3, 1, 2].sortedWith(reverseOrder()); // [3, 2, 1]
```

[`reverseOrder` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/reverseOrder.html)

### nullsFirst

Extends `comparator` to nullable values, ordering `null` before any other
value.

Without a `comparator` the other values keep their natural order, so they
must be `Comparable`.

```dart
<int?>[3, null, 1].sortedWith(nullsFirst()); // [null, 1, 3]
<int?>[3, null, 1].sortedWith(nullsFirst(reverseOrder())); // [null, 3, 1]
```

[`nullsFirst` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/nullsFirst.html)

### nullsLast

Extends `comparator` to nullable values, ordering `null` after any other
value.

Without a `comparator` the other values keep their natural order, so they
must be `Comparable`.

```dart
<int?>[3, null, 1].sortedWith(nullsLast()); // [1, 3, null]
<int?>[3, null, 1].sortedWith(nullsLast(reverseOrder())); // [3, 1, null]
```

[`nullsLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/nullsLast.html)

### compareValues

Compares two nullable `Comparable` values.

`null` is considered less than any other value, as in Kotlin's
`compareValues`.

```dart
compareValues(1, 2); // -1
compareValues<num>(null, 2); // -1
```

[`compareValues` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/compareValues.html)

### compareValuesBy

Compares two values by the result of `selector` and, while the results are
equal, by `second`, `third`, `fourth` and `fifth`.

This is the short way to write `compareTo` for a class with several fields.
A `null` result is less than any other.

```dart
final a = (major: 1, minor: 4), b = (major: 1, minor: 2);
compareValuesBy(a, b, (v) => v.major, (v) => v.minor); // 1
```

[`compareValuesBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/compareValuesBy.html)

## Group and build maps

### associate

Returns a map with the key-value pairs produced by `transform` for each
element.

When several elements produce the same key, the last one wins.

```dart
['fig', 'pear'].associate((e) => (e[0], e.length)); // {f: 3, p: 4}
```

[`associate` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associate.html)

### associateBy

Returns a map with the elements indexed by the key that `keySelector`
returns for each of them.

When several elements have the same key, the last one wins.

```dart
['fig', 'pear'].associateBy((e) => e.length); // {3: fig, 4: pear}
```

![Animated example of associateBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/associateBy.svg)

[`associateBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associateBy.html)

### associateByTo

Adds the elements to `destination`, indexed by the key that `keySelector`
returns for each of them, and returns it.

When several elements have the same key, the last one wins.

```dart
['fig'].associateByTo({4: 'pear'}, (e) => e.length); // {4: pear, 3: fig}
```

[`associateByTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associateByTo.html)

### associateWith

Returns a map with the elements as keys and the results of
`valueSelector` as their values.

When several elements are equal, the last one wins.

```dart
['fig', 'pear'].associateWith((e) => e.length); // {fig: 3, pear: 4}
```

[`associateWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associateWith.html)

### toMap

Returns a map with the first value of every pair as a key and the second
as its value.

When several pairs share a key, the last one wins.

```dart
[('a', 1), ('b', 2)].toMap(); // {a: 1, b: 2}
```

[`toMap` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableOfPairs/toMap.html)

### groupBy

Groups the elements by the key that `keySelector` returns for each of
them.

```dart
['fig', 'pear', 'kiwi'].groupBy((e) => e.length);
// {3: [fig], 4: [pear, kiwi]}
```

![Animated example of groupBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/groupBy.svg)

[`groupBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/groupBy.html)

### groupByTo

Groups the elements by the key that `keySelector` returns for each of
them, adds the groups to `destination` and returns it.

```dart
final byLength = {3: ['fig']};
['pear', 'nut'].groupByTo(byLength, (e) => e.length);
// {3: [fig, nut], 4: [pear]}
```

[`groupByTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/groupByTo.html)

### groupingBy

Creates a `Grouping` of the elements by the key that `keySelector`
returns for each of them, to be folded later without building the groups.

```dart
['apple', 'avocado', 'banana'].groupingBy((e) => e[0]).eachCount();
// {a: 2, b: 1}
```

[`groupingBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/groupingBy.html)

### eachCount (Grouping)

Groups the elements by key and counts the elements of each group.

```dart
['apple', 'avocado', 'banana'].groupingBy((e) => e[0]).eachCount();
// {a: 2, b: 1}
```

![Animated example of eachCount](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/eachCount.svg)

[`eachCount` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/eachCount.html)

### fold (Grouping)

Groups the elements by key and folds each group, starting with
`initialValue`.

```dart
['fig', 'apple', 'avocado']
    .groupingBy((e) => e[0])
    .fold(0, (total, e) => total + e.length); // {f: 3, a: 12}
```

[`fold` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/fold.html)

### reduce (Grouping)

Groups the elements by key and reduces each group, starting with its
first element.

```dart
['fig', 'apple', 'avocado']
    .groupingBy((e) => e[0])
    .reduce((_, longest, e) => e.length > longest.length ? e : longest);
// {f: fig, a: avocado}
```

[`reduce` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/reduce.html)

### aggregate (Grouping)

Groups the elements by key and applies `operation` to the elements of
each group in turn, passing the current accumulator of the group.

For the first element of a group, `accumulator` is `null` and `first` is
`true`.

```dart
[1, 2, 3, 4].groupingBy((e) => e.isEven).aggregate<String>(
  (key, text, e, first) => first ? '$e' : '$text+$e',
); // {false: 1+3, true: 2+4}
```

[`aggregate` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/aggregate.html)

## Maps

### mapKeys

Returns a map with the same values and the keys produced by `transform`.

When several entries produce the same key, the last one wins.

```dart
{'a': 1}.mapKeys((key, _) => key.toUpperCase()); // {A: 1}
```

[`mapKeys` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapKeys.html)

### mapValues

Returns a map with the same keys and the values produced by `transform`.

```dart
{'a': 1}.mapValues((_, value) => value * 10); // {a: 10}
```

[`mapValues` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapValues.html)

### mapToList

Returns a list with the results of applying `transform` to each entry.

This is Kotlin's `Map.map`; the name differs because Dart's own
`Map.map` returns a map.

```dart
{'a': 1, 'b': 2}.mapToList((key, value) => '$key$value'); // [a1, b2]
```

[`mapToList` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapToList.html)

### mapToListTo

Applies `transform` to each entry and appends the results to
`destination`, which is returned.

```dart
{'a': 1}.mapToListTo(['x'], (key, value) => '$key$value'); // [x, a1]
```

[`mapToListTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapToListTo.html)

### mapNotNull (Map)

Returns a list with only the non-null results of applying `transform` to
each entry.

```dart
{'a': 1, 'b': 2}.mapNotNull((key, value) => value.isEven ? key : null);
// [b]
```

[`mapNotNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapNotNull.html)

### flatMap (Map)

Returns a single list with all elements produced by applying `transform`
to each entry.

```dart
{'a': 2, 'b': 1}.flatMap((key, value) => List.filled(value, key));
// [a, a, b]
```

[`flatMap` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/flatMap.html)

### filter (Map)

Returns a map with the entries that satisfy `predicate`.

```dart
{'a': 1, 'b': 2}.filter((_, value) => value > 1); // {b: 2}
```

[`filter` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/filter.html)

### filterNot (Map)

Returns a map with the entries that do not satisfy `predicate`.

```dart
{'a': 1, 'b': 2}.filterNot((_, value) => value > 1); // {a: 1}
```

[`filterNot` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/filterNot.html)

### filterKeys

Returns a map with the entries whose key satisfies `predicate`.

```dart
{'a': 1, 'b': 2}.filterKeys((key) => key != 'a'); // {b: 2}
```

[`filterKeys` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/filterKeys.html)

### filterValues

Returns a map with the entries whose value satisfies `predicate`.

```dart
{'a': 1, 'b': 2}.filterValues((value) => value.isOdd); // {a: 1}
```

[`filterValues` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/filterValues.html)

### getValue

Returns the value for `key`.

Throws a `StateError` when the key is missing. A key that is present
with a `null` value returns `null`.

```dart
{'a': 1}.getValue('a'); // 1
```

[`getValue` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/getValue.html)

### getOrElseIfMissing

Returns the value for `key`, or the result of `defaultValue` when the key
is missing.

Unlike `map[key] ?? defaultValue()`, a key that is present with a `null`
value returns `null`. Experimental in Kotlin 2.5, so it may still change
upstream.

```dart
{'a': 1}.getOrElseIfMissing('b', () => 0); // 0
```

[`getOrElseIfMissing` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/getOrElseIfMissing.html)

### toList (Map)

Returns a list with one key-value pair for each entry.

```dart
{'a': 1, 'b': 2}.toList(); // [(a, 1), (b, 2)]
```

[`toList` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/toList.html)

## Lists

### lastIndex

The index of the last element, or `-1` when this list is empty.

```dart
['a', 'b', 'c'].lastIndex; // 2
```

[`lastIndex` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/lastIndex.html)

### takeLast

Returns a list with the last `n` elements.

Throws an `ArgumentError` when `n` is negative.

```dart
[1, 2, 3, 4].takeLast(2); // [3, 4]
```

![Animated example of takeLast](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/takeLast.svg)

[`takeLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/takeLast.html)

### dropLast

Returns a list with all elements except the last `n`.

Throws an `ArgumentError` when `n` is negative.

```dart
[1, 2, 3, 4].dropLast(1); // [1, 2, 3]
```

![Animated example of dropLast](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/dropLast.svg)

[`dropLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/dropLast.html)

### takeLastWhile

Returns a list with the trailing elements that satisfy `predicate`.

```dart
[1, 2, 3, 4].takeLastWhile((e) => e > 2); // [3, 4]
```

[`takeLastWhile` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/takeLastWhile.html)

### dropLastWhile

Returns a list with all elements except the trailing ones that satisfy
`predicate`.

```dart
[1, 2, 3, 4].dropLastWhile((e) => e > 2); // [1, 2]
```

[`dropLastWhile` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/dropLastWhile.html)

### slice

Returns a list with the elements at the given `indices`, in that order.

Throws a `RangeError` when an index is out of bounds.

```dart
['a', 'b', 'c', 'd'].slice([3, 0]); // [d, a]
```

![Animated example of slice](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/slice.svg)

[`slice` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxListSlice/slice.html)

### removeAll

Removes every element that is also in `elements`, and returns whether
this list changed.

```dart
final numbers = [1, 2, 3, 2];
numbers.removeAll([2, 5]); // true
numbers; // [1, 3]
```

[`removeAll` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/removeAll.html)

### retainAll

Keeps only the elements that are also in `elements`, and returns whether
this list changed.

```dart
final numbers = [1, 2, 3, 2];
numbers.retainAll([2, 5]); // true
numbers; // [2, 2]
```

[`retainAll` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/retainAll.html)

### removeFirstOrNull

Removes the first element and returns it, or returns `null` when this
list is empty.

```dart
final queue = ['a', 'b'];
queue.removeFirstOrNull(); // a
queue; // [b]
```

[`removeFirstOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/removeFirstOrNull.html)

### removeLastOrNull

Removes the last element and returns it, or returns `null` when this list
is empty.

```dart
final stack = ['a', 'b'];
stack.removeLastOrNull(); // b
stack; // [a]
```

[`removeLastOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/removeLastOrNull.html)

## Random elements

### shuffled

Returns a new list with the elements of this collection in random order.

```dart
[1, 2, 3].shuffled(Random(42));
```

[`shuffled` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableRandom/shuffled.html)

### random

Returns a random element.

Throws a `StateError` when this collection is empty.

```dart
['heads', 'tails'].random();
```

[`random` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableRandom/random.html)

### randomOrNull

Returns a random element, or `null` when this collection is empty.

```dart
<String>[].randomOrNull(); // null
```

[`randomOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableRandom/randomOrNull.html)

## Empty and null

### ifEmpty

Returns this collection, or the result of `defaultValue` when it is
empty.

A list or a set takes and returns its own type.

```dart
<String>[].ifEmpty(() => ['none']); // [none]
```

[`ifEmpty` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/ifEmpty.html)

### orEmpty

Returns this collection, or an empty one when it is `null`.

```dart
Iterable<int>? ids;
ids.orEmpty().length; // 0
```

[`orEmpty` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNullableIterable/orEmpty.html)

### isNullOrEmpty

Whether this collection is `null` or has no elements.

```dart
List<int>? ids;
ids.isNullOrEmpty(); // true
```

[`isNullOrEmpty` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNullableIterable/isNullOrEmpty.html)

## Builders

### buildList

Builds an unmodifiable list by filling a mutable one inside
`builderAction`.

For simple cases a collection literal with `if` and `for` elements is
enough; `buildList` helps when the logic needs statements.

```dart
final List<int> fibonacci = buildList((list) {
  list.addAll([1, 1]);
  while (list.length < 6) {
    list.add(list[list.length - 1] + list[list.length - 2]);
  }
}); // [1, 1, 2, 3, 5, 8]
```

[`buildList` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/buildList.html)

### buildSet

Builds an unmodifiable set by filling a mutable one inside
`builderAction`.

The set keeps the order in which elements were added.

```dart
final Set<String> tags = buildSet((set) {
  set.add('dart');
  set.addAll(['kotlin', 'dart']);
}); // {dart, kotlin}
```

[`buildSet` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/buildSet.html)

### buildMap

Builds an unmodifiable map by filling a mutable one inside
`builderAction`.

The map keeps the order in which keys were added.

```dart
final Map<String, int> lengths = buildMap((map) {
  for (final word in ['fig', 'pear']) {
    map[word] = word.length;
  }
}); // {fig: 3, pear: 4}
```

[`buildMap` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/buildMap.html)

## Scope functions

### let

Calls `block` with this value as its argument and returns its result.

```dart
int.tryParse('42')?.let((it) => 'The answer is $it'); // The answer is 42
int.tryParse('?')?.let((it) => 'The answer is $it'); // null
```

[`let` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxScope/let.html)

### also

Calls `block` with this value as its argument and returns this value.

```dart
final total = [1, 2, 3].sum.also((it) => print('total: $it')); // 6
```

[`also` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxScope/also.html)

### takeIf

Returns this value if it satisfies `predicate`, or `null` otherwise.

```dart
final even = 4.takeIf((it) => it.isEven); // 4
```

[`takeIf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxScope/takeIf.html)

### takeUnless

Returns this value if it does not satisfy `predicate`, or `null`
otherwise.

```dart
final odd = 4.takeUnless((it) => it.isEven); // null
```

[`takeUnless` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxScope/takeUnless.html)

### repeat

Runs `action` the given number of `times`, passing the zero-based index of
the current iteration.

Does nothing when `times` is zero or negative.

```dart
repeat(3, (index) => print('attempt $index'));
// attempt 0, attempt 1, attempt 2
```

[`repeat` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/repeat.html)

## Pairs and triples

### Pair

A pair of two values, as in Kotlin's `Pair`.

In Dart this is the record type `(A, B)`, so a pair has value equality,
prints as `(a, b)` and can be destructured:

```dart
final Pair<String, int> age = ('age', 42);
final (name, value) = age;
age.first; // age
```

[`Pair` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Pair.html)

### Triple

A triple of three values, as in Kotlin's `Triple`.

In Dart this is the record type `(A, B, C)`.

```dart
final Triple<String, int, bool> row = ('age', 42, true);
row.third; // true
```

[`Triple` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Triple.html)

### first

The first value, the same as `$1`.

```dart
('age', 42).first; // age
```

[`first` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxPair/first.html)

### second

The second value, the same as `$2`.

```dart
('age', 42).second; // 42
```

[`second` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxPair/second.html)

### third

The third value, the same as `$3`.

```dart
('age', 42, true).third; // true
```

[`third` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxTriple/third.html)

### to

Creates a pair from this value and `that`.

The record literal `(a, b)` does the same; `to` reads well in chains.

```dart
'age'.to(42); // (age, 42)
```

[`to` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxTo/to.html)

### toList (Pair)

Returns a list with both values of this pair.

```dart
(1, 2).toList(); // [1, 2]
```

[`toList` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxPairToList/toList.html)
