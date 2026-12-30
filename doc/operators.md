<!-- Written by tool/generate.dart from the doc comments. Do not edit. -->

# Operators

Everything in KTX on one page: 224 functions, each with an example that a test
runs. A comment in an example is what `print` shows. The link below an example
leads to the signature.

- **[Transform](#transform):** [mapNotNull](#mapnotnull), [mapNotNullTo](#mapnotnullto), [mapIndexed](#mapindexed), [mapIndexedTo](#mapindexedto), [mapIndexedNotNull](#mapindexednotnull), [flatMapIndexed](#flatmapindexed), [flatten](#flatten), [onEach](#oneach), [onEachIndexed](#oneachindexed), [forEachIndexed](#foreachindexed)
- **[Filter](#filter):** [filterNot](#filternot), [filterIndexed](#filterindexed), [distinctBy](#distinctby), [partition](#partition)
- **[Split and pair](#split-and-pair):** [chunked](#chunked), [chunkedTransform](#chunkedtransform), [windowed](#windowed), [windowedTransform](#windowedtransform), [zip](#zip), [zipWith](#zipwith), [zipWithNext](#zipwithnext), [zipWithNextTransform](#zipwithnexttransform), [unzip](#unzip)
- **[Accumulate](#accumulate):** [reduceOrNull](#reduceornull), [reduceIndexed](#reduceindexed), [reduceIndexedOrNull](#reduceindexedornull), [foldIndexed](#foldindexed), [runningFold](#runningfold), [runningFoldIndexed](#runningfoldindexed), [runningReduce](#runningreduce), [runningReduceIndexed](#runningreduceindexed), [scan](#scan), [scanIndexed](#scanindexed)
- **[Count, sum and check](#count-sum-and-check):** [count](#count), [none](#none), [sumOf](#sumof), [sum](#sum), [average](#average), [containsAll](#containsall), [allDistinct](#alldistinct), [allDistinctBy](#alldistinctby), [allEqual](#allequal), [allEqualBy](#allequalby)
- **[Largest and smallest](#largest-and-smallest):** [max](#max), [maxOrNull](#maxornull), [maxBy](#maxby), [maxByOrNull](#maxbyornull), [maxOf](#maxof), [maxOfOrNull](#maxofornull), [maxWith](#maxwith), [maxWithOrNull](#maxwithornull), [maxOfWith](#maxofwith), [maxOfWithOrNull](#maxofwithornull), [min](#min), [minOrNull](#minornull), [minBy](#minby), [minByOrNull](#minbyornull), [minOf](#minof), [minOfOrNull](#minofornull), [minWith](#minwith), [minWithOrNull](#minwithornull), [minOfWith](#minofwith), [minOfWithOrNull](#minofwithornull)
- **[Search](#search):** [find](#find), [findLast](#findlast), [firstNotNullOf](#firstnotnullof), [firstNotNullOfOrNull](#firstnotnullofornull), [indexOfFirst](#indexoffirst), [indexOfLast](#indexoflast), [binarySearch](#binarysearch), [binarySearchBy](#binarysearchby)
- **[Sort](#sort):** [sorted](#sorted), [sortedDescending](#sorteddescending), [sortedBy](#sortedby), [sortedByDescending](#sortedbydescending), [sortedWith](#sortedwith), [sortBy](#sortby), [sortByDescending](#sortbydescending), [sortWith](#sortwith), [sortDescending](#sortdescending), [isSorted](#issorted), [isSortedDescending](#issorteddescending), [isSortedBy](#issortedby), [isSortedByDescending](#issortedbydescending), [isSortedWith](#issortedwith)
- **[Comparators](#comparators):** [compareBy](#compareby), [compareByDescending](#comparebydescending), [compareByWith](#comparebywith), [thenBy](#thenby), [thenByDescending](#thenbydescending), [thenComparator](#thencomparator), [thenDescending](#thendescending), [reversed](#reversed), [naturalOrder](#naturalorder), [reverseOrder](#reverseorder), [nullsFirst](#nullsfirst), [nullsLast](#nullslast), [compareValues](#comparevalues), [compareValuesBy](#comparevaluesby)
- **[Group and build maps](#group-and-build-maps):** [associate](#associate), [associateBy](#associateby), [associateByTo](#associatebyto), [associateByTransform](#associatebytransform), [associateByTransformTo](#associatebytransformto), [associateWith](#associatewith), [toMap](#tomap), [groupBy](#groupby), [groupByTo](#groupbyto), [groupByTransform](#groupbytransform), [groupByTransformTo](#groupbytransformto), [groupingBy](#groupingby), [eachCount](#eachcount-grouping), [eachCountTo](#eachcountto-grouping), [fold](#fold-grouping), [foldTo](#foldto-grouping), [foldWithKey](#foldwithkey-grouping), [foldWithKeyTo](#foldwithkeyto-grouping), [reduce](#reduce-grouping), [reduceTo](#reduceto-grouping), [aggregate](#aggregate-grouping), [aggregateTo](#aggregateto-grouping)
- **[Maps](#maps):** [mapKeys](#mapkeys), [mapValues](#mapvalues), [mapToList](#maptolist), [mapToListTo](#maptolistto), [mapNotNull](#mapnotnull-map), [flatMap](#flatmap-map), [filter](#filter-map), [filterNot](#filternot-map), [filterKeys](#filterkeys), [filterValues](#filtervalues), [getValue](#getvalue), [getOrElseIfMissing](#getorelseifmissing), [onEach](#oneach-map), [onEachIndexed](#oneachindexed-map), [toList](#tolist-map)
- **[Search and check maps](#search-and-check-maps):** [any](#any-map), [all](#all-map), [none](#none-map), [count](#count-map), [firstNotNullOf](#firstnotnullof-map), [firstNotNullOfOrNull](#firstnotnullofornull-map), [maxBy](#maxby-map), [maxByOrNull](#maxbyornull-map), [maxOf](#maxof-map), [maxOfOrNull](#maxofornull-map), [maxWith](#maxwith-map), [maxWithOrNull](#maxwithornull-map), [maxOfWith](#maxofwith-map), [maxOfWithOrNull](#maxofwithornull-map), [minBy](#minby-map), [minByOrNull](#minbyornull-map), [minOf](#minof-map), [minOfOrNull](#minofornull-map), [minWith](#minwith-map), [minWithOrNull](#minwithornull-map), [minOfWith](#minofwith-map), [minOfWithOrNull](#minofwithornull-map)
- **[Lists](#lists):** [lastIndex](#lastindex), [takeLast](#takelast), [dropLast](#droplast), [takeLastWhile](#takelastwhile), [dropLastWhile](#droplastwhile), [slice](#slice), [removeAll](#removeall), [retainAll](#retainall), [removeFirstOrNull](#removefirstornull), [removeLastOrNull](#removelastornull)
- **[Random elements](#random-elements):** [shuffled](#shuffled), [random](#random), [randomOrNull](#randomornull)
- **[Empty and null](#empty-and-null):** [ifEmpty](#ifempty), [orEmpty](#orempty), [isNullOrEmpty](#isnullorempty)
- **[Cut strings](#cut-strings):** [substringBefore](#substringbefore), [substringAfter](#substringafter), [substringBeforeLast](#substringbeforelast), [substringAfterLast](#substringafterlast), [removePrefix](#removeprefix), [removeSuffix](#removesuffix), [removeSurrounding](#removesurrounding), [take](#take-string), [drop](#drop-string), [takeLast](#takelast-string), [dropLast](#droplast-string)
- **[Split and compare strings](#split-and-compare-strings):** [chunked](#chunked-string), [chunkedTransform](#chunkedtransform-string), [windowed](#windowed-string), [windowedTransform](#windowedtransform-string), [lines](#lines), [commonPrefixWith](#commonprefixwith), [commonSuffixWith](#commonsuffixwith)
- **[Change strings](#change-strings):** [replaceBefore](#replacebefore), [replaceAfter](#replaceafter), [replaceBeforeLast](#replacebeforelast), [replaceAfterLast](#replaceafterlast), [replaceFirstChar](#replacefirstchar), [reversed](#reversed-string), [trimIndent](#trimindent), [trimMargin](#trimmargin), [prependIndent](#prependindent)
- **[Blank and empty strings](#blank-and-empty-strings):** [isBlank](#isblank), [isNotBlank](#isnotblank), [ifBlank](#ifblank), [isNullOrBlank](#isnullorblank), [ifEmpty](#ifempty-string), [isNullOrEmpty](#isnullorempty-string), [orEmpty](#orempty-string)
- **[Builders](#builders):** [buildList](#buildlist), [buildSet](#buildset), [buildMap](#buildmap), [buildString](#buildstring)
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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == [for (final x in this) ?transform(x)]`

[`mapNotNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/mapNotNull.html)

### mapNotNullTo

Applies `transform` to each element and appends only the non-null results
to `destination`, which is returned.

```dart
['2', 'x'].mapNotNullTo([1], int.tryParse); // [1, 2]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == appendTo(destination, nonNull(map(transform)))`

[`mapNotNullTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/mapNotNullTo.html)

### mapIndexed

Returns a list with the results of applying `transform` to each element
and its index.

```dart
['a', 'b'].mapIndexed((index, e) => '$index$e'); // [0a, 1b]
```

![Animated example of mapIndexed](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/mapIndexed.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == transformIndexed(this, transform)`

[`mapIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/mapIndexed.html)

### mapIndexedTo

Applies `transform` to each element and its index and appends the results
to `destination`, which is returned.

```dart
['b', 'c'].mapIndexedTo(['a'], (index, e) => '$index$e'); // [a, 0b, 1c]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == appendTo(destination, transformIndexed(this, transform))`

[`mapIndexedTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/mapIndexedTo.html)

### mapIndexedNotNull

Returns a list with only the non-null results of applying `transform` to
each element and its index.

```dart
['a', 'b', 'c'].mapIndexedNotNull((i, e) => i.isEven ? e : null); // [a, c]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == transformIndexed(this, transform, skipNull: true)`

[`mapIndexedNotNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/mapIndexedNotNull.html)

### flatMapIndexed

Returns a single list with all elements produced by applying `transform`
to each element and its index.

```dart
['a', 'b'].flatMapIndexed((i, e) => List.filled(i + 1, e)); // [a, b, b]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == transformIndexed(this, transform, flatten: true)`

[`flatMapIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/flatMapIndexed.html)

### flatten

Returns a single list with all elements of all nested collections.

```dart
[[1, 2], [3]].flatten(); // [1, 2, 3]
```

![Animated example of flatten](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/flatten.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == [for (final row in this) ...row]`

[`flatten` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableOfIterables/flatten.html)

### onEach

Calls `action` on each element and returns this collection.

A list or a set returns itself with its own type. A lazy iterable, such as
the result of `Iterable.map`, is computed once and returned as a list.

```dart
[1, 2].map((e) => e * 2).onEach(print).toList(); // 2, 4
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law trace(action) == items(this) && result == holdOrCopy(this)`

[`onEach` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/onEach.html)

### onEachIndexed

Calls `action` on each element together with its index and returns this
collection.

A list or a set returns itself with its own type. A lazy iterable, such as
the result of `Iterable.map`, is computed once and returned as a list.

```dart
['a', 'b'].onEachIndexed((index, e) => print('$index: $e')); // 0: a, 1: b
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law trace(action) == indexed(this) && result == holdOrCopy(this)`

[`onEachIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/onEachIndexed.html)

### forEachIndexed

Calls `action` on each element together with its index.

```dart
['a', 'b'].forEachIndexed((index, e) => print('$index: $e')); // 0: a, 1: b
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@ensures calls(action) == length`

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law trace(action) == indexed(this)`

[`forEachIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/forEachIndexed.html)

## Filter

### filterNot

Returns a list with the elements that do not satisfy `predicate`.

```dart
[1, 2, 3, 4].filterNot((e) => e.isEven); // [1, 3]
```

![Animated example of filterNot](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/filterNot.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == [for (final x in this) if (!predicate(x)) x]`

[`filterNot` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/filterNot.html)

### filterIndexed

Returns a list with the elements that satisfy `predicate`, which also
receives the index of each element.

```dart
['a', 'b', 'c'].filterIndexed((index, _) => index != 1); // [a, c]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == selectIndexed(this, predicate)`

[`filterIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/filterIndexed.html)

### distinctBy

Returns a list with only the first element for each distinct key returned
by `selector`.

```dart
['apple', 'avocado', 'banana'].distinctBy((e) => e[0]); // [apple, banana]
```

![Animated example of distinctBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/distinctBy.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstByKey(this, selector)`

[`distinctBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/distinctBy.html)

### partition

Splits this collection into a pair of lists: the elements that satisfy
`predicate` and the elements that do not.

```dart
final (even, odd) = [1, 2, 3, 4].partition((e) => e.isEven);
// ([2, 4], [1, 3])
```

![Animated example of partition](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/partition.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (matching(this, predicate), rejected(this, predicate))`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == windows(this, width: size, stride: size, partial: true)`

[`chunked` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/chunked.html)

### chunkedTransform

Applies `transform` to each successive group of `size` elements,
including the last group if it is shorter.

The group is a read-only view valid only during the call. Use
`group.toList()` to keep it. Throws an `ArgumentError` for a
non-positive `size`.

```dart
[1, 2, 3, 4, 5].chunkedTransform(2, (group) => group.sum); // [3, 7, 5]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == windows(this, width: size, stride: size, partial: true).map(transform)`

[`chunkedTransform` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/chunkedTransform.html)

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == windows(this, width: size, stride: step, partial: partialWindows)`

[`windowed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/windowed.html)

### windowedTransform

Applies `transform` once to each sliding window, in order.

The first window starts at zero and each subsequent window starts
`step` elements later. Set `partialWindows` to include shorter windows
at the end.
Throws an `ArgumentError` if `size` or `step` is not positive.

The window is a read-only view valid only during the call. Copy it
with `window.toList()` to keep it. Lists are read directly. For other
iterables, at most `size` elements are buffered in a single pass.

```dart
[1, 2, 6, 4].windowedTransform(2, (w) => w.average); // [1.5, 4.0, 5.0]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == windows(this, width: size, stride: step, partial: partialWindows).map(transform)`

[`windowedTransform` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/windowedTransform.html)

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == pairwise(this, other, pair, length: shorter)`

[`zip` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/zip.html)

### zipWith

Returns a list of values built by applying `transform` to the elements of
this collection and `other` with the same index.

The result has the length of the shorter collection.

```dart
[1, 2, 3].zipWith([10, 20], (a, b) => a + b); // [11, 22]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == pairwise(this, other, transform, length: shorter)`

[`zipWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/zipWith.html)

### zipWithNext

Returns a list of pairs of each two adjacent elements.

The result is empty when this collection has fewer than two elements.

```dart
[1, 2, 3].zipWithNext(); // [(1, 2), (2, 3)]
```

![Animated example of zipWithNext](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/zipWithNext.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == adjacentPairs(this)`

[`zipWithNext` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/zipWithNext.html)

### zipWithNextTransform

Calls `transform` on each element and its successor, in order.

Reads the input once without building a list of pairs. For fewer than
two elements, returns an empty list without calling `transform`.

```dart
[18, 21, 20].zipWithNextTransform((a, b) => b - a); // [3, -1]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == adjacentPairs(this).mapPairs(transform)`

[`zipWithNextTransform` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/zipWithNextTransform.html)

### unzip

Returns a pair of lists: the first values of every pair and the second
values of every pair.

```dart
final (names, ages) = [('Ann', 31), ('Bob', 27)].unzip();
// ([Ann, Bob], [31, 27])
```

![Animated example of unzip](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/unzip.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (firsts(this), seconds(this))`

[`unzip` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableOfPairs/unzip.html)

## Accumulate

### reduceOrNull

Like `Iterable.reduce`, but returns `null` instead of throwing when this
collection is empty.

```dart
<int>[].reduceOrNull((a, b) => a + b); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == reduceLeft(this, operation, empty: null)`

[`reduceOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/reduceOrNull.html)

### reduceIndexed

Accumulates a value starting with the first element and applying
`operation` from left to right to the current accumulator, each following
element and its index.

Throws a `StateError` when this collection is empty.

```dart
[1, 2, 3].reduceIndexed((index, sum, e) => sum + index * e); // 9
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == reduceLeftIndexed(this, operation, empty: StateError)`

[`reduceIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/reduceIndexed.html)

### reduceIndexedOrNull

Like `reduceIndexed`, but returns `null` instead of throwing when this
collection is empty.

```dart
<int>[].reduceIndexedOrNull((index, sum, e) => sum + index * e); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == reduceLeftIndexed(this, operation, empty: null)`

[`reduceIndexedOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/reduceIndexedOrNull.html)

### foldIndexed

Accumulates a value starting with `initial` and applying `operation` from
left to right to the current accumulator, each element and its index.

```dart
[10, 20].foldIndexed(0, (index, sum, e) => sum + index * e); // 20
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == foldLeftIndexed(this, initial, operation)`

[`foldIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/foldIndexed.html)

### runningFold

Returns a list with every successive accumulation value, starting with
`initial`.

The result always has one more element than this collection.

```dart
[1, 2, 3].runningFold(0, (sum, e) => sum + e); // [0, 1, 3, 6]
```

![Animated example of runningFold](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/runningFold.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == prefixFolds(this, initial, operation)`

[`runningFold` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/runningFold.html)

### runningFoldIndexed

Returns a list with every successive accumulation value, starting with
`initial`. The `operation` also receives the index of each element.

The result always has one more element than this collection.

```dart
['a', 'b'].runningFoldIndexed('', (index, text, e) => '$text$index$e');
// [, 0a, 0a1b]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == prefixFoldsIndexed(this, initial, operation)`

[`runningFoldIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/runningFoldIndexed.html)

### runningReduce

Returns a list with every successive accumulation value, starting with
the first element.

The result has as many elements as this collection.

```dart
[1, 2, 3].runningReduce((sum, e) => sum + e); // [1, 3, 6]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == prefixReductions(this, operation, empty: [])`

[`runningReduce` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/runningReduce.html)

### runningReduceIndexed

Returns a list with every successive accumulation value, starting with
the first element. The `operation` also receives the index of each
following element.

The result has as many elements as this collection.

```dart
[1, 2, 3].runningReduceIndexed((index, sum, e) => sum + index * e); // [1, 3, 9]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == prefixReductionsIndexed(this, operation, empty: [])`

[`runningReduceIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/runningReduceIndexed.html)

### scan

The same as `runningFold`.

```dart
[1, 2, 3].scan(0, (sum, e) => sum + e); // [0, 1, 3, 6]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == prefixFolds(this, initial, operation)`

[`scan` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/scan.html)

### scanIndexed

The same as `runningFoldIndexed`.

```dart
[5, 5, 5].scanIndexed(0, (index, sum, e) => sum + index * e); // [0, 0, 5, 15]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == prefixFoldsIndexed(this, initial, operation)`

[`scanIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableIndexed/scanIndexed.html)

## Count, sum and check

### count

Returns the number of elements that satisfy `predicate`, or the number of
all elements when no predicate is given.

```dart
[1, 2, 3, 4].count((e) => e.isEven); // 2
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == matches(this, predicate)`

[`count` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableCount/count.html)

### none

Whether no element satisfies `predicate`, or whether this collection is
empty when no predicate is given.

```dart
[1, 3, 5].none((e) => e.isEven); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (matches(this, predicate) == 0)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == sumLeft(map(selector), zero: typedZero)`

[`sumOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/sumOf.html)

### sum

The sum of all elements.

The result has the element type, so a list of ints sums to an `int`. An
empty collection gives zero.

```dart
[1, 2, 3].sum; // 6
[0.5, 1.5].sum; // 2.0
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == sumLeft(this, zero: typedZero)`

[`sum` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNumIterable/sum.html)

### average

The average of all elements, or `NaN` when this collection is empty.

```dart
[1, 2, 4].average; // 2.3333333333333335
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == meanLeft(this, empty: double.nan)`

[`average` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNumIterable/average.html)

### containsAll

Whether this collection contains every one of `elements`.

```dart
[1, 2, 3].containsAll([3, 1]); // true
[1, 2, 3].containsAll([3, 4]); // false
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == elements.every(this.contains)`

[`containsAll` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/containsAll.html)

### allDistinct

Whether no two elements are equal.

Elements are compared with `==`; an empty collection has only distinct
elements. Experimental in Kotlin 2.5, so it may still change upstream.

```dart
[1, 2, 3].allDistinct(); // true
[1, 2, 1].allDistinct(); // false
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == pairwiseDistinct(this)`

[`allDistinct` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/allDistinct.html)

### allDistinctBy

Whether `selector` produces a different value for every element.

Values are compared with `==`. Experimental in Kotlin 2.5, so it may
still change upstream.

```dart
['fig', 'pear', 'kiwi'].allDistinctBy((e) => e.length); // false
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == pairwiseDistinct(map(selector))`

[`allDistinctBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/allDistinctBy.html)

### allEqual

Whether all elements are equal to each other.

The first element is compared with every other one using `==`; an empty
collection has only equal elements. Experimental in Kotlin 2.5, so it may
still change upstream.

```dart
[7, 7, 7].allEqual(); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == equalToFirst(this)`

[`allEqual` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/allEqual.html)

### allEqualBy

Whether `selector` produces the same value for every element.

Values are compared with `==`. Experimental in Kotlin 2.5, so it may
still change upstream.

```dart
['pear', 'kiwi'].allEqualBy((e) => e.length); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == equalToFirst(map(selector))`

[`allEqualBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/allEqualBy.html)

## Largest and smallest

### max

The largest element.

Throws a `StateError` when this collection is empty.

```dart
[3, 9, 2].max; // 9
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, empty: StateError)`

[`max` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/max.html)

### maxOrNull

The largest element, or `null` when this collection is empty.

```dart
<int>[].maxOrNull; // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, empty: null)`

[`maxOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/maxOrNull.html)

### maxBy

Returns the first element with the largest value of `selector`.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple', 'pear'].maxBy((e) => e.length); // apple
```

![Animated example of maxBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/maxBy.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, by: selector, empty: StateError)`

[`maxBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxBy.html)

### maxByOrNull

Returns the first element with the largest value of `selector`, or `null`
when this collection is empty.

```dart
<String>[].maxByOrNull((e) => e.length); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, by: selector, empty: null)`

[`maxByOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxByOrNull.html)

### maxOf

Returns the largest value produced by `selector`.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].maxOf((e) => e.length); // 5
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, project: selector, empty: StateError)`

[`maxOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxOf.html)

### maxOfOrNull

Returns the largest value produced by `selector`, or `null` when this
collection is empty.

```dart
<String>[].maxOfOrNull((e) => e.length); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, project: selector, empty: null)`

[`maxOfOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxOfOrNull.html)

### maxWith

Returns the first element that `comparator` orders last.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].maxWith(compareBy((e) => e.length)); // apple
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, order: comparator, empty: StateError)`

[`maxWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxWith.html)

### maxWithOrNull

Returns the first element that `comparator` orders last, or `null` when
this collection is empty.

```dart
<String>[].maxWithOrNull(compareBy((e) => e.length)); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, order: comparator, empty: null)`

[`maxWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxWithOrNull.html)

### maxOfWith

Returns the value of `selector` that `comparator` orders last.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].maxOfWith(reverseOrder(), (e) => e.length); // 3
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, project: selector, order: comparator, empty: StateError)`

[`maxOfWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxOfWith.html)

### maxOfWithOrNull

Returns the value of `selector` that `comparator` orders last, or `null`
when this collection is empty.

```dart
<String>[].maxOfWithOrNull(reverseOrder(), (e) => e.length); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: true, project: selector, order: comparator, empty: null)`

[`maxOfWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/maxOfWithOrNull.html)

### min

The smallest element.

Throws a `StateError` when this collection is empty.

```dart
[3, 9, 2].min; // 2
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, empty: StateError)`

[`min` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/min.html)

### minOrNull

The smallest element, or `null` when this collection is empty.

```dart
<int>[].minOrNull; // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, empty: null)`

[`minOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/minOrNull.html)

### minBy

Returns the first element with the smallest value of `selector`.

Throws a `StateError` when this collection is empty.

```dart
['apple', 'fig', 'pear'].minBy((e) => e.length); // fig
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, by: selector, empty: StateError)`

[`minBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minBy.html)

### minByOrNull

Returns the first element with the smallest value of `selector`, or
`null` when this collection is empty.

```dart
<String>[].minByOrNull((e) => e.length); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, by: selector, empty: null)`

[`minByOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minByOrNull.html)

### minOf

Returns the smallest value produced by `selector`.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].minOf((e) => e.length); // 3
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, project: selector, empty: StateError)`

[`minOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minOf.html)

### minOfOrNull

Returns the smallest value produced by `selector`, or `null` when this
collection is empty.

```dart
<String>[].minOfOrNull((e) => e.length); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, project: selector, empty: null)`

[`minOfOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minOfOrNull.html)

### minWith

Returns the first element that `comparator` orders first.

Throws a `StateError` when this collection is empty.

```dart
['apple', 'fig'].minWith(compareBy((e) => e.length)); // fig
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, order: comparator, empty: StateError)`

[`minWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minWith.html)

### minWithOrNull

Returns the first element that `comparator` orders first, or `null` when
this collection is empty.

```dart
<String>[].minWithOrNull(compareBy((e) => e.length)); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, order: comparator, empty: null)`

[`minWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minWithOrNull.html)

### minOfWith

Returns the value of `selector` that `comparator` orders first.

Throws a `StateError` when this collection is empty.

```dart
['fig', 'apple'].minOfWith(reverseOrder(), (e) => e.length); // 5
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, project: selector, order: comparator, empty: StateError)`

[`minOfWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minOfWith.html)

### minOfWithOrNull

Returns the value of `selector` that `comparator` orders first, or `null`
when this collection is empty.

```dart
<String>[].minOfWithOrNull(reverseOrder(), (e) => e.length); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(this, largest: false, project: selector, order: comparator, empty: null)`

[`minOfWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/minOfWithOrNull.html)

## Search

### find

Returns the first element that satisfies `predicate`, or `null` when
there is none.

```dart
[1, 2, 3, 4].find((e) => e.isEven); // 2
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstMatch(this, predicate, missing: null)`

[`find` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/find.html)

### findLast

Returns the last element that satisfies `predicate`, or `null` when there
is none.

```dart
[1, 2, 3, 4].findLast((e) => e.isEven); // 4
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == lastMatch(this, predicate, missing: null)`

[`findLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/findLast.html)

### firstNotNullOf

Returns the first non-null value produced by `transform`.

Throws a `StateError` when `transform` returns `null` for every element.

```dart
['x', '7', '9'].firstNotNullOf(int.tryParse); // 7
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstNonNull(this, transform, missing: StateError)`

[`firstNotNullOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/firstNotNullOf.html)

### firstNotNullOfOrNull

Returns the first non-null value produced by `transform`, or `null` when
it returns `null` for every element.

```dart
['x', 'y'].firstNotNullOfOrNull(int.tryParse); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstNonNull(this, transform, missing: null)`

[`firstNotNullOfOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/firstNotNullOfOrNull.html)

### indexOfFirst

Returns the index of the first element that satisfies `predicate`, or
`-1` when there is none.

```dart
[1, 2, 3, 4].indexOfFirst((e) => e.isEven); // 1
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstIndex(this, predicate, missing: -1)`

[`indexOfFirst` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAggregate/indexOfFirst.html)

### indexOfLast

Returns the index of the last element that satisfies `predicate`, or `-1`
when there is none.

```dart
[1, 2, 3, 4].indexOfLast((e) => e.isEven); // 3
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == lastIndex(this, predicate, missing: -1)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law matchOrInsertion(result, this, byValue(comparator, element), fromIndex, toIndex)`

[`binarySearch` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxListSearch/binarySearch.html)

### binarySearchBy

Searches this list, or the range from `fromIndex` to `toIndex`, for an
element whose `selector` value equals `key`, using binary search.

The list must be sorted by the value of `selector`. Returns the index of
the element when it is found; otherwise returns `-(insertion point) - 1`.

```dart
['fig', 'pear', 'apple'].binarySearchBy(4, (e) => e.length); // 1
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law matchOrInsertion(result, this, byKey(selector, key), fromIndex, toIndex)`

[`binarySearchBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxListSearch/binarySearchBy.html)

## Sort

### sorted

Returns a new list with the elements in ascending natural order.

When `comparator` is given it is used instead of the natural order, which
is the same as `sortedWith`.

```dart
[3, 1, 2].sorted(); // [1, 2, 3]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law stableSortOf(result, this, comparator ?? naturalOrder())`

[`sorted` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/sorted.html)

### sortedDescending

Returns a new list with the elements in descending natural order.

```dart
[3, 1, 2].sortedDescending(); // [3, 2, 1]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law stableSortOf(result, this, reverseOrder())`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law stableSortOf(result, this, byKey(selector, descending: false)) && calls(selector) == length`

[`sortedBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/sortedBy.html)

### sortedByDescending

Returns a new list with the elements ordered by the value of `selector`,
largest first.

A `null` value sorts after any other. `selector` is called once for each
element.

```dart
['Xi', 'Alpha', 'Beta'].sortedByDescending((e) => e.length); // [Alpha, Beta, Xi]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law stableSortOf(result, this, byKey(selector, descending: true)) && calls(selector) == length`

[`sortedByDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/sortedByDescending.html)

### sortedWith

Returns a new list with the elements ordered by `comparator`.

```dart
['pear', 'fig'].sortedWith(compareBy((e) => e.length)); // [fig, pear]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law stableSortOf(result, this, comparator) && fresh(result)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law stableSortOf(this, old(this), byKey(selector, descending: false)) && calls(selector) == length`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law stableSortOf(this, old(this), byKey(selector, descending: true)) && calls(selector) == length`

[`sortByDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxListSort/sortByDescending.html)

### sortWith

Sorts this list in place in the order of `comparator`.

The sort is stable: elements that compare as equal keep their order, which
Dart's own `List.sort` does not promise. Use `sortedWith` to get a sorted
copy instead.

```dart
final words = ['pear', 'fig', 'kiwi'];
words.sortWith(compareBy((e) => e.length));
// words is now [fig, pear, kiwi]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law stableSortOf(this, old(this), comparator)`

[`sortWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/sortWith.html)

### sortDescending

Sorts this list in place in descending natural order.

The sort is stable.

```dart
final numbers = [1, 3, 2];
numbers.sortDescending(); // numbers is now [3, 2, 1]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law stableSortOf(this, old(this), reverseOrder())`

[`sortDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableList/sortDescending.html)

### isSorted

Whether the elements are in ascending natural order.

Each element must be not greater than the next one. An empty collection
is sorted. When `comparator` is given it is used instead of the natural
order, which is the same as `isSortedWith`. Added to Kotlin in 2.4.

```dart
[1, 2, 2, 5].isSorted(); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == ordered(this, order: comparator, descending: false)`

[`isSorted` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/isSorted.html)

### isSortedDescending

Whether the elements are in descending natural order.

Each element must be not less than the next one. An empty collection is
sorted. Added to Kotlin in 2.4.

```dart
[5, 2, 2, 1].isSortedDescending(); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == ordered(this, by: natural, descending: true)`

[`isSortedDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparableIterable/isSortedDescending.html)

### isSortedBy

Whether the values produced by `selector` are in ascending order.

Each value must be not greater than the next one; a `null` value is less
than any other. An empty collection is sorted. Added to Kotlin in 2.4.

```dart
['fig', 'pear', 'apple'].isSortedBy((e) => e.length); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == ordered(this, by: selector, descending: false)`

[`isSortedBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/isSortedBy.html)

### isSortedByDescending

Whether the values produced by `selector` are in descending order.

Each value must be not less than the next one; a `null` value is less
than any other. An empty collection is sorted. Added to Kotlin in 2.4.

```dart
['apple', 'pear', 'fig'].isSortedByDescending((e) => e.length); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == ordered(this, by: selector, descending: true)`

[`isSortedByDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableSort/isSortedByDescending.html)

### isSortedWith

Whether the elements are in the order imposed by `comparator`.

Each element must be not greater than the next one. An empty collection
is sorted. Added to Kotlin in 2.4.

```dart
['fig', 'apple'].isSortedWith(compareBy((e) => e.length)); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == ordered(this, order: comparator, descending: false)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == lexicographic(a, b, [selector, second, third, fourth, fifth])`

[`compareBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/compareBy.html)

### compareByDescending

Creates a comparator that orders values by the result of `selector`,
largest first.

```dart
final longestFirst = compareByDescending<String>((word) => word.length);
['fig', 'pear'].sortedWith(longestFirst); // [pear, fig]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == keyOrder(selector, compareValues)(b, a)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == keyOrder(selector, comparator)(a, b)`

[`compareByWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/compareByWith.html)

### thenBy

Returns a comparator that uses this comparator first and, when it reports
two values as equal, orders them by the result of `selector`.

```dart
final order = compareBy<String>((w) => w.length).thenBy((w) => w);
['pear', 'kiwi', 'fig'].sortedWith(order); // [fig, kiwi, pear]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == onTie(this(a, b), keyOrder(selector, compareValues)(a, b))`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == onTie(this(a, b), keyOrder(selector, compareValues)(b, a))`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == onTie(this(a, b), comparator(a, b))`

[`thenComparator` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparator/thenComparator.html)

### thenDescending

Returns a comparator that uses this comparator first and, when it reports
two values as equal, the reverse order of `comparator`.

```dart
final order = compareBy<String>((w) => w.length)
    .thenDescending(naturalOrder());
['kiwi', 'pear', 'fig'].sortedWith(order); // [fig, pear, kiwi]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == onTie(this(a, b), comparator(b, a))`

[`thenDescending` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparator/thenDescending.html)

### reversed

Returns a comparator that imposes the reverse order of this comparator.

```dart
final longestFirst = compareBy<String>((w) => w.length).reversed();
['fig', 'pear'].sortedWith(longestFirst); // [pear, fig]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == this(b, a)`

[`reversed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxComparator/reversed.html)

### naturalOrder

Returns a comparator that uses the natural order of `T`.

```dart
[3, 1, 2].sortedWith(naturalOrder()); // [1, 2, 3]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == a.compareTo(b)`

[`naturalOrder` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/naturalOrder.html)

### reverseOrder

Returns a comparator that uses the reverse of the natural order of `T`.

```dart
[3, 1, 2].sortedWith(reverseOrder()); // [3, 2, 1]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == b.compareTo(a)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == compareNullable(a, b, nullsLast: false, order: comparator)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result(a, b) == compareNullable(a, b, nullsLast: true, order: comparator)`

[`nullsLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/nullsLast.html)

### compareValues

Compares two nullable `Comparable` values.

`null` is considered less than any other value, as in Kotlin's
`compareValues`.

```dart
compareValues(1, 2); // -1
compareValues<num>(null, 2); // -1
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == compareNullable(a, b, nullsLast: false)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == lexicographic(a, b, [selector, second, third, fourth, fifth])`

[`compareValuesBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/compareValuesBy.html)

## Group and build maps

### associate

Returns a map with the key-value pairs produced by `transform` for each
element.

When several elements produce the same key, the last one wins.

```dart
['fig', 'pear'].associate((e) => (e[0], e.length)); // {f: 3, p: 4}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == lastByKey(map(transform))`

[`associate` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associate.html)

### associateBy

Returns a map with the elements indexed by the key that `keySelector`
returns for each of them.

When several elements have the same key, the last one wins.

```dart
['fig', 'pear'].associateBy((e) => e.length); // {3: fig, 4: pear}
```

![Animated example of associateBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/associateBy.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == {for (final x in this) keySelector(x): x}`

[`associateBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associateBy.html)

### associateByTo

Adds the elements to `destination`, indexed by the key that `keySelector`
returns for each of them, and returns it.

When several elements have the same key, the last one wins.

```dart
['fig'].associateByTo({4: 'pear'}, (e) => e.length); // {4: pear, 3: fig}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law writeLastByKey(destination, this, keySelector) && identical(result, destination)`

[`associateByTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associateByTo.html)

### associateByTransform

Indexes the results of `valueTransform` by the keys from `keySelector`.

Calls `keySelector` then `valueTransform` once per element. If a key
repeats, its last value wins and the key keeps its original position.

```dart
['fig', 'pear', 'kiwi'].associateByTransform((e) => e.length, (e) => e[0]);
// {3: f, 4: k}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == {for (final x in this) keySelector(x): valueTransform(x)}`

[`associateByTransform` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associateByTransform.html)

### associateByTransformTo

Writes the keys and values of `associateByTransform` into `destination`
and returns it. New values replace existing values for the same key.

```dart
final lengths = {'a': 5, 'f': 6};
['fig'].associateByTransformTo(lengths, (e) => e[0], (e) => e.length);
// {a: 5, f: 3}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law writeLastByKey(destination, this, keySelector, valueTransform) && identical(result, destination)`

[`associateByTransformTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associateByTransformTo.html)

### associateWith

Returns a map with the elements as keys and the results of
`valueSelector` as their values.

When several elements are equal, the last one wins.

```dart
['fig', 'pear'].associateWith((e) => e.length); // {fig: 3, pear: 4}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == {for (final x in this) x: valueSelector(x)}`

[`associateWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/associateWith.html)

### toMap

Returns a map with the first value of every pair as a key and the second
as its value.

When several pairs share a key, the last one wins.

```dart
[('a', 1), ('b', 2)].toMap(); // {a: 1, b: 2}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == {for (final (k, v) in this) k: v}`

[`toMap` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableOfPairs/toMap.html)

### groupBy

Groups the elements by the key that `keySelector` returns for each of
them.

```dart
['fig', 'pear', 'kiwi'].groupBy((e) => e.length);
// {3: [fig], 4: [pear, kiwi]}
```

![Animated example of groupBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/groupBy.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == orderedGroups(this, keySelector)`

[`groupBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/groupBy.html)

### groupByTo

Groups the elements by the key that `keySelector` returns for each of
them, adds the groups to `destination` and returns it.

```dart
final byLength = {3: ['fig']};
['pear', 'nut'].groupByTo(byLength, (e) => e.length);
// {3: [fig, nut], 4: [pear]}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law appendGroups(destination, this, keySelector) && identical(result, destination)`

[`groupByTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/groupByTo.html)

### groupByTransform

Groups the results of `valueTransform` by the keys from `keySelector`.

Calls `keySelector` then `valueTransform` once per element. Each list
keeps the values in input order, including duplicates and nulls.

```dart
['fig', 'pear', 'kiwi'].groupByTransform((e) => e.length, (e) => e[0]);
// {3: [f], 4: [p, k]}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == orderedGroups(this, keySelector, valueTransform)`

[`groupByTransform` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/groupByTransform.html)

### groupByTransformTo

Appends the values of `groupByTransform` to the lists in `destination`
and returns it. Creates a growable list for each missing key.

The list is created before `valueTransform` runs. If it throws, the
new list stays empty and earlier changes remain in `destination`.

```dart
final initials = {4: ['p']};
['kiwi', 'fig'].groupByTransformTo(initials, (e) => e.length, (e) => e[0]);
// {4: [p, k], 3: [f]}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law appendGroups(destination, this, keySelector, valueTransform) && identical(result, destination)`

[`groupByTransformTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/groupByTransformTo.html)

### groupingBy

Creates a `Grouping` of the elements by the key that `keySelector`
returns for each of them, to be folded later without building the groups.

```dart
['apple', 'avocado', 'banana'].groupingBy((e) => e[0]).eachCount();
// {a: 2, b: 1}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == lazyGroups(this, keySelector)`

[`groupingBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableAssociate/groupingBy.html)

### eachCount (Grouping)

Groups the elements by key and counts the elements of each group.

```dart
['apple', 'avocado', 'banana'].groupingBy((e) => e[0]).eachCount();
// {a: 2, b: 1}
```

![Animated example of eachCount](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/eachCount.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == frequencies(_source, keyOf)`

[`eachCount` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/eachCount.html)

### eachCountTo (Grouping)

Adds the count for each key to `destination` and returns it.
Missing keys start at zero.

```dart
final counts = {'red': 2};
['red', 'blue', 'red'].groupingBy((color) => color).eachCountTo(counts);
// {red: 4, blue: 1}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law addFrequencies(destination, _source, keyOf) && identical(result, destination)`

[`eachCountTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/eachCountTo.html)

### fold (Grouping)

Groups the elements by key and folds each group, starting with
`initialValue`. All groups start with the same value. Use `foldWithKey`
to create a separate mutable accumulator for each key.

```dart
['fig', 'apple', 'avocado']
    .groupingBy((e) => e[0])
    .fold(0, (total, e) => total + e.length); // {f: 3, a: 12}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == foldBy(_source, keyOf, initialValue, operation)`

[`fold` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/fold.html)

### foldTo (Grouping)

Folds each group into `destination` and returns it. A new key starts
with `initialValue`. An existing key continues from its stored value.

```dart
final totals = {'tea': 5};
[('tea', 3), ('cake', 4)].groupingBy((sale) => sale.first)
    .foldTo(totals, 0, (sum, sale) => sum + sale.second);
// {tea: 8, cake: 4}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law foldInto(destination, _source, keyOf, initialValue, operation) && identical(result, destination)`

[`foldTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/foldTo.html)

### foldWithKey (Grouping)

Folds each group from a value chosen by `initialValueSelector`.

The selector receives the key and the group's first element once.
`operation` receives the key, accumulator and element for every item,
including that first element.

```dart
['ant', 'bee', 'apple'].groupingBy((word) => word[0]).foldWithKey(
  (_, _) => <int>[],
  (_, lengths, word) => lengths..add(word.length),
); // {a: [3, 5], b: [3]}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == foldByKey(_source, keyOf, initialValueSelector, operation)`

[`foldWithKey` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/foldWithKey.html)

### foldWithKeyTo (Grouping)

Folds each group into `destination` and returns it.

Calls `initialValueSelector` only for missing keys. `operation` runs
for every element, including the first one for each new key.

```dart
final stock = {'tea': 10};
final opening = {'tea': 5, 'cake': 8};
['tea', 'cake', 'tea'].groupingBy((item) => item).foldWithKeyTo(
  stock, (item, _) => opening[item]!, (_, left, _) => left - 1,
); // {tea: 8, cake: 7}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law foldByKeyInto(destination, _source, keyOf, initialValueSelector, operation) && identical(result, destination)`

[`foldWithKeyTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/foldWithKeyTo.html)

### reduce (Grouping)

Groups the elements by key and reduces each group, starting with its
first element.

```dart
['fig', 'apple', 'avocado']
    .groupingBy((e) => e[0])
    .reduce((_, longest, e) => e.length > longest.length ? e : longest);
// {f: fig, a: avocado}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == reduceBy(_source, keyOf, operation)`

[`reduce` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/reduce.html)

### reduceTo (Grouping)

Reduces each group into `destination` and returns it.

A new key takes its first element as the starting value. For keys
already in the map, `operation` runs even on the first element.

```dart
final longest = {'a': 'ant'};
['apple', 'bee'].groupingBy((word) => word[0]).reduceTo(
  longest, (_, a, b) => a.length >= b.length ? a : b,
); // {a: apple, b: bee}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law reduceInto(destination, _source, keyOf, operation) && identical(result, destination)`

[`reduceTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/reduceTo.html)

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == aggregateBy(_source, keyOf, operation, first: absentKey)`

[`aggregate` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/aggregate.html)

### aggregateTo (Grouping)

Applies `operation` once per element, updating `destination` in place.

`first` is true only when the key is absent. An existing key with a
null value passes `null` as the accumulator and `false` as `first`.
If `operation` throws, earlier updates remain in `destination`.

```dart
final tags = <String, String?>{'a': null};
['ant', 'bee'].groupingBy((word) => word[0]).aggregateTo(
  tags, (_, previous, word, first) => first ? word : previous,
); // {a: null, b: bee}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law aggregateInto(destination, _source, keyOf, operation, first: absentKey) && identical(result, destination)`

[`aggregateTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/Grouping/aggregateTo.html)

## Maps

### mapKeys

Returns a map with the same values and the keys produced by `transform`.

When several entries produce the same key, the last one wins.

```dart
{'a': 1}.mapKeys((key, _) => key.toUpperCase()); // {A: 1}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == { for (final MapEntry(:key, :value) in entries) transform(key, value): value}`

[`mapKeys` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapKeys.html)

### mapValues

Returns a map with the same keys and the values produced by `transform`.

```dart
{'a': 1}.mapValues((_, value) => value * 10); // {a: 10}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == { for (final MapEntry(:key, :value) in entries) key: transform(key, value)}`

[`mapValues` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapValues.html)

### mapToList

Returns a list with the results of applying `transform` to each entry.

This is Kotlin's `Map.map`; the name differs because Dart's own
`Map.map` returns a map.

```dart
{'a': 1, 'b': 2}.mapToList((key, value) => '$key$value'); // [a1, b2]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == entries.map(onEntry(transform))`

[`mapToList` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapToList.html)

### mapToListTo

Applies `transform` to each entry and appends the results to
`destination`, which is returned.

```dart
{'a': 1}.mapToListTo(['x'], (key, value) => '$key$value'); // [x, a1]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == appendTo(destination, entries.map(onEntry(transform)))`

[`mapToListTo` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapToListTo.html)

### mapNotNull (Map)

Returns a list with only the non-null results of applying `transform` to
each entry.

```dart
{'a': 1, 'b': 2}.mapNotNull((key, value) => value.isEven ? key : null);
// [b]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == [ for (final MapEntry(:key, :value) in entries) ?transform(key, value)]`

[`mapNotNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/mapNotNull.html)

### flatMap (Map)

Returns a single list with all elements produced by applying `transform`
to each entry.

```dart
{'a': 2, 'b': 1}.flatMap((key, value) => List.filled(value, key));
// [a, a, b]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == [ for (final MapEntry(:key, :value) in entries) ...transform(key, value)]`

[`flatMap` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/flatMap.html)

### filter (Map)

Returns a map with the entries that satisfy `predicate`.

```dart
{'a': 1, 'b': 2}.filter((_, value) => value > 1); // {b: 2}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == { for (final MapEntry(:key, :value) in entries) if (predicate(key, value)) key: value}`

[`filter` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/filter.html)

### filterNot (Map)

Returns a map with the entries that do not satisfy `predicate`.

```dart
{'a': 1, 'b': 2}.filterNot((_, value) => value > 1); // {a: 1}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == { for (final MapEntry(:key, :value) in entries) if (!predicate(key, value)) key: value}`

[`filterNot` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/filterNot.html)

### filterKeys

Returns a map with the entries whose key satisfies `predicate`.

```dart
{'a': 1, 'b': 2}.filterKeys((key) => key != 'a'); // {b: 2}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == { for (final MapEntry(:key, :value) in entries) if (predicate(key)) key: value}`

[`filterKeys` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/filterKeys.html)

### filterValues

Returns a map with the entries whose value satisfies `predicate`.

```dart
{'a': 1, 'b': 2}.filterValues((value) => value.isOdd); // {a: 1}
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == { for (final MapEntry(:key, :value) in entries) if (predicate(value)) key: value}`

[`filterValues` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/filterValues.html)

### getValue

Returns the value for `key`.

Throws a `StateError` when the key is missing. A key that is present
with a `null` value returns `null`.

```dart
{'a': 1}.getValue('a'); // 1
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == lookup(this, key, missing: StateError)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == lookup(this, key, missing: defaultValue())`

[`getOrElseIfMissing` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/getOrElseIfMissing.html)

### onEach (Map)

Calls `action` on each entry and returns this map.

```dart
const prices = {'tea': 3, 'cake': 4};
prices.onEach((name, price) => print('$name: $price')); // tea: 3, cake: 4
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law trace(action) == pairs(entries) && identical(result, this)`

[`onEach` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/onEach.html)

### onEachIndexed (Map)

Calls `action` on each entry together with its index and returns this map.

```dart
const prices = {'tea': 3, 'cake': 4};
prices.onEachIndexed((index, name, _) => print('$index: $name'));
// 0: tea, 1: cake
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law trace(action) == indexedPairs(entries) && identical(result, this)`

[`onEachIndexed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/onEachIndexed.html)

### toList (Map)

Returns a list with one key-value pair for each entry.

```dart
{'a': 1, 'b': 2}.toList(); // [(a, 1), (b, 2)]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == [ for (final MapEntry(:key, :value) in entries) (key, value)]`

[`toList` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMap/toList.html)

## Search and check maps

### any (Map)

Whether at least one entry satisfies `predicate`.

```dart
{'ann': 3, 'bob': 8}.any((_, score) => score > 5); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == entries.any(onEntry(predicate))`

[`any` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/any.html)

### all (Map)

Whether every entry satisfies `predicate`.

An empty map gives `true`.

```dart
{'ann': 3, 'bob': 8}.all((_, score) => score > 5); // false
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == entries.every(onEntry(predicate))`

[`all` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/all.html)

### none (Map)

Whether no entry satisfies `predicate`, or whether this map is empty when
no predicate is given.

```dart
{'ann': 3, 'bob': 8}.none((_, score) => score > 9); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (matchingEntries(this, predicate) == 0)`

[`none` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/none.html)

### count (Map)

Returns the number of entries that satisfy `predicate`, or the number of
all entries when no predicate is given.

```dart
{'ann': 3, 'bob': 8, 'cid': 9}.count((_, score) => score > 5); // 2
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == matchingEntries(this, predicate)`

[`count` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/count.html)

### firstNotNullOf (Map)

Returns the first non-null value produced by `transform`.

Throws a `StateError` when `transform` returns `null` for every entry.

```dart
const settings = {'theme': 'dark', 'size': '12'};
settings.firstNotNullOf((_, value) => int.tryParse(value)); // 12
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstNonNull(entries, onEntry(transform), missing: StateError)`

[`firstNotNullOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/firstNotNullOf.html)

### firstNotNullOfOrNull (Map)

Returns the first non-null value produced by `transform`, or `null` when
it returns `null` for every entry.

```dart
{'theme': 'dark'}.firstNotNullOfOrNull((_, value) => int.tryParse(value));
// null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstNonNull(entries, onEntry(transform), missing: null)`

[`firstNotNullOfOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/firstNotNullOfOrNull.html)

### maxBy (Map)

Returns the first entry with the largest value of `selector`.

Throws a `StateError` when this map is empty.

```dart
{'ann': 3, 'bob': 8}.maxBy((_, score) => score).key; // bob
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: true, by: onEntry(selector), empty: StateError)`

[`maxBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/maxBy.html)

### maxByOrNull (Map)

Returns the first entry with the largest value of `selector`, or `null`
when this map is empty.

```dart
<String, int>{}.maxByOrNull((_, score) => score)?.key; // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: true, by: onEntry(selector), empty: null)`

[`maxByOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/maxByOrNull.html)

### maxOf (Map)

Returns the largest value produced by `selector`.

Throws a `StateError` when this map is empty.

```dart
{'ann': 3, 'bob': 8}.maxOf((_, score) => score); // 8
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: true, project: onEntry(selector), empty: StateError)`

[`maxOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/maxOf.html)

### maxOfOrNull (Map)

Returns the largest value produced by `selector`, or `null` when this map
is empty.

```dart
<String, int>{}.maxOfOrNull((_, score) => score); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: true, project: onEntry(selector), empty: null)`

[`maxOfOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/maxOfOrNull.html)

### maxWith (Map)

Returns the first entry that `comparator` orders last.

`comparator` compares two entries. Throws a `StateError` when this map is
empty.

```dart
{'ann': 3, 'bob': 8}.maxWith(compareBy((e) => e.value)).key; // bob
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: true, order: comparator, empty: StateError)`

[`maxWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/maxWith.html)

### maxWithOrNull (Map)

Returns the first entry that `comparator` orders last, or `null` when this
map is empty.

```dart
<String, int>{}.maxWithOrNull(compareBy((e) => e.value))?.key; // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: true, order: comparator, empty: null)`

[`maxWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/maxWithOrNull.html)

### maxOfWith (Map)

Returns the value of `selector` that `comparator` orders last.

Throws a `StateError` when this map is empty.

```dart
{'ann': 3, 'bob': 8}.maxOfWith(reverseOrder(), (_, score) => score); // 3
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: true, project: onEntry(selector), order: comparator, empty: StateError)`

[`maxOfWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/maxOfWith.html)

### maxOfWithOrNull (Map)

Returns the value of `selector` that `comparator` orders last, or `null`
when this map is empty.

```dart
<String, int>{}.maxOfWithOrNull(reverseOrder(), (_, score) => score);
// null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: true, project: onEntry(selector), order: comparator, empty: null)`

[`maxOfWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/maxOfWithOrNull.html)

### minBy (Map)

Returns the first entry with the smallest value of `selector`.

Throws a `StateError` when this map is empty.

```dart
{'ann': 3, 'bob': 8}.minBy((_, score) => score).key; // ann
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: false, by: onEntry(selector), empty: StateError)`

[`minBy` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/minBy.html)

### minByOrNull (Map)

Returns the first entry with the smallest value of `selector`, or `null`
when this map is empty.

```dart
<String, int>{}.minByOrNull((_, score) => score)?.key; // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: false, by: onEntry(selector), empty: null)`

[`minByOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/minByOrNull.html)

### minOf (Map)

Returns the smallest value produced by `selector`.

Throws a `StateError` when this map is empty.

```dart
{'ann': 3, 'bob': 8}.minOf((_, score) => score); // 3
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: false, project: onEntry(selector), empty: StateError)`

[`minOf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/minOf.html)

### minOfOrNull (Map)

Returns the smallest value produced by `selector`, or `null` when this map
is empty.

```dart
<String, int>{}.minOfOrNull((_, score) => score); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: false, project: onEntry(selector), empty: null)`

[`minOfOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/minOfOrNull.html)

### minWith (Map)

Returns the first entry that `comparator` orders first.

`comparator` compares two entries. Throws a `StateError` when this map is
empty.

```dart
{'ann': 3, 'bob': 8}.minWith(compareBy((e) => e.value)).key; // ann
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: false, order: comparator, empty: StateError)`

[`minWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/minWith.html)

### minWithOrNull (Map)

Returns the first entry that `comparator` orders first, or `null` when
this map is empty.

```dart
<String, int>{}.minWithOrNull(compareBy((e) => e.value))?.key; // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: false, order: comparator, empty: null)`

[`minWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/minWithOrNull.html)

### minOfWith (Map)

Returns the value of `selector` that `comparator` orders first.

Throws a `StateError` when this map is empty.

```dart
{'ann': 3, 'bob': 8}.minOfWith(reverseOrder(), (_, score) => score); // 8
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: false, project: onEntry(selector), order: comparator, empty: StateError)`

[`minOfWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/minOfWith.html)

### minOfWithOrNull (Map)

Returns the value of `selector` that `comparator` orders first, or `null`
when this map is empty.

```dart
<String, int>{}.minOfWithOrNull(reverseOrder(), (_, score) => score);
// null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == firstBest(entries, largest: false, project: onEntry(selector), order: comparator, empty: null)`

[`minOfWithOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxMapAggregate/minOfWithOrNull.html)

## Lists

### lastIndex

The index of the last element, or `-1` when this list is empty.

```dart
['a', 'b', 'c'].lastIndex; // 2
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == length - 1`

[`lastIndex` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/lastIndex.html)

### takeLast

Returns a list with the last `n` elements.

Throws an `ArgumentError` when `n` is negative.

```dart
[1, 2, 3, 4].takeLast(2); // [3, 4]
```

![Animated example of takeLast](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/takeLast.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == suffix(this, count: n)`

[`takeLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/takeLast.html)

### dropLast

Returns a list with all elements except the last `n`.

Throws an `ArgumentError` when `n` is negative.

```dart
[1, 2, 3, 4].dropLast(1); // [1, 2, 3]
```

![Animated example of dropLast](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/dropLast.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == withoutSuffix(this, count: n)`

[`dropLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/dropLast.html)

### takeLastWhile

Returns a list with the trailing elements that satisfy `predicate`.

```dart
[1, 2, 3, 4].takeLastWhile((e) => e > 2); // [3, 4]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == suffix(this, whileTrue: predicate)`

[`takeLastWhile` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/takeLastWhile.html)

### dropLastWhile

Returns a list with all elements except the trailing ones that satisfy
`predicate`.

```dart
[1, 2, 3, 4].dropLastWhile((e) => e > 2); // [1, 2]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == withoutSuffix(this, whileTrue: predicate)`

[`dropLastWhile` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/dropLastWhile.html)

### slice

Returns a list with the elements at the given `indices`, in that order.

Throws a `RangeError` when an index is out of bounds.

```dart
['a', 'b', 'c', 'd'].slice([3, 0]); // [d, a]
```

![Animated example of slice](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/slice.svg)

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == gather(this, indices, invalid: RangeError)`

[`slice` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxListSlice/slice.html)

### removeAll

Removes every element that is also in `elements`, and returns whether
this list changed.

```dart
final numbers = [1, 2, 3, 2];
numbers.removeAll([2, 5]); // true
numbers; // [1, 3]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law this == nonMembers(old(this), elements) && result == (length != old(length))`

[`removeAll` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/removeAll.html)

### retainAll

Keeps only the elements that are also in `elements`, and returns whether
this list changed.

```dart
final numbers = [1, 2, 3, 2];
numbers.retainAll([2, 5]); // true
numbers; // [2, 2]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law this == members(old(this), elements) && result == (length != old(length))`

[`retainAll` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/retainAll.html)

### removeFirstOrNull

Removes the first element and returns it, or returns `null` when this
list is empty.

```dart
final queue = ['a', 'b'];
queue.removeFirstOrNull(); // a
queue; // [b]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law popFront(old(this), this, result, empty: null)`

[`removeFirstOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/removeFirstOrNull.html)

### removeLastOrNull

Removes the last element and returns it, or returns `null` when this list
is empty.

```dart
final stack = ['a', 'b'];
stack.removeLastOrNull(); // b
stack; // [a]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law popBack(old(this), this, result, empty: null)`

[`removeLastOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxList/removeLastOrNull.html)

## Random elements

### shuffled

Returns a new list with the elements of this collection in random order.

```dart
[1, 2, 3].shuffled(Random(42));
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law fresh(result) && permutation(result, this)`

[`shuffled` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableRandom/shuffled.html)

### random

Returns a random element.

Throws a `StateError` when this collection is empty.

```dart
['heads', 'tails'].random();
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law occurrence(result, this, empty: StateError)`

[`random` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableRandom/random.html)

### randomOrNull

Returns a random element, or `null` when this collection is empty.

```dart
<String>[].randomOrNull(); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law occurrence(result, this, empty: null)`

[`randomOrNull` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableRandom/randomOrNull.html)

## Empty and null

### ifEmpty

Returns this collection, or the result of `defaultValue` when it is
empty.

A list or a set takes and returns its own type.

```dart
<String>[].ifEmpty(() => ['none']); // [none]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (isEmpty ? defaultValue() : this)`

[`ifEmpty` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxIterableTransform/ifEmpty.html)

### orEmpty

Returns this collection, or an empty one when it is `null`.

```dart
Iterable<int>? ids;
ids.orEmpty().length; // 0
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (this ?? emptyIterable())`

[`orEmpty` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNullableIterable/orEmpty.html)

### isNullOrEmpty

Whether this collection is `null` or has no elements.

```dart
List<int>? ids;
ids.isNullOrEmpty(); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (this == null || isEmpty)`

[`isNullOrEmpty` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNullableIterable/isNullOrEmpty.html)

## Cut strings

### substringBefore

Returns the part before the first `delimiter`.

Without a `delimiter` in this string the result is
`missingDelimiterValue`, which defaults to the string itself.

```dart
'ann@example.com'.substringBefore('@'); // ann
'ann'.substringBefore('@'); // ann
'ann'.substringBefore('@', 'nobody'); // nobody
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == extractSide(this, delimiter, side: before, occurrence: first, missing: missingDelimiterValue ?? this)`

[`substringBefore` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/substringBefore.html)

### substringAfter

Returns the part after the first `delimiter`.

Without a `delimiter` in this string the result is
`missingDelimiterValue`, which defaults to the string itself.

```dart
'ann@example.com'.substringAfter('@'); // example.com
'ann'.substringAfter('@', 'no domain'); // no domain
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == extractSide(this, delimiter, side: after, occurrence: first, missing: missingDelimiterValue ?? this)`

[`substringAfter` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/substringAfter.html)

### substringBeforeLast

Returns the part before the last `delimiter`.

Without a `delimiter` in this string the result is
`missingDelimiterValue`, which defaults to the string itself.

```dart
'photos/2026/cat.png'.substringBeforeLast('/'); // photos/2026
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == extractSide(this, delimiter, side: before, occurrence: last, missing: missingDelimiterValue ?? this)`

[`substringBeforeLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/substringBeforeLast.html)

### substringAfterLast

Returns the part after the last `delimiter`.

Without a `delimiter` in this string the result is
`missingDelimiterValue`, which defaults to the string itself.

```dart
'photos/2026/cat.png'.substringAfterLast('/'); // cat.png
'README'.substringAfterLast('.', 'no extension'); // no extension
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == extractSide(this, delimiter, side: after, occurrence: last, missing: missingDelimiterValue ?? this)`

[`substringAfterLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/substringAfterLast.html)

### removePrefix

Returns a copy without `prefix`, or this string when it does not start
with `prefix`.

```dart
'www.dart.dev'.removePrefix('www.'); // dart.dev
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == stripOne(this, prefix: prefix)`

[`removePrefix` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/removePrefix.html)

### removeSuffix

Returns a copy without `suffix`, or this string when it does not end with
`suffix`.

```dart
'cat.png'.removeSuffix('.png'); // cat
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == stripOne(this, suffix: suffix)`

[`removeSuffix` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/removeSuffix.html)

### removeSurrounding

Returns a copy without `prefix` and `suffix`, or this string when it does
not have both.

`suffix` defaults to `prefix`.

```dart
'"quoted"'.removeSurrounding('"'); // quoted
'[1, 2]'.removeSurrounding('[', ']'); // 1, 2
'[1, 2'.removeSurrounding('[', ']'); // [1, 2
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == stripDisjoint(this, prefix, suffix ?? prefix)`

[`removeSurrounding` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/removeSurrounding.html)

### take (String)

Returns the first `n` characters, or this string when it is shorter.

They are counted as `String.length` counts them, so an emoji can be cut in
two. `text.characters.take(n)` of `package:characters` keeps it whole.
Throws an `ArgumentError` when `n` is negative.

```dart
'2026-12-24'.take(4); // 2026
'fig'.take(9); // fig
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == keepUnits(this, n, fromEnd: false)`

[`take` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/take.html)

### drop (String)

Returns a copy without the first `n` characters.

They are counted as `String.length` counts them. Throws an
`ArgumentError` when `n` is negative.

```dart
'2026-12-24'.drop(5); // 12-24
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == dropUnits(this, n, fromEnd: false)`

[`drop` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/drop.html)

### takeLast (String)

Returns the last `n` characters, or this string when it is shorter.

They are counted as `String.length` counts them. Throws an
`ArgumentError` when `n` is negative.

```dart
'4000 1234 5678 9010'.takeLast(4); // 9010
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == keepUnits(this, n, fromEnd: true)`

[`takeLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/takeLast.html)

### dropLast (String)

Returns a copy without the last `n` characters.

They are counted as `String.length` counts them. Throws an
`ArgumentError` when `n` is negative.

```dart
'2026-12-24'.dropLast(3); // 2026-12
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == dropUnits(this, n, fromEnd: true)`

[`dropLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/dropLast.html)

## Split and compare strings

### chunked (String)

Splits this string into pieces of the given `size`; the last one can be
shorter.

Characters are counted as `String.length` counts them. Throws an
`ArgumentError` when `size` is not positive.

```dart
'4000123456789010'.chunked(4).join(' '); // 4000 1234 5678 9010
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == windows(this, width: size, stride: size, partial: true)`

[`chunked` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/chunked.html)

### chunkedTransform (String)

Applies `transform` to successive pieces of `size` UTF-16 code units.

Includes the last piece even if it is shorter. Throws an `ArgumentError`
for a non-positive `size`.

```dart
'12345'.chunkedTransform(2, int.parse); // [12, 34, 5]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == windows(this, width: size, stride: size, partial: true).map(transform)`

[`chunkedTransform` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/chunkedTransform.html)

### windowed (String)

Returns a list of the pieces of the given `size` that start at every
`step`th character.

Pieces at the end with fewer than `size` characters are dropped unless
`partialWindows` is `true`. Characters are counted as `String.length`
counts them. Throws an `ArgumentError` when `size` or `step` is not
positive.

```dart
'abcd'.windowed(2); // [ab, bc, cd]
'abcd'.windowed(3, step: 2, partialWindows: true); // [abc, cd]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == windows(this, width: size, stride: step, partial: partialWindows)`

[`windowed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/windowed.html)

### windowedTransform (String)

Applies `transform` once to each substring of `size` UTF-16 code units
starting at offsets zero, `step`, twice `step` and so on.

Shorter substrings at the end are included only when `partialWindows`
is `true`. Throws an `ArgumentError` if `size` or `step` is not positive.

```dart
'0123'.windowedTransform(2, int.parse); // [1, 12, 23]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == windows(this, width: size, stride: step, partial: partialWindows).map(transform)`

[`windowedTransform` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/windowedTransform.html)

### lines

Splits this string into its lines.

A line ends with `\n`, `\r\n` or `\r`. Text that ends with one of these
has an empty last line, unlike with the `LineSplitter` of `dart:convert`.

```dart
'one\ntwo\r\nthree'.lines(); // [one, two, three]
'one\n'.lines().length; // 2
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == splitLines(this, keepEmpty: true)`

[`lines` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/lines.html)

### commonPrefixWith

Returns the longest text that both this string and `other` start with.

```dart
'photos/cat.png'.commonPrefixWith('photos/dog.png'); // photos/
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == commonPrefix(this, other, boundary: codePoint)`

[`commonPrefixWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/commonPrefixWith.html)

### commonSuffixWith

Returns the longest text that both this string and `other` end with.

```dart
'photos/cat.png'.commonSuffixWith('icons/dog.png'); // .png
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == commonSuffix(this, other, boundary: codePoint)`

[`commonSuffixWith` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/commonSuffixWith.html)

## Change strings

### replaceBefore

Returns a copy with the part before the first `delimiter` replaced by
`replacement`.

Without a `delimiter` in this string the result is
`missingDelimiterValue`, which defaults to the string itself.

```dart
'http://dart.dev'.replaceBefore(':', 'https'); // https://dart.dev
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == replaceSide(this, delimiter, replacement, side: before, occurrence: first, missing: missingDelimiterValue ?? this)`

[`replaceBefore` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/replaceBefore.html)

### replaceAfter

Returns a copy with the part after the first `delimiter` replaced by
`replacement`.

Without a `delimiter` in this string the result is
`missingDelimiterValue`, which defaults to the string itself.

```dart
'token=a1b2'.replaceAfter('=', '***'); // token=***
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == replaceSide(this, delimiter, replacement, side: after, occurrence: first, missing: missingDelimiterValue ?? this)`

[`replaceAfter` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/replaceAfter.html)

### replaceBeforeLast

Returns a copy with the part before the last `delimiter` replaced by
`replacement`.

Without a `delimiter` in this string the result is
`missingDelimiterValue`, which defaults to the string itself.

```dart
'photos/2026/cat.png'.replaceBeforeLast('/', 'pets'); // pets/cat.png
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == replaceSide(this, delimiter, replacement, side: before, occurrence: last, missing: missingDelimiterValue ?? this)`

[`replaceBeforeLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/replaceBeforeLast.html)

### replaceAfterLast

Returns a copy with the part after the last `delimiter` replaced by
`replacement`.

Without a `delimiter` in this string the result is
`missingDelimiterValue`, which defaults to the string itself.

```dart
'cat.small.png'.replaceAfterLast('.', 'webp'); // cat.small.webp
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == replaceSide(this, delimiter, replacement, side: after, occurrence: last, missing: missingDelimiterValue ?? this)`

[`replaceAfterLast` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/replaceAfterLast.html)

### replaceFirstChar

Returns a copy with the first character replaced by the result of
`transform`.

An empty string stays empty. This is how Kotlin capitalizes a word.

```dart
'kotlin'.replaceFirstChar((c) => c.toUpperCase()); // Kotlin
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == mapFirstCodePoint(this, transform)`

[`replaceFirstChar` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/replaceFirstChar.html)

### reversed (String)

Returns a copy with the characters in reverse order.

It reverses code points, so most emoji stay whole. One that is made of
several code points, such as a flag, does not.

```dart
'stressed'.reversed(); // desserts
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == reverseCodePoints(this)`

[`reversed` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/reversed.html)

### trimIndent

Returns a copy without the indent that all its lines share.

Blank lines do not count for the indent. The first and the last line are
removed when they are blank, so the text of a `'''` string can be indented
like the code around it. The result joins the lines with `\n`.

```dart
const query = '''
    select name
      from fruits
    ''';
query.trimIndent().lines(); // [select name,   from fruits]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == dedent(this, by: minimumNonBlankIndent)`

[`trimIndent` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/trimIndent.html)

### trimMargin

Returns a copy in which each line starts after its `marginPrefix`.

Only whitespace can come before `marginPrefix`; a line without it stays as
it is. The first and the last line are removed when they are blank. The
result joins the lines with `\n`. Throws an `ArgumentError` when
`marginPrefix` is blank.

```dart
const list = '''
    |fruits
    |  fig
    ''';
list.trimMargin().lines(); // [fruits,   fig]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == stripMargins(this, marginPrefix, rejectBlank: true)`

[`trimMargin` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/trimMargin.html)

### prependIndent

Returns a copy with `indent` added in front of each line.

A blank line that is shorter than `indent` becomes `indent`, and a longer
one stays as it is. The result joins the lines with `\n`.

```dart
'one\ntwo'.prependIndent('- ').lines(); // [- one, - two]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == indentLines(this, indent, padBlank: true)`

[`prependIndent` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/prependIndent.html)

## Blank and empty strings

### isBlank

Whether this string is empty or has only whitespace, which is what
`String.trim` removes.

```dart
'  \n'.isBlank(); // true
' a '.isBlank(); // false
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == trim().isEmpty`

[`isBlank` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/isBlank.html)

### isNotBlank

Whether this string has something other than whitespace.

```dart
' a '.isNotBlank(); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == !isBlank()`

[`isNotBlank` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/isNotBlank.html)

### ifBlank

Returns this string, or the result of `defaultValue` when it is empty or
has only whitespace.

```dart
'  '.ifBlank(() => 'untitled'); // untitled
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (isBlank() ? defaultValue() : this)`

[`ifBlank` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/ifBlank.html)

### isNullOrBlank

Whether this string is `null`, empty or has only whitespace.

```dart
String? name;
name.isNullOrBlank(); // true
' '.isNullOrBlank(); // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (this == null || isBlank())`

[`isNullOrBlank` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNullableString/isNullOrBlank.html)

### ifEmpty (String)

Returns this string, or the result of `defaultValue` when it is empty.

```dart
''.ifEmpty(() => 'untitled'); // untitled
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (isEmpty ? defaultValue() : this)`

[`ifEmpty` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxString/ifEmpty.html)

### isNullOrEmpty (String)

Whether this string is `null` or empty.

```dart
String? name;
name.isNullOrEmpty(); // true
' '.isNullOrEmpty(); // false
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (this == null || isEmpty)`

[`isNullOrEmpty` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNullableString/isNullOrEmpty.html)

### orEmpty (String)

Returns this string, or an empty one when it is `null`.

```dart
String? name;
name.orEmpty().length; // 0
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (this ?? "")`

[`orEmpty` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxNullableString/orEmpty.html)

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@ensures calls(builderAction) == 1`

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == frozenSnapshot(emptyList(), builderAction)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@ensures calls(builderAction) == 1`

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == frozenSnapshot(emptySet(), builderAction)`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@ensures calls(builderAction) == 1`

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == frozenSnapshot(emptyMap(), builderAction)`

[`buildMap` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/buildMap.html)

### buildString

Builds a string by writing to a `StringBuffer` inside `builderAction`.

```dart
final countdown = buildString((buffer) {
  for (var second = 3; second > 0; second--) {
    buffer.write('$second, ');
  }
  buffer.write('go');
}); // 3, 2, 1, go
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@ensures calls(builderAction) == 1`

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == bufferSnapshot(builderAction) && calls(builderAction) == 1`

[`buildString` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/buildString.html)

## Scope functions

### let

Calls `block` with this value as its argument and returns its result.

```dart
int.tryParse('42')?.let((it) => 'The answer is $it'); // The answer is 42
int.tryParse('?')?.let((it) => 'The answer is $it'); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law calls(block) == 1 && result == block(this)`

[`let` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxScope/let.html)

### also

Calls `block` with this value as its argument and returns this value.

```dart
final total = [1, 2, 3].sum.also((it) => print('total: $it')); // 6
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law calls(block) == 1 && result == this`

[`also` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxScope/also.html)

### takeIf

Returns this value if it satisfies `predicate`, or `null` otherwise.

```dart
final even = 4.takeIf((it) => it.isEven); // 4
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (predicate(this) ? this : null)`

[`takeIf` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxScope/takeIf.html)

### takeUnless

Returns this value if it does not satisfy `predicate`, or `null`
otherwise.

```dart
final odd = 4.takeUnless((it) => it.isEven); // null
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (predicate(this) ? null : this)`

[`takeUnless` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxScope/takeUnless.html)

### repeat

Runs `action` the given number of `times`, passing the zero-based index of
the current iteration.

Does nothing when `times` is zero or negative.

```dart
repeat(3, (index) => print('attempt $index'));
// attempt 0, attempt 1, attempt 2
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law trace(action) == range(0, max(0, times))`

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

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == this.$1`

[`first` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxPair/first.html)

### second

The second value, the same as `$2`.

```dart
('age', 42).second; // 42
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == this.$2`

[`second` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxPair/second.html)

### third

The third value, the same as `$3`.

```dart
('age', 42, true).third; // true
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == this.$3`

[`third` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxTriple/third.html)

### to

Creates a pair from this value and `that`.

The record literal `(a, b)` does the same; `to` reads well in chains.

```dart
'age'.to(42); // (age, 42)
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == (this, that)`

[`to` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxTo/to.html)

### toList (Pair)

Returns a list with both values of this pair.

```dart
(1, 2).toList(); // [1, 2]
```

[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) `@law result == [$1, $2]`

[`toList` in the API documentation](https://pub.dev/documentation/ktx/latest/ktx/KtxPairToList/toList.html)
