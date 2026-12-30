# KTX contract inventory

Generated from this checkout (pubspec version 2.5.0). Changes on the development branch may be unreleased.

See [how verification works](../doc/verification.md) for assumptions and limits.

Numbers count model obligations per solver. R means reduction to primitives or a checked callee. The translation from Dart to the model is trusted in both cases.

For 16 **AST** rows, Pur translates the whole law and body independently. For 53 **Parameterized** rows, the comment selects operands in a project proof. The other 228 rows require the exact conclusion of a dedicated rule or checked callee.

## Public API

| Source | SMT | Inline Pur law |
| --- | ---: | --- |
| [`Grouping.aggregate`](../lib/src/collections/grouping.dart#L45) | R | `result == aggregateBy(_source, keyOf, operation, first: absentKey)` |
| [`Grouping.aggregateTo`](../lib/src/collections/grouping.dart#L63) | 6 | `aggregateInto(destination, _source, keyOf, operation, first: absentKey) && identical(result, destination)` |
| [`Grouping.eachCount`](../lib/src/collections/grouping.dart#L207) | R | `result == frequencies(_source, keyOf)` |
| [`Grouping.eachCountTo`](../lib/src/collections/grouping.dart#L219) | 6 | `addFrequencies(destination, _source, keyOf) && identical(result, destination)` |
| [`Grouping.fold`](../lib/src/collections/grouping.dart#L90) | R | `result == foldBy(_source, keyOf, initialValue, operation)` |
| [`Grouping.foldTo`](../lib/src/collections/grouping.dart#L106) | 5 | `foldInto(destination, _source, keyOf, initialValue, operation) && identical(result, destination)` |
| [`Grouping.foldWithKey`](../lib/src/collections/grouping.dart#L131) | R | `result == foldByKey(_source, keyOf, initialValueSelector, operation)` |
| [`Grouping.foldWithKeyTo`](../lib/src/collections/grouping.dart#L150) | 6 | `foldByKeyInto(destination, _source, keyOf, initialValueSelector, operation) && identical(result, destination)` |
| [`Grouping.keyOf`](../lib/src/collections/grouping.dart#L30) | 1 | `identical(result, initial(keyOf))` |
| [`Grouping.new`](../lib/src/collections/grouping.dart#L22) | R | `captures(_source, keyOf) && lazySource(_source)` |
| [`Grouping.reduce`](../lib/src/collections/grouping.dart#L171) | R | `result == reduceBy(_source, keyOf, operation)` |
| [`Grouping.reduceTo`](../lib/src/collections/grouping.dart#L187) | 5 | `reduceInto(destination, _source, keyOf, operation) && identical(result, destination)` |
| [`KtxComparableIterable.isSorted`](../lib/src/collections/iterable_sort.dart#L176) | 1 | **Parameterized** `result == ordered(this, order: comparator, descending: false)` |
| [`KtxComparableIterable.isSortedDescending`](../lib/src/collections/iterable_sort.dart#L189) | 1 | **Parameterized** `result == ordered(this, by: natural, descending: true)` |
| [`KtxComparableIterable.max`](../lib/src/collections/iterable_sort.dart#L200) | 1 | **Parameterized** `result == firstBest(this, largest: true, empty: StateError)` |
| [`KtxComparableIterable.maxOrNull`](../lib/src/collections/iterable_sort.dart#L213) | 1 | **Parameterized** `result == firstBest(this, largest: true, empty: null)` |
| [`KtxComparableIterable.min`](../lib/src/collections/iterable_sort.dart#L227) | 1 | **Parameterized** `result == firstBest(this, largest: false, empty: StateError)` |
| [`KtxComparableIterable.minOrNull`](../lib/src/collections/iterable_sort.dart#L240) | 1 | **Parameterized** `result == firstBest(this, largest: false, empty: null)` |
| [`KtxComparableIterable.sorted`](../lib/src/collections/iterable_sort.dart#L151) | R | `stableSortOf(result, this, comparator ?? naturalOrder())` |
| [`KtxComparableIterable.sortedDescending`](../lib/src/collections/iterable_sort.dart#L162) | R | `stableSortOf(result, this, reverseOrder())` |
| [`KtxComparableList.sortDescending`](../lib/src/collections/list.dart#L356) | R | `stableSortOf(this, old(this), reverseOrder())` |
| [`KtxComparator.reversed`](../lib/src/comparisons.dart#L261) | R | `result(a, b) == this(b, a)` |
| [`KtxComparator.thenBy`](../lib/src/comparisons.dart#L191) | 1 | `result(a, b) == onTie(this(a, b), keyOrder(selector, compareValues)(a, b))` |
| [`KtxComparator.thenByDescending`](../lib/src/comparisons.dart#L209) | 1 | `result(a, b) == onTie(this(a, b), keyOrder(selector, compareValues)(b, a))` |
| [`KtxComparator.thenComparator`](../lib/src/comparisons.dart#L231) | 1 | `result(a, b) == onTie(this(a, b), comparator(a, b))` |
| [`KtxComparator.thenDescending`](../lib/src/comparisons.dart#L247) | 1 | `result(a, b) == onTie(this(a, b), comparator(b, a))` |
| [`KtxIterableAggregate.allDistinct`](../lib/src/collections/iterable_aggregate.dart#L475) | 1 | `result == pairwiseDistinct(this)` |
| [`KtxIterableAggregate.allDistinctBy`](../lib/src/collections/iterable_aggregate.dart#L494) | 4 | `result == pairwiseDistinct(map(selector))` |
| [`KtxIterableAggregate.allEqual`](../lib/src/collections/iterable_aggregate.dart#L508) | 1 | `result == equalToFirst(this)` |
| [`KtxIterableAggregate.allEqualBy`](../lib/src/collections/iterable_aggregate.dart#L528) | 4 | `result == equalToFirst(map(selector))` |
| [`KtxIterableAggregate.containsAll`](../lib/src/collections/iterable_aggregate.dart#L177) | 4 | **Parameterized** `result == elements.every(this.contains)` |
| [`KtxIterableAggregate.find`](../lib/src/collections/iterable_aggregate.dart#L68) | 2 | `result == firstMatch(this, predicate, missing: null)` |
| [`KtxIterableAggregate.findLast`](../lib/src/collections/iterable_aggregate.dart#L83) | 6 | `result == lastMatch(this, predicate, missing: null)` |
| [`KtxIterableAggregate.firstNotNullOf`](../lib/src/collections/iterable_aggregate.dart#L108) | 1 | `result == firstNonNull(this, transform, missing: StateError)` |
| [`KtxIterableAggregate.firstNotNullOfOrNull`](../lib/src/collections/iterable_aggregate.dart#L120) | 1 | `result == firstNonNull(this, transform, missing: null)` |
| [`KtxIterableAggregate.indexOfFirst`](../lib/src/collections/iterable_aggregate.dart#L135) | 3 | `result == firstIndex(this, predicate, missing: -1)` |
| [`KtxIterableAggregate.indexOfLast`](../lib/src/collections/iterable_aggregate.dart#L152) | 7 | `result == lastIndex(this, predicate, missing: -1)` |
| [`KtxIterableAggregate.maxBy`](../lib/src/collections/iterable_aggregate.dart#L205) | 1 | **Parameterized** `result == firstBest(this, largest: true, by: selector, empty: StateError)` |
| [`KtxIterableAggregate.maxByOrNull`](../lib/src/collections/iterable_aggregate.dart#L220) | 1 | **Parameterized** `result == firstBest(this, largest: true, by: selector, empty: null)` |
| [`KtxIterableAggregate.maxOf`](../lib/src/collections/iterable_aggregate.dart#L271) | 1 | **Parameterized** `result == firstBest(this, largest: true, project: selector, empty: StateError)` |
| [`KtxIterableAggregate.maxOfOrNull`](../lib/src/collections/iterable_aggregate.dart#L286) | 1 | **Parameterized** `result == firstBest(this, largest: true, project: selector, empty: null)` |
| [`KtxIterableAggregate.maxOfWith`](../lib/src/collections/iterable_aggregate.dart#L339) | 1 | **Parameterized** `result == firstBest(this, largest: true, project: selector, order: comparator, empty: StateError)` |
| [`KtxIterableAggregate.maxOfWithOrNull`](../lib/src/collections/iterable_aggregate.dart#L354) | 1 | **Parameterized** `result == firstBest(this, largest: true, project: selector, order: comparator, empty: null)` |
| [`KtxIterableAggregate.maxWith`](../lib/src/collections/iterable_aggregate.dart#L409) | 1 | **Parameterized** `result == firstBest(this, largest: true, order: comparator, empty: StateError)` |
| [`KtxIterableAggregate.maxWithOrNull`](../lib/src/collections/iterable_aggregate.dart#L424) | 1 | **Parameterized** `result == firstBest(this, largest: true, order: comparator, empty: null)` |
| [`KtxIterableAggregate.minBy`](../lib/src/collections/iterable_aggregate.dart#L238) | 1 | **Parameterized** `result == firstBest(this, largest: false, by: selector, empty: StateError)` |
| [`KtxIterableAggregate.minByOrNull`](../lib/src/collections/iterable_aggregate.dart#L253) | 1 | **Parameterized** `result == firstBest(this, largest: false, by: selector, empty: null)` |
| [`KtxIterableAggregate.minOf`](../lib/src/collections/iterable_aggregate.dart#L305) | 1 | **Parameterized** `result == firstBest(this, largest: false, project: selector, empty: StateError)` |
| [`KtxIterableAggregate.minOfOrNull`](../lib/src/collections/iterable_aggregate.dart#L320) | 1 | **Parameterized** `result == firstBest(this, largest: false, project: selector, empty: null)` |
| [`KtxIterableAggregate.minOfWith`](../lib/src/collections/iterable_aggregate.dart#L374) | 1 | **Parameterized** `result == firstBest(this, largest: false, project: selector, order: comparator, empty: StateError)` |
| [`KtxIterableAggregate.minOfWithOrNull`](../lib/src/collections/iterable_aggregate.dart#L389) | 1 | **Parameterized** `result == firstBest(this, largest: false, project: selector, order: comparator, empty: null)` |
| [`KtxIterableAggregate.minWith`](../lib/src/collections/iterable_aggregate.dart#L441) | 1 | **Parameterized** `result == firstBest(this, largest: false, order: comparator, empty: StateError)` |
| [`KtxIterableAggregate.minWithOrNull`](../lib/src/collections/iterable_aggregate.dart#L456) | 1 | **Parameterized** `result == firstBest(this, largest: false, order: comparator, empty: null)` |
| [`KtxIterableAggregate.sumOf`](../lib/src/collections/iterable_aggregate.dart#L48) | 5 | `result == sumLeft(map(selector), zero: typedZero)` |
| [`KtxIterableAssociate.associate`](../lib/src/collections/iterable_associate.dart#L18) | 5 | `result == lastByKey(map(transform))` |
| [`KtxIterableAssociate.associateBy`](../lib/src/collections/iterable_associate.dart#L34) | 5 | **AST** `result == {for (final x in this) keySelector(x): x}` |
| [`KtxIterableAssociate.associateByTo`](../lib/src/collections/iterable_associate.dart#L48) | 5 | `writeLastByKey(destination, this, keySelector) && identical(result, destination)` |
| [`KtxIterableAssociate.associateByTransform`](../lib/src/collections/iterable_associate.dart#L71) | 5 | **AST** `result == {for (final x in this) keySelector(x): valueTransform(x)}` |
| [`KtxIterableAssociate.associateByTransformTo`](../lib/src/collections/iterable_associate.dart#L88) | 5 | `writeLastByKey(destination, this, keySelector, valueTransform) && identical(result, destination)` |
| [`KtxIterableAssociate.associateWith`](../lib/src/collections/iterable_associate.dart#L116) | 5 | **AST** `result == {for (final x in this) x: valueSelector(x)}` |
| [`KtxIterableAssociate.groupBy`](../lib/src/collections/iterable_associate.dart#L131) | 5 | `result == orderedGroups(this, keySelector)` |
| [`KtxIterableAssociate.groupByTo`](../lib/src/collections/iterable_associate.dart#L144) | 9 | `appendGroups(destination, this, keySelector) && identical(result, destination)` |
| [`KtxIterableAssociate.groupByTransform`](../lib/src/collections/iterable_associate.dart#L168) | 5 | `result == orderedGroups(this, keySelector, valueTransform)` |
| [`KtxIterableAssociate.groupByTransformTo`](../lib/src/collections/iterable_associate.dart#L186) | 9 | `appendGroups(destination, this, keySelector, valueTransform) && identical(result, destination)` |
| [`KtxIterableAssociate.groupingBy`](../lib/src/collections/iterable_associate.dart#L209) | R | `result == lazyGroups(this, keySelector)` |
| [`KtxIterableCount.count`](../lib/src/collections/iterable_aggregate.dart#L12) | 3 | `result == matches(this, predicate)` |
| [`KtxIterableCount.none`](../lib/src/collections/iterable_aggregate.dart#L29) | 1 | `result == (matches(this, predicate) == 0)` |
| [`KtxIterableIndexed.filterIndexed`](../lib/src/collections/iterable_transform.dart#L478) | 5 | `result == selectIndexed(this, predicate)` |
| [`KtxIterableIndexed.flatMapIndexed`](../lib/src/collections/iterable_transform.dart#L463) | 5 | `result == transformIndexed(this, transform, flatten: true)` |
| [`KtxIterableIndexed.foldIndexed`](../lib/src/collections/iterable_transform.dart#L531) | 2 | `result == foldLeftIndexed(this, initial, operation)` |
| [`KtxIterableIndexed.forEachIndexed`](../lib/src/collections/iterable_transform.dart#L496) | 4 | `trace(action) == indexed(this)` |
| [`KtxIterableIndexed.mapIndexed`](../lib/src/collections/iterable_transform.dart#L408) | 9 | `result == transformIndexed(this, transform)` |
| [`KtxIterableIndexed.mapIndexedNotNull`](../lib/src/collections/iterable_transform.dart#L448) | 5 | `result == transformIndexed(this, transform, skipNull: true)` |
| [`KtxIterableIndexed.mapIndexedTo`](../lib/src/collections/iterable_transform.dart#L428) | 5 | `result == appendTo(destination, transformIndexed(this, transform))` |
| [`KtxIterableIndexed.onEachIndexed`](../lib/src/collections/iterable_transform.dart#L514) | 4 | `trace(action) == indexed(this) && result == holdOrCopy(this)` |
| [`KtxIterableIndexed.reduceIndexed`](../lib/src/collections/iterable_transform.dart#L554) | 1 | `result == reduceLeftIndexed(this, operation, empty: StateError)` |
| [`KtxIterableIndexed.reduceIndexedOrNull`](../lib/src/collections/iterable_transform.dart#L568) | 1 | `result == reduceLeftIndexed(this, operation, empty: null)` |
| [`KtxIterableIndexed.runningFoldIndexed`](../lib/src/collections/iterable_transform.dart#L586) | 7 | `result == prefixFoldsIndexed(this, initial, operation)` |
| [`KtxIterableIndexed.runningReduceIndexed`](../lib/src/collections/iterable_transform.dart#L622) | 7 | `result == prefixReductionsIndexed(this, operation, empty: [])` |
| [`KtxIterableIndexed.scanIndexed`](../lib/src/collections/iterable_transform.dart#L606) | R | `result == prefixFoldsIndexed(this, initial, operation)` |
| [`KtxIterableOfEntries.toMap`](../lib/src/collections/iterable_transform.dart#L786) | 5 | `result == lastByKey(this)` |
| [`KtxIterableOfIterables.flatten`](../lib/src/collections/iterable_transform.dart#L730) | 4 | **AST** `result == [for (final row in this) ...row]` |
| [`KtxIterableOfPairs.toMap`](../lib/src/collections/iterable_transform.dart#L771) | 5 | **AST** `result == {for (final (k, v) in this) k: v}` |
| [`KtxIterableOfPairs.unzip`](../lib/src/collections/iterable_transform.dart#L747) | 8 | `result == (firsts(this), seconds(this))` |
| [`KtxIterableRandom.random`](../lib/src/collections/iterable_transform.dart#L657) | 1 | `occurrence(result, this, empty: StateError)` |
| [`KtxIterableRandom.randomOrNull`](../lib/src/collections/iterable_transform.dart#L670) | 1 | `occurrence(result, this, empty: null)` |
| [`KtxIterableRandom.shuffled`](../lib/src/collections/iterable_transform.dart#L645) | 1 | `fresh(result) && permutation(result, this)` |
| [`KtxIterableSort.isSortedBy`](../lib/src/collections/iterable_sort.dart#L104) | 1 | **Parameterized** `result == ordered(this, by: selector, descending: false)` |
| [`KtxIterableSort.isSortedByDescending`](../lib/src/collections/iterable_sort.dart#L118) | 1 | **Parameterized** `result == ordered(this, by: selector, descending: true)` |
| [`KtxIterableSort.isSortedWith`](../lib/src/collections/iterable_sort.dart#L92) | 1 | **Parameterized** `result == ordered(this, order: comparator, descending: false)` |
| [`KtxIterableSort.sortTo`](../lib/src/collections/iterable_sort.dart#L74) | 5 | `stableSortOf(destination, concat(old(destination), this), comparator) && identical(result, destination)` |
| [`KtxIterableSort.sortedBy`](../lib/src/collections/iterable_sort.dart#L39) | 2 | **Parameterized** `stableSortOf(result, this, byKey(selector, descending: false)) && calls(selector) == length` |
| [`KtxIterableSort.sortedByDescending`](../lib/src/collections/iterable_sort.dart#L60) | 2 | **Parameterized** `stableSortOf(result, this, byKey(selector, descending: true)) && calls(selector) == length` |
| [`KtxIterableSort.sortedWith`](../lib/src/collections/iterable_sort.dart#L16) | R | `stableSortOf(result, this, comparator) && fresh(result)` |
| [`KtxIterableTransform.chunked`](../lib/src/collections/iterable_transform.dart#L160) | 2 | `result == windows(this, width: size, stride: size, partial: true)` |
| [`KtxIterableTransform.chunkedTransform`](../lib/src/collections/iterable_transform.dart#L175) | 2 | `result == windows(this, width: size, stride: size, partial: true).map(transform)` |
| [`KtxIterableTransform.distinctBy`](../lib/src/collections/iterable_transform.dart#L283) | 5 | `result == firstByKey(this, selector)` |
| [`KtxIterableTransform.filterNot`](../lib/src/collections/iterable_transform.dart#L55) | 4 | **AST** `result == [for (final x in this) if (!predicate(x)) x]` |
| [`KtxIterableTransform.ifEmpty`](../lib/src/collections/iterable_transform.dart#L391) | 2 | `result == (isEmpty ? defaultValue() : this)` |
| [`KtxIterableTransform.mapNotNull`](../lib/src/collections/iterable_transform.dart#L20) | 4 | **AST** `result == [for (final x in this) ?transform(x)]` |
| [`KtxIterableTransform.mapNotNullTo`](../lib/src/collections/iterable_transform.dart#L32) | 4 | `result == appendTo(destination, nonNull(map(transform)))` |
| [`KtxIterableTransform.onEach`](../lib/src/collections/iterable_transform.dart#L375) | 4 | `trace(action) == items(this) && result == holdOrCopy(this)` |
| [`KtxIterableTransform.partition`](../lib/src/collections/iterable_transform.dart#L263) | 9 | `result == (matching(this, predicate), rejected(this, predicate))` |
| [`KtxIterableTransform.reduceOrNull`](../lib/src/collections/iterable_transform.dart#L301) | 3 | `result == reduceLeft(this, operation, empty: null)` |
| [`KtxIterableTransform.runningFold`](../lib/src/collections/iterable_transform.dart#L323) | 7 | `result == prefixFolds(this, initial, operation)` |
| [`KtxIterableTransform.runningReduce`](../lib/src/collections/iterable_transform.dart#L354) | 7 | `result == prefixReductions(this, operation, empty: [])` |
| [`KtxIterableTransform.scan`](../lib/src/collections/iterable_transform.dart#L341) | R | `result == prefixFolds(this, initial, operation)` |
| [`KtxIterableTransform.windowed`](../lib/src/collections/iterable_transform.dart#L194) | R | **Parameterized** `result == windows(this, width: size, stride: step, partial: partialWindows)` |
| [`KtxIterableTransform.windowedTransform`](../lib/src/collections/iterable_transform.dart#L226) | 4 | **Parameterized** `result == windows(this, width: size, stride: step, partial: partialWindows).map(transform)` |
| [`KtxIterableTransform.zip`](../lib/src/collections/iterable_transform.dart#L77) | R | `result == pairwise(this, other, pair, length: shorter)` |
| [`KtxIterableTransform.zipWith`](../lib/src/collections/iterable_transform.dart#L89) | 7 | `result == pairwise(this, other, transform, length: shorter)` |
| [`KtxIterableTransform.zipWithNext`](../lib/src/collections/iterable_transform.dart#L116) | 5 | `result == adjacentPairs(this)` |
| [`KtxIterableTransform.zipWithNextTransform`](../lib/src/collections/iterable_transform.dart#L134) | 6 | `result == adjacentPairs(this).mapPairs(transform)` |
| [`KtxIterableWithCollection.count`](../lib/src/collections/with_collection.dart#L14) | R | `result == matches(this, predicate)` |
| [`KtxIterableWithCollection.filterIndexed`](../lib/src/collections/with_collection.dart#L42) | R | `result == selectIndexed(this, predicate)` |
| [`KtxIterableWithCollection.flatMapIndexed`](../lib/src/collections/with_collection.dart#L35) | R | `result == transformIndexed(this, transform, flatten: true)` |
| [`KtxIterableWithCollection.isSortedByDescending`](../lib/src/collections/with_collection.dart#L118) | R | `result == ordered(this, by: selector, descending: true)` |
| [`KtxIterableWithCollection.isSortedWith`](../lib/src/collections/with_collection.dart#L112) | R | `result == ordered(this, order: comparator, descending: false)` |
| [`KtxIterableWithCollection.mapIndexedNotNull`](../lib/src/collections/with_collection.dart#L28) | R | `result == transformIndexed(this, transform, skipNull: true)` |
| [`KtxIterableWithCollection.mapIndexedTo`](../lib/src/collections/with_collection.dart#L20) | R | `result == appendTo(destination, transformIndexed(this, transform))` |
| [`KtxIterableWithCollection.onEachIndexed`](../lib/src/collections/with_collection.dart#L49) | R | `trace(action) == indexed(this) && result == holdOrCopy(this)` |
| [`KtxIterableWithCollection.random`](../lib/src/collections/with_collection.dart#L85) | R | `occurrence(result, this, empty: StateError)` |
| [`KtxIterableWithCollection.randomOrNull`](../lib/src/collections/with_collection.dart#L90) | R | `occurrence(result, this, empty: null)` |
| [`KtxIterableWithCollection.reduceIndexedOrNull`](../lib/src/collections/with_collection.dart#L55) | R | `result == reduceLeftIndexed(this, operation, empty: null)` |
| [`KtxIterableWithCollection.runningFoldIndexed`](../lib/src/collections/with_collection.dart#L62) | R | `result == prefixFoldsIndexed(this, initial, operation)` |
| [`KtxIterableWithCollection.runningReduceIndexed`](../lib/src/collections/with_collection.dart#L78) | R | `result == prefixReductionsIndexed(this, operation, empty: [])` |
| [`KtxIterableWithCollection.scanIndexed`](../lib/src/collections/with_collection.dart#L70) | R | `result == prefixFoldsIndexed(this, initial, operation)` |
| [`KtxIterableWithCollection.sortedByDescending`](../lib/src/collections/with_collection.dart#L103) | R | `stableSortOf(result, this, byKey(selector, descending: true)) && calls(selector) == length` |
| [`KtxIterableWithCollection.sortedWith`](../lib/src/collections/with_collection.dart#L96) | R | `stableSortOf(result, this, comparator) && fresh(result)` |
| [`KtxList.dropLast`](../lib/src/collections/list.dart#L40) | 2 | `result == withoutSuffix(this, count: n)` |
| [`KtxList.dropLastWhile`](../lib/src/collections/list.dart#L62) | 2 | `result == withoutSuffix(this, whileTrue: predicate)` |
| [`KtxList.ifEmpty`](../lib/src/collections/list.dart#L180) | 2 | `result == (isEmpty ? defaultValue() : this)` |
| [`KtxList.lastIndex`](../lib/src/collections/list.dart#L13) | 1 | `result == length - 1` |
| [`KtxList.onEach`](../lib/src/collections/list.dart#L150) | 4 | `trace(action) == items(this) && identical(result, this)` |
| [`KtxList.onEachIndexed`](../lib/src/collections/list.dart#L165) | 4 | `trace(action) == indexed(this) && identical(result, this)` |
| [`KtxList.removeAll`](../lib/src/collections/list.dart#L76) | 5 | `this == nonMembers(old(this), elements) && result == (length != old(length))` |
| [`KtxList.removeFirstOrNull`](../lib/src/collections/list.dart#L112) | 2 | `popFront(old(this), this, result, empty: null)` |
| [`KtxList.removeLastOrNull`](../lib/src/collections/list.dart#L124) | 2 | `popBack(old(this), this, result, empty: null)` |
| [`KtxList.retainAll`](../lib/src/collections/list.dart#L94) | 5 | `this == members(old(this), elements) && result == (length != old(length))` |
| [`KtxList.sortWith`](../lib/src/collections/list.dart#L139) | R | `stableSortOf(this, old(this), comparator)` |
| [`KtxList.takeLast`](../lib/src/collections/list.dart#L26) | 3 | `result == suffix(this, count: n)` |
| [`KtxList.takeLastWhile`](../lib/src/collections/list.dart#L50) | 3 | `result == suffix(this, whileTrue: predicate)` |
| [`KtxListSearch.binarySearch`](../lib/src/collections/list.dart#L268) | 1 | `matchOrInsertion(result, this, byValue(comparator, element), fromIndex, toIndex)` |
| [`KtxListSearch.binarySearchBy`](../lib/src/collections/list.dart#L305) | 1 | `matchOrInsertion(result, this, byKey(selector, key), fromIndex, toIndex)` |
| [`KtxListSlice.slice`](../lib/src/collections/list.dart#L208) | R | `result == gather(this, indices, invalid: RangeError)` |
| [`KtxListSort.sortBy`](../lib/src/collections/list.dart#L229) | 2 | **Parameterized** `stableSortOf(this, old(this), byKey(selector, descending: false)) && calls(selector) == length` |
| [`KtxListSort.sortByDescending`](../lib/src/collections/list.dart#L245) | 2 | **Parameterized** `stableSortOf(this, old(this), byKey(selector, descending: true)) && calls(selector) == length` |
| [`KtxListWithCollection.sortByDescending`](../lib/src/collections/with_collection.dart#L128) | R | `stableSortOf(this, old(this), byKey(selector, descending: true)) && calls(selector) == length` |
| [`KtxMap.filter`](../lib/src/collections/map.dart#L107) | 5 | **AST** `result == { for (final MapEntry(:key, :value) in entries) if (predicate(key, value)) key: value}` |
| [`KtxMap.filterKeys`](../lib/src/collections/map.dart#L135) | 5 | **AST** `result == { for (final MapEntry(:key, :value) in entries) if (predicate(key)) key: value}` |
| [`KtxMap.filterNot`](../lib/src/collections/map.dart#L121) | 5 | **AST** `result == { for (final MapEntry(:key, :value) in entries) if (!predicate(key, value)) key: value}` |
| [`KtxMap.filterValues`](../lib/src/collections/map.dart#L149) | 5 | **AST** `result == { for (final MapEntry(:key, :value) in entries) if (predicate(value)) key: value}` |
| [`KtxMap.flatMap`](../lib/src/collections/map.dart#L67) | 4 | **AST** `result == [ for (final MapEntry(:key, :value) in entries) ...transform(key, value)]` |
| [`KtxMap.getOrElseIfMissing`](../lib/src/collections/map.dart#L186) | 2 | `result == lookup(this, key, missing: defaultValue())` |
| [`KtxMap.getValue`](../lib/src/collections/map.dart#L166) | 2 | `result == lookup(this, key, missing: StateError)` |
| [`KtxMap.ifEmpty`](../lib/src/collections/map.dart#L238) | 2 | `result == (isEmpty ? defaultValue() : this)` |
| [`KtxMap.mapKeys`](../lib/src/collections/map.dart#L81) | 5 | **AST** `result == { for (final MapEntry(:key, :value) in entries) transform(key, value): value}` |
| [`KtxMap.mapNotNull`](../lib/src/collections/map.dart#L54) | 4 | **AST** `result == [ for (final MapEntry(:key, :value) in entries) ?transform(key, value)]` |
| [`KtxMap.mapToList`](../lib/src/collections/map.dart#L18) | 4 | `result == entries.map(onEntry(transform))` |
| [`KtxMap.mapToListTo`](../lib/src/collections/map.dart#L33) | 4 | `result == appendTo(destination, entries.map(onEntry(transform)))` |
| [`KtxMap.mapValues`](../lib/src/collections/map.dart#L94) | 5 | **AST** `result == { for (final MapEntry(:key, :value) in entries) key: transform(key, value)}` |
| [`KtxMap.onEach`](../lib/src/collections/map.dart#L211) | 4 | `trace(action) == pairs(entries) && identical(result, this)` |
| [`KtxMap.onEachIndexed`](../lib/src/collections/map.dart#L225) | 5 | `trace(action) == indexedPairs(entries) && identical(result, this)` |
| [`KtxMap.toList`](../lib/src/collections/map.dart#L198) | 4 | **AST** `result == [ for (final MapEntry(:key, :value) in entries) (key, value)]` |
| [`KtxMapAggregate.all`](../lib/src/collections/map_aggregate.dart#L27) | 1 | **Parameterized** `result == entries.every(onEntry(predicate))` |
| [`KtxMapAggregate.any`](../lib/src/collections/map_aggregate.dart#L15) | 1 | **Parameterized** `result == entries.any(onEntry(predicate))` |
| [`KtxMapAggregate.count`](../lib/src/collections/map_aggregate.dart#L49) | 2 | `result == matchingEntries(this, predicate)` |
| [`KtxMapAggregate.firstNotNullOf`](../lib/src/collections/map_aggregate.dart#L68) | 1 | `result == firstNonNull(entries, onEntry(transform), missing: StateError)` |
| [`KtxMapAggregate.firstNotNullOfOrNull`](../lib/src/collections/map_aggregate.dart#L81) | 1 | `result == firstNonNull(entries, onEntry(transform), missing: null)` |
| [`KtxMapAggregate.maxBy`](../lib/src/collections/map_aggregate.dart#L94) | 1 | `result == firstBest(entries, largest: true, by: onEntry(selector), empty: StateError)` |
| [`KtxMapAggregate.maxByOrNull`](../lib/src/collections/map_aggregate.dart#L107) | 1 | `result == firstBest(entries, largest: true, by: onEntry(selector), empty: null)` |
| [`KtxMapAggregate.maxOf`](../lib/src/collections/map_aggregate.dart#L148) | 1 | `result == firstBest(entries, largest: true, project: onEntry(selector), empty: StateError)` |
| [`KtxMapAggregate.maxOfOrNull`](../lib/src/collections/map_aggregate.dart#L160) | 1 | `result == firstBest(entries, largest: true, project: onEntry(selector), empty: null)` |
| [`KtxMapAggregate.maxOfWith`](../lib/src/collections/map_aggregate.dart#L200) | 1 | `result == firstBest(entries, largest: true, project: onEntry(selector), order: comparator, empty: StateError)` |
| [`KtxMapAggregate.maxOfWithOrNull`](../lib/src/collections/map_aggregate.dart#L215) | 1 | `result == firstBest(entries, largest: true, project: onEntry(selector), order: comparator, empty: null)` |
| [`KtxMapAggregate.maxWith`](../lib/src/collections/map_aggregate.dart#L261) | 1 | `result == firstBest(entries, largest: true, order: comparator, empty: StateError)` |
| [`KtxMapAggregate.maxWithOrNull`](../lib/src/collections/map_aggregate.dart#L273) | 1 | `result == firstBest(entries, largest: true, order: comparator, empty: null)` |
| [`KtxMapAggregate.minBy`](../lib/src/collections/map_aggregate.dart#L121) | 1 | `result == firstBest(entries, largest: false, by: onEntry(selector), empty: StateError)` |
| [`KtxMapAggregate.minByOrNull`](../lib/src/collections/map_aggregate.dart#L134) | 1 | `result == firstBest(entries, largest: false, by: onEntry(selector), empty: null)` |
| [`KtxMapAggregate.minOf`](../lib/src/collections/map_aggregate.dart#L174) | 1 | `result == firstBest(entries, largest: false, project: onEntry(selector), empty: StateError)` |
| [`KtxMapAggregate.minOfOrNull`](../lib/src/collections/map_aggregate.dart#L186) | 1 | `result == firstBest(entries, largest: false, project: onEntry(selector), empty: null)` |
| [`KtxMapAggregate.minOfWith`](../lib/src/collections/map_aggregate.dart#L230) | 1 | `result == firstBest(entries, largest: false, project: onEntry(selector), order: comparator, empty: StateError)` |
| [`KtxMapAggregate.minOfWithOrNull`](../lib/src/collections/map_aggregate.dart#L245) | 1 | `result == firstBest(entries, largest: false, project: onEntry(selector), order: comparator, empty: null)` |
| [`KtxMapAggregate.minWith`](../lib/src/collections/map_aggregate.dart#L287) | 1 | `result == firstBest(entries, largest: false, order: comparator, empty: StateError)` |
| [`KtxMapAggregate.minWithOrNull`](../lib/src/collections/map_aggregate.dart#L299) | 1 | `result == firstBest(entries, largest: false, order: comparator, empty: null)` |
| [`KtxMapAggregate.none`](../lib/src/collections/map_aggregate.dart#L38) | 1 | `result == (matchingEntries(this, predicate) == 0)` |
| [`KtxNullableIterable.isNullOrEmpty`](../lib/src/collections/iterable_transform.dart#L809) | 1 | `result == (this == null \|\| isEmpty)` |
| [`KtxNullableIterable.orEmpty`](../lib/src/collections/iterable_transform.dart#L799) | 1 | `result == (this ?? emptyIterable())` |
| [`KtxNullableList.orEmpty`](../lib/src/collections/list.dart#L369) | 1 | `result == (this ?? emptyList())` |
| [`KtxNullableMap.isNullOrEmpty`](../lib/src/collections/map.dart#L262) | 1 | `result == (this == null \|\| isEmpty)` |
| [`KtxNullableMap.orEmpty`](../lib/src/collections/map.dart#L252) | 1 | `result == (this ?? emptyMap())` |
| [`KtxNullableSet.orEmpty`](../lib/src/collections/iterable_transform.dart#L822) | 1 | `result == (this ?? emptySet())` |
| [`KtxNullableString.isNullOrBlank`](../lib/src/strings.dart#L622) | 1 | `result == (this == null \|\| isBlank())` |
| [`KtxNullableString.isNullOrEmpty`](../lib/src/strings.dart#L611) | 1 | `result == (this == null \|\| isEmpty)` |
| [`KtxNullableString.orEmpty`](../lib/src/strings.dart#L600) | 1 | `result == (this ?? "")` |
| [`KtxNumIterable.average`](../lib/src/collections/iterable_aggregate.dart#L567) | 4 | `result == meanLeft(this, empty: double.nan)` |
| [`KtxNumIterable.sum`](../lib/src/collections/iterable_aggregate.dart#L548) | 5 | `result == sumLeft(this, zero: typedZero)` |
| [`KtxPair.first`](../lib/src/tuples.dart#L31) | R | **Parameterized** `result == this.$1` |
| [`KtxPair.second`](../lib/src/tuples.dart#L40) | R | **Parameterized** `result == this.$2` |
| [`KtxPairToList.toList`](../lib/src/tuples.dart#L82) | R | `result == [$1, $2]` |
| [`KtxScope.also`](../lib/src/standard.dart#L20) | R | `calls(block) == 1 && result == this` |
| [`KtxScope.let`](../lib/src/standard.dart#L10) | R | `calls(block) == 1 && result == block(this)` |
| [`KtxScope.takeIf`](../lib/src/standard.dart#L33) | 1 | **Parameterized** `result == (predicate(this) ? this : null)` |
| [`KtxScope.takeUnless`](../lib/src/standard.dart#L44) | 1 | **Parameterized** `result == (predicate(this) ? null : this)` |
| [`KtxSet.ifEmpty`](../lib/src/collections/iterable_transform.dart#L715) | 2 | `result == (isEmpty ? defaultValue() : this)` |
| [`KtxSet.onEach`](../lib/src/collections/iterable_transform.dart#L686) | 4 | `trace(action) == items(this) && identical(result, this)` |
| [`KtxSet.onEachIndexed`](../lib/src/collections/iterable_transform.dart#L700) | 4 | `trace(action) == indexed(this) && identical(result, this)` |
| [`KtxString.chunked`](../lib/src/strings.dart#L291) | 2 | `result == windows(this, width: size, stride: size, partial: true)` |
| [`KtxString.chunkedTransform`](../lib/src/strings.dart#L304) | 2 | `result == windows(this, width: size, stride: size, partial: true).map(transform)` |
| [`KtxString.commonPrefixWith`](../lib/src/strings.dart#L380) | 6 | `result == commonPrefix(this, other, boundary: codePoint)` |
| [`KtxString.commonSuffixWith`](../lib/src/strings.dart#L397) | 7 | `result == commonSuffix(this, other, boundary: codePoint)` |
| [`KtxString.drop`](../lib/src/strings.dart#L251) | 2 | `result == dropUnits(this, n, fromEnd: false)` |
| [`KtxString.dropLast`](../lib/src/strings.dart#L277) | 1 | `result == dropUnits(this, n, fromEnd: true)` |
| [`KtxString.ifBlank`](../lib/src/strings.dart#L488) | 1 | `result == (isBlank() ? defaultValue() : this)` |
| [`KtxString.ifEmpty`](../lib/src/strings.dart#L498) | 1 | `result == (isEmpty ? defaultValue() : this)` |
| [`KtxString.isBlank`](../lib/src/strings.dart#L460) | 2 | `result == trim().isEmpty` |
| [`KtxString.isNotBlank`](../lib/src/strings.dart#L478) | 1 | `result == !isBlank()` |
| [`KtxString.lines`](../lib/src/strings.dart#L371) | 2 | `result == splitLines(this, keepEmpty: true)` |
| [`KtxString.prependIndent`](../lib/src/strings.dart#L568) | 4 | `result == indentLines(this, indent, padBlank: true)` |
| [`KtxString.removePrefix`](../lib/src/strings.dart#L189) | 1 | `result == stripOne(this, prefix: prefix)` |
| [`KtxString.removeSuffix`](../lib/src/strings.dart#L201) | 1 | `result == stripOne(this, suffix: suffix)` |
| [`KtxString.removeSurrounding`](../lib/src/strings.dart#L217) | 2 | `result == stripDisjoint(this, prefix, suffix ?? prefix)` |
| [`KtxString.replaceAfter`](../lib/src/strings.dart#L126) | 4 | **Parameterized** `result == replaceSide(this, delimiter, replacement, side: after, occurrence: first, missing: missingDelimiterValue ?? this)` |
| [`KtxString.replaceAfterLast`](../lib/src/strings.dart#L170) | 4 | **Parameterized** `result == replaceSide(this, delimiter, replacement, side: after, occurrence: last, missing: missingDelimiterValue ?? this)` |
| [`KtxString.replaceBefore`](../lib/src/strings.dart#L104) | 4 | **Parameterized** `result == replaceSide(this, delimiter, replacement, side: before, occurrence: first, missing: missingDelimiterValue ?? this)` |
| [`KtxString.replaceBeforeLast`](../lib/src/strings.dart#L148) | 4 | **Parameterized** `result == replaceSide(this, delimiter, replacement, side: before, occurrence: last, missing: missingDelimiterValue ?? this)` |
| [`KtxString.replaceFirstChar`](../lib/src/strings.dart#L420) | 2 | `result == mapFirstCodePoint(this, transform)` |
| [`KtxString.reversed`](../lib/src/strings.dart#L437) | 5 | `result == reverseCodePoints(this)` |
| [`KtxString.substringAfter`](../lib/src/strings.dart#L44) | 3 | **Parameterized** `result == extractSide(this, delimiter, side: after, occurrence: first, missing: missingDelimiterValue ?? this)` |
| [`KtxString.substringAfterLast`](../lib/src/strings.dart#L83) | 3 | **Parameterized** `result == extractSide(this, delimiter, side: after, occurrence: last, missing: missingDelimiterValue ?? this)` |
| [`KtxString.substringBefore`](../lib/src/strings.dart#L25) | 3 | **Parameterized** `result == extractSide(this, delimiter, side: before, occurrence: first, missing: missingDelimiterValue ?? this)` |
| [`KtxString.substringBeforeLast`](../lib/src/strings.dart#L62) | 3 | **Parameterized** `result == extractSide(this, delimiter, side: before, occurrence: last, missing: missingDelimiterValue ?? this)` |
| [`KtxString.take`](../lib/src/strings.dart#L238) | 1 | `result == keepUnits(this, n, fromEnd: false)` |
| [`KtxString.takeLast`](../lib/src/strings.dart#L264) | 2 | `result == keepUnits(this, n, fromEnd: true)` |
| [`KtxString.trimIndent`](../lib/src/strings.dart#L516) | 2 | `result == dedent(this, by: minimumNonBlankIndent)` |
| [`KtxString.trimMargin`](../lib/src/strings.dart#L541) | 1 | `result == stripMargins(this, marginPrefix, rejectBlank: true)` |
| [`KtxString.windowed`](../lib/src/strings.dart#L322) | R | **Parameterized** `result == windows(this, width: size, stride: step, partial: partialWindows)` |
| [`KtxString.windowedTransform`](../lib/src/strings.dart#L346) | 4 | **Parameterized** `result == windows(this, width: size, stride: step, partial: partialWindows).map(transform)` |
| [`KtxTo.to`](../lib/src/tuples.dart#L108) | R | `result == (this, that)` |
| [`KtxTriple.first`](../lib/src/tuples.dart#L52) | R | **Parameterized** `result == this.$1` |
| [`KtxTriple.second`](../lib/src/tuples.dart#L61) | R | **Parameterized** `result == this.$2` |
| [`KtxTriple.third`](../lib/src/tuples.dart#L70) | R | **Parameterized** `result == this.$3` |
| [`KtxTripleToList.toList`](../lib/src/tuples.dart#L94) | R | `result == [$1, $2, $3]` |
| [`buildList`](../lib/src/collections/builders.dart#L20) | R | `result == frozenSnapshot(emptyList(), builderAction)` |
| [`buildMap`](../lib/src/collections/builders.dart#L63) | R | `result == frozenSnapshot(emptyMap(), builderAction)` |
| [`buildSet`](../lib/src/collections/builders.dart#L41) | R | `result == frozenSnapshot(emptySet(), builderAction)` |
| [`buildString`](../lib/src/strings.dart#L639) | 1 | `result == bufferSnapshot(builderAction) && calls(builderAction) == 1` |
| [`compareBy`](../lib/src/comparisons.dart#L69) | R | `result(a, b) == lexicographic(a, b, [selector, second, third, fourth, fifth])` |
| [`compareByDescending`](../lib/src/comparisons.dart#L109) | R | `result(a, b) == keyOrder(selector, compareValues)(b, a)` |
| [`compareByWith`](../lib/src/comparisons.dart#L94) | R | `result(a, b) == keyOrder(selector, comparator)(a, b)` |
| [`compareValues`](../lib/src/comparisons.dart#L11) | 2 | `result == compareNullable(a, b, nullsLast: false)` |
| [`compareValuesBy`](../lib/src/comparisons.dart#L29) | 4 | `result == lexicographic(a, b, [selector, second, third, fourth, fifth])` |
| [`naturalOrder`](../lib/src/comparisons.dart#L121) | R | `result(a, b) == a.compareTo(b)` |
| [`nullsFirst`](../lib/src/comparisons.dart#L146) | 2 | `result(a, b) == compareNullable(a, b, nullsLast: false, order: comparator)` |
| [`nullsLast`](../lib/src/comparisons.dart#L169) | 2 | `result(a, b) == compareNullable(a, b, nullsLast: true, order: comparator)` |
| [`repeat`](../lib/src/standard.dart#L59) | 2 | `trace(action) == range(0, max(0, times))` |
| [`reverseOrder`](../lib/src/comparisons.dart#L131) | R | `result(a, b) == b.compareTo(a)` |

## Internal declarations

| Source | SMT | Inline Pur law |
| --- | ---: | --- |
| [`Grouping._source`](../lib/src/collections/grouping.dart#L25) | 1 | `identical(result, initial(_source))` |
| [`KtxList._endOfPrefix`](../lib/src/collections/list.dart#L186) | 4 | `result == length - matchingSuffix(this, predicate).length` |
| [`KtxListSearch._binarySearch`](../lib/src/collections/list.dart#L318) | 10 | **Parameterized** `matchOrInsertion(result, this, comparison, fromIndex, toIndex)` |
| [`KtxString._splitsPair`](../lib/src/strings.dart#L583) | 2 | `result == splitsSurrogatePair(this, index)` |
| [`ListWindow.[]`](../lib/src/collections/internal.dart#L109) | 2 | `result == rangeItem(_source, _start, length, index, invalid: IndexError)` |
| [`ListWindow._source`](../lib/src/collections/internal.dart#L99) | 1 | `identical(result, initial(_source))` |
| [`ListWindow._start`](../lib/src/collections/internal.dart#L102) | 1 | `identical(result, initial(_start))` |
| [`ListWindow.fold`](../lib/src/collections/internal.dart#L118) | 4 | `result == foldLeft(this, initialValue, combine)` |
| [`ListWindow.length`](../lib/src/collections/internal.dart#L105) | 1 | `identical(result, initial(length))` |
| [`ListWindow.new`](../lib/src/collections/internal.dart#L94) | 2 | `readOnlyRange(_source, _start, end) && length == end - _start` |
| [`QueueWindow._buffer`](../lib/src/collections/internal.dart#L140) | 1 | `identical(result, initial(_buffer))` |
| [`QueueWindow.iterator`](../lib/src/collections/internal.dart#L143) | 1 | `sameOrder(result, _buffer)` |
| [`QueueWindow.new`](../lib/src/collections/internal.dart#L137) | R | `readOnlyView(_buffer)` |
| [`UseResult._`](../lib/src/meta.dart#L18) | R | `constantInstance(UseResult, fields: 0)` |
| [`_forEntry`](../lib/src/collections/map_aggregate.dart#L308) | R | `result(entry) == callback(entry.key, entry.value)` |
| [`_indicesOf`](../lib/src/collections/internal.dart#L372) | 1 | `result == range(0, list.length)` |
| [`_joinLines`](../lib/src/strings.dart#L652) | 5 | `result == joinLF(trimBlankEdges(lines).map(change))` |
| [`_lineEnd`](../lib/src/strings.dart#L646) | 1 | `delimiters(_lineEnd, crlf, cr, lf)` |
| [`_reduceIndexed`](../lib/src/collections/iterable_transform.dart#L829) | 3 | `result == reduceLeftIndexed(remaining(iterator), operation)` |
| [`_runLength`](../lib/src/collections/internal.dart#L264) | 1 | `powerOfTwo(_runLength) && _runLength > 0` |
| [`asHeld`](../lib/src/collections/internal.dart#L25) | 2 | `result == holdOrCopy(iterable)` |
| [`asList`](../lib/src/collections/internal.dart#L18) | 1 | `result == reuseListOrCopy(iterable)` |
| [`bestBy`](../lib/src/collections/internal.dart#L400) | 4 | `result == firstBest(remaining(iterator), largest: largest, withKey: selector)` |
| [`bestOf`](../lib/src/collections/internal.dart#L383) | 3 | `result == firstBest(remaining(iterator), largest: largest)` |
| [`bestWith`](../lib/src/collections/internal.dart#L423) | 3 | `result == firstBest(remaining(iterator), largest: largest, order: comparator)` |
| [`bufferedWindows`](../lib/src/collections/internal.dart#L151) | 11 | `result == windows(source, width: size, stride: step, partial: partial).map(transform)` |
| [`checkWindowSize`](../lib/src/collections/internal.dart#L43) | 1 | `succeeds == (size > 0 && step > 0)` |
| [`copyOf`](../lib/src/collections/internal.dart#L221) | 5 | `fresh(result) && sameOrder(result, iterable)` |
| [`countWithin`](../lib/src/collections/internal.dart#L35) | 2 | `result == checkedCount(n, upper: length)` |
| [`defaultRandom`](../lib/src/collections/internal.dart#L8) | R | `sharedInstance(defaultRandom)` |
| [`elementsAt`](../lib/src/collections/internal.dart#L229) | 6 | `result == gather(source, indices, invalid: RangeError)` |
| [`isOrdered`](../lib/src/collections/internal.dart#L442) | 2 | `result == ordered(values, comparator)` |
| [`noElement`](../lib/src/collections/internal.dart#L13) | R | `result is StateError` |
| [`push`](../lib/src/collections/internal.dart#L237) | 5 | `list == append(old(list), element)` |
| [`put`](../lib/src/collections/internal.dart#L251) | 5 | `map == write(old(map), key, value, preserveKeyOrder: true)` |
| [`stableSort`](../lib/src/collections/internal.dart#L278) | 31 | `stableSortOf(list, old(list), comparator)` |
| [`stableSortBy`](../lib/src/collections/internal.dart#L342) | 4 | **Parameterized** `stableSortOf(list, old(list), byKey(selector, descending: descending)) && calls(selector) == list.length` |
| [`storesRecords`](../lib/src/collections/internal.dart#L212) | 1 | `result == needsRecordStorage(T)` |
| [`useResult`](../lib/src/meta.dart#L13) | R | `identical(useResult, const UseResult._())` |
| [`windowsOf`](../lib/src/collections/internal.dart#L59) | 10 | `result == intervals(length, size, step, partial).map(window)` |
