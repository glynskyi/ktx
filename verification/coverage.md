# KTX 2.2.2 contract inventory

See [how verification works](../doc/verification.md) for assumptions and limits.

Numbers count model obligations per solver. R means reduction to primitives or a checked callee. The translation from Dart to the model is trusted in both cases.

AST marks the 15 implementations translated by the shared collection translator. Other rows use dedicated rules.

## Public API

| Source | SMT | Contract in the model |
| --- | ---: | --- |
| [`Grouping.aggregate`](../lib/src/collections/grouping.dart#L39) | 6 | Fold independently at each key, first exactly once even after a null result. |
| [`Grouping.eachCount`](../lib/src/collections/grouping.dart#L91) | 6 | For every present key store its occurrence count. |
| [`Grouping.fold`](../lib/src/collections/grouping.dart#L63) | 5 | Per-key left fold from initialValue. |
| [`Grouping.keyOf`](../lib/src/collections/grouping.dart#L23) | 1 | Preserve the constructor argument across reads. |
| [`Grouping.new`](../lib/src/collections/grouping.dart#L15) | R | Capture both arguments in order without consuming the iterable. |
| [`Grouping.reduce`](../lib/src/collections/grouping.dart#L77) | 5 | Per-key left reduction seeded by the first value. |
| [`KtxComparableIterable.isSorted`](../lib/src/collections/iterable_sort.dart#L154) | 1 | No adjacent inversion under the selected ascending order. |
| [`KtxComparableIterable.isSortedDescending`](../lib/src/collections/iterable_sort.dart#L165) | 1 | No adjacent inversion under the selected descending order. |
| [`KtxComparableIterable.max`](../lib/src/collections/iterable_sort.dart#L174) | 1 | First maximum element, StateError on empty. |
| [`KtxComparableIterable.maxOrNull`](../lib/src/collections/iterable_sort.dart#L185) | 1 | First maximum element, null on empty. |
| [`KtxComparableIterable.min`](../lib/src/collections/iterable_sort.dart#L197) | 1 | First minimum element, StateError on empty. |
| [`KtxComparableIterable.minOrNull`](../lib/src/collections/iterable_sort.dart#L208) | 1 | First minimum element, null on empty. |
| [`KtxComparableIterable.sorted`](../lib/src/collections/iterable_sort.dart#L134) | R | Stable custom or natural order on a copy. |
| [`KtxComparableIterable.sortedDescending`](../lib/src/collections/iterable_sort.dart#L143) | R | Stable reverse order on a copy. |
| [`KtxComparableList.sortDescending`](../lib/src/collections/list.dart#L306) | R | Stable reverse order in place. |
| [`KtxComparator.reversed`](../lib/src/comparisons.dart#L229) | R | Exchange arguments of the underlying comparison. |
| [`KtxComparator.thenBy`](../lib/src/comparisons.dart#L169) | 1 | On ties use forward key comparison. |
| [`KtxComparator.thenByDescending`](../lib/src/comparisons.dart#L186) | 1 | On ties use reverse key comparison. |
| [`KtxComparator.thenComparator`](../lib/src/comparisons.dart#L203) | 1 | On ties use forward element comparison. |
| [`KtxComparator.thenDescending`](../lib/src/comparisons.dart#L217) | 1 | On ties use reverse element comparison. |
| [`KtxIterableAggregate.allDistinct`](../lib/src/collections/iterable_aggregate.dart#L404) | 1 | No key occurs twice. |
| [`KtxIterableAggregate.allDistinctBy`](../lib/src/collections/iterable_aggregate.dart#L421) | 4 | allDistinct on exactly the projected keys. |
| [`KtxIterableAggregate.allEqual`](../lib/src/collections/iterable_aggregate.dart#L433) | 1 | Empty or every value equals the first. |
| [`KtxIterableAggregate.allEqualBy`](../lib/src/collections/iterable_aggregate.dart#L451) | 4 | allEqual on exactly the projected keys. |
| [`KtxIterableAggregate.containsAll`](../lib/src/collections/iterable_aggregate.dart#L154) | 4 | Every requested key belongs to the receiver, using the receiver’s equality. |
| [`KtxIterableAggregate.find`](../lib/src/collections/iterable_aggregate.dart#L57) | 2 | First matching element or null. |
| [`KtxIterableAggregate.findLast`](../lib/src/collections/iterable_aggregate.dart#L70) | 6 | Last matching element or null. |
| [`KtxIterableAggregate.firstNotNullOf`](../lib/src/collections/iterable_aggregate.dart#L93) | 1 | Return that first non-null result or throw StateError. |
| [`KtxIterableAggregate.firstNotNullOfOrNull`](../lib/src/collections/iterable_aggregate.dart#L103) | 1 | First non-null transform result, otherwise null. |
| [`KtxIterableAggregate.indexOfFirst`](../lib/src/collections/iterable_aggregate.dart#L116) | 3 | First matching index or -1. |
| [`KtxIterableAggregate.indexOfLast`](../lib/src/collections/iterable_aggregate.dart#L131) | 7 | Last matching index or -1. |
| [`KtxIterableAggregate.maxBy`](../lib/src/collections/iterable_aggregate.dart#L180) | 1 | First maximum element, StateError on empty. |
| [`KtxIterableAggregate.maxByOrNull`](../lib/src/collections/iterable_aggregate.dart#L194) | 1 | First maximum element, null on empty. |
| [`KtxIterableAggregate.maxOf`](../lib/src/collections/iterable_aggregate.dart#L236) | 1 | First maximum projected key, StateError on empty. |
| [`KtxIterableAggregate.maxOfOrNull`](../lib/src/collections/iterable_aggregate.dart#L250) | 1 | First maximum projected key, null on empty. |
| [`KtxIterableAggregate.maxOfWith`](../lib/src/collections/iterable_aggregate.dart#L292) | 1 | First maximum projected key, StateError on empty. |
| [`KtxIterableAggregate.maxOfWithOrNull`](../lib/src/collections/iterable_aggregate.dart#L307) | 1 | First maximum projected key, null on empty. |
| [`KtxIterableAggregate.maxWith`](../lib/src/collections/iterable_aggregate.dart#L350) | 1 | First maximum element, StateError on empty. |
| [`KtxIterableAggregate.maxWithOrNull`](../lib/src/collections/iterable_aggregate.dart#L362) | 1 | First maximum element, null on empty. |
| [`KtxIterableAggregate.minBy`](../lib/src/collections/iterable_aggregate.dart#L208) | 1 | First minimum element, StateError on empty. |
| [`KtxIterableAggregate.minByOrNull`](../lib/src/collections/iterable_aggregate.dart#L222) | 1 | First minimum element, null on empty. |
| [`KtxIterableAggregate.minOf`](../lib/src/collections/iterable_aggregate.dart#L264) | 1 | First minimum projected key, StateError on empty. |
| [`KtxIterableAggregate.minOfOrNull`](../lib/src/collections/iterable_aggregate.dart#L278) | 1 | First minimum projected key, null on empty. |
| [`KtxIterableAggregate.minOfWith`](../lib/src/collections/iterable_aggregate.dart#L321) | 1 | First minimum projected key, StateError on empty. |
| [`KtxIterableAggregate.minOfWithOrNull`](../lib/src/collections/iterable_aggregate.dart#L336) | 1 | First minimum projected key, null on empty. |
| [`KtxIterableAggregate.minWith`](../lib/src/collections/iterable_aggregate.dart#L376) | 1 | First minimum element, StateError on empty. |
| [`KtxIterableAggregate.minWithOrNull`](../lib/src/collections/iterable_aggregate.dart#L388) | 1 | First minimum element, null on empty. |
| [`KtxIterableAggregate.sumOf`](../lib/src/collections/iterable_aggregate.dart#L43) | 4 | Dart left-add fold from typed zero. Mathematical integer sum when every partial result fits. |
| [`KtxIterableAssociate.associate`](../lib/src/collections/iterable_associate.dart#L16) | 5 | Map transformed pairs, retaining the last value for each key. |
| [`KtxIterableAssociate.associateBy`](../lib/src/collections/iterable_associate.dart#L30) | 5 | **AST** Keep the last element per key in first-key order. |
| [`KtxIterableAssociate.associateByTo`](../lib/src/collections/iterable_associate.dart#L45) | 5 | Keep the last element per key in first-key order. Reuse the destination. |
| [`KtxIterableAssociate.associateWith`](../lib/src/collections/iterable_associate.dart#L61) | 5 | **AST** Element keys with the last projected value. |
| [`KtxIterableAssociate.groupBy`](../lib/src/collections/iterable_associate.dart#L74) | 5 | Append each element in iteration order to its key bucket. |
| [`KtxIterableAssociate.groupByTo`](../lib/src/collections/iterable_associate.dart#L88) | 9 | Append each element in iteration order to its key bucket. Reuse the destination. |
| [`KtxIterableAssociate.groupingBy`](../lib/src/collections/iterable_associate.dart#L104) | R | Bind source and key selector without iteration. |
| [`KtxIterableCount.count`](../lib/src/collections/iterable_aggregate.dart#L11) | 3 | Number of matches, or cardinality for an omitted predicate. |
| [`KtxIterableCount.none`](../lib/src/collections/iterable_aggregate.dart#L26) | 1 | True iff the number of matches is zero. |
| [`KtxIterableIndexed.filterIndexed`](../lib/src/collections/iterable_transform.dart#L355) | 5 | Keep the ordered subsequence matching the zero-based predicate. |
| [`KtxIterableIndexed.flatMapIndexed`](../lib/src/collections/iterable_transform.dart#L343) | 5 | Emit all items of transform(index, element) results in order. |
| [`KtxIterableIndexed.foldIndexed`](../lib/src/collections/iterable_transform.dart#L404) | 2 | Left fold returning the final accumulator with zero-based indices. |
| [`KtxIterableIndexed.forEachIndexed`](../lib/src/collections/iterable_transform.dart#L370) | 4 | One ordered callback per element. |
| [`KtxIterableIndexed.mapIndexed`](../lib/src/collections/iterable_transform.dart#L292) | 9 | Emit transform(index, element) results in order. |
| [`KtxIterableIndexed.mapIndexedNotNull`](../lib/src/collections/iterable_transform.dart#L330) | 5 | Emit non-null transform(index, element) results in order. |
| [`KtxIterableIndexed.mapIndexedTo`](../lib/src/collections/iterable_transform.dart#L313) | 5 | Append transform(index, element) results in order. |
| [`KtxIterableIndexed.onEachIndexed`](../lib/src/collections/iterable_transform.dart#L386) | 4 | One ordered callback per element, returning the held sequence. |
| [`KtxIterableIndexed.reduceIndexed`](../lib/src/collections/iterable_transform.dart#L422) | 1 | One pass. On empty throw StateError, otherwise reduce from index one. |
| [`KtxIterableIndexed.reduceIndexedOrNull`](../lib/src/collections/iterable_transform.dart#L436) | 1 | One pass. On empty return null, otherwise reduce from index one. |
| [`KtxIterableIndexed.runningFoldIndexed`](../lib/src/collections/iterable_transform.dart#L453) | 7 | Left fold emitting the seed and every prefix with zero-based indices. |
| [`KtxIterableIndexed.runningReduceIndexed`](../lib/src/collections/iterable_transform.dart#L484) | 7 | Left reduction seeded with element zero, first callback index one. Empty returns []. |
| [`KtxIterableIndexed.scanIndexed`](../lib/src/collections/iterable_transform.dart#L471) | R | Same prefix values and seed as runningFoldIndexed. |
| [`KtxIterableOfEntries.toMap`](../lib/src/collections/iterable_transform.dart#L626) | 5 | Entry iteration with last value per key, by Map.fromEntries. |
| [`KtxIterableOfIterables.flatten`](../lib/src/collections/iterable_transform.dart#L577) | 4 | **AST** Concatenation in outer and inner iteration order. |
| [`KtxIterableOfPairs.toMap`](../lib/src/collections/iterable_transform.dart#L613) | 5 | **AST** Last value and first insertion order for each pair key. |
| [`KtxIterableOfPairs.unzip`](../lib/src/collections/iterable_transform.dart#L591) | 8 | Both projections have the input length and preserve order. |
| [`KtxIterableRandom.random`](../lib/src/collections/iterable_transform.dart#L513) | 1 | Choose an input occurrence, StateError on empty. No distribution claim. |
| [`KtxIterableRandom.randomOrNull`](../lib/src/collections/iterable_transform.dart#L524) | 1 | Choose an input occurrence, null on empty. No distribution claim. |
| [`KtxIterableRandom.shuffled`](../lib/src/collections/iterable_transform.dart#L504) | 1 | Fresh copy, same multiplicities under the SDK shuffle contract. |
| [`KtxIterableSort.isSortedBy`](../lib/src/collections/iterable_sort.dart#L92) | 1 | No adjacent inversion under the selected ascending order. |
| [`KtxIterableSort.isSortedByDescending`](../lib/src/collections/iterable_sort.dart#L104) | 1 | No adjacent inversion under the selected descending order. |
| [`KtxIterableSort.isSortedWith`](../lib/src/collections/iterable_sort.dart#L80) | 1 | No adjacent inversion under the selected ascending order. |
| [`KtxIterableSort.sortTo`](../lib/src/collections/iterable_sort.dart#L66) | 5 | Stable sort of destination followed by the source, preserving destination identity. |
| [`KtxIterableSort.sortedBy`](../lib/src/collections/iterable_sort.dart#L39) | 2 | Stable ascending key order on a copy. One call per item. |
| [`KtxIterableSort.sortedByDescending`](../lib/src/collections/iterable_sort.dart#L57) | 2 | Stable descending key order on a copy. One call per item. |
| [`KtxIterableSort.sortedWith`](../lib/src/collections/iterable_sort.dart#L16) | R | Stable copy under the supplied comparator. |
| [`KtxIterableTransform.chunked`](../lib/src/collections/iterable_transform.dart#L123) | 2 | Consecutive nonempty blocks cover every input occurrence exactly once. |
| [`KtxIterableTransform.distinctBy`](../lib/src/collections/iterable_transform.dart#L182) | 5 | Emit exactly the first occurrence of each selector key. |
| [`KtxIterableTransform.filterNot`](../lib/src/collections/iterable_transform.dart#L51) | 4 | **AST** Keep the ordered subsequence where the predicate is false. |
| [`KtxIterableTransform.ifEmpty`](../lib/src/collections/iterable_transform.dart#L277) | 2 | Call the fallback exactly when empty and otherwise keep identity. |
| [`KtxIterableTransform.mapNotNull`](../lib/src/collections/iterable_transform.dart#L19) | 4 | **AST** Non-null transform results in order. |
| [`KtxIterableTransform.mapNotNullTo`](../lib/src/collections/iterable_transform.dart#L32) | 4 | Append non-null transform results in order. |
| [`KtxIterableTransform.onEach`](../lib/src/collections/iterable_transform.dart#L263) | 4 | One ordered callback per element, returning the held sequence. |
| [`KtxIterableTransform.partition`](../lib/src/collections/iterable_transform.dart#L163) | 9 | Stable disjoint partition of occurrences, with matching items first. |
| [`KtxIterableTransform.reduceOrNull`](../lib/src/collections/iterable_transform.dart#L197) | 3 | Left reduction seeded with element zero. Empty returns null. |
| [`KtxIterableTransform.runningFold`](../lib/src/collections/iterable_transform.dart#L220) | 7 | Left fold emitting the seed and every prefix. |
| [`KtxIterableTransform.runningReduce`](../lib/src/collections/iterable_transform.dart#L244) | 7 | Left reduction seeded with element zero. Empty returns []. |
| [`KtxIterableTransform.scan`](../lib/src/collections/iterable_transform.dart#L233) | R | Same prefix values and seed as runningFold. |
| [`KtxIterableTransform.windowed`](../lib/src/collections/iterable_transform.dart#L143) | R | Project each windowsOf interval onto list elements. |
| [`KtxIterableTransform.zip`](../lib/src/collections/iterable_transform.dart#L70) | R | At each common index pair left then right. |
| [`KtxIterableTransform.zipWith`](../lib/src/collections/iterable_transform.dart#L80) | 7 | Transform corresponding positions through the shorter input. |
| [`KtxIterableTransform.zipWithNext`](../lib/src/collections/iterable_transform.dart#L105) | 5 | Emit exactly max(n-1,0) adjacent pairs. |
| [`KtxIterableWithCollection.count`](../lib/src/collections/with_collection.dart#L13) | R | Delegate to KtxIterableCount.count. Number of matches, or cardinality for an omitted predicate. |
| [`KtxIterableWithCollection.filterIndexed`](../lib/src/collections/with_collection.dart#L34) | R | Delegate to KtxIterableIndexed.filterIndexed. Keep the ordered subsequence matching the zero-based predicate. |
| [`KtxIterableWithCollection.flatMapIndexed`](../lib/src/collections/with_collection.dart#L30) | R | Delegate to KtxIterableIndexed.flatMapIndexed. Emit all items of transform(index, element) results in order. |
| [`KtxIterableWithCollection.isSortedByDescending`](../lib/src/collections/with_collection.dart#L88) | R | Delegate to KtxIterableSort.isSortedByDescending. No adjacent inversion under the selected descending order. |
| [`KtxIterableWithCollection.isSortedWith`](../lib/src/collections/with_collection.dart#L82) | R | Delegate to KtxIterableSort.isSortedWith. No adjacent inversion under the selected ascending order. |
| [`KtxIterableWithCollection.mapIndexedNotNull`](../lib/src/collections/with_collection.dart#L25) | R | Delegate to KtxIterableIndexed.mapIndexedNotNull. Emit non-null transform(index, element) results in order. |
| [`KtxIterableWithCollection.mapIndexedTo`](../lib/src/collections/with_collection.dart#L20) | R | Delegate to KtxIterableIndexed.mapIndexedTo. Append transform(index, element) results in order. |
| [`KtxIterableWithCollection.onEachIndexed`](../lib/src/collections/with_collection.dart#L38) | R | Delegate to KtxIterableIndexed.onEachIndexed. One ordered callback per element, returning the held sequence. |
| [`KtxIterableWithCollection.random`](../lib/src/collections/with_collection.dart#L64) | R | Delegate to KtxIterableRandom.random. Choose an input occurrence, StateError on empty. No distribution claim. |
| [`KtxIterableWithCollection.randomOrNull`](../lib/src/collections/with_collection.dart#L67) | R | Delegate to KtxIterableRandom.randomOrNull. Choose an input occurrence, null on empty. No distribution claim. |
| [`KtxIterableWithCollection.reduceIndexedOrNull`](../lib/src/collections/with_collection.dart#L44) | R | Delegate to KtxIterableIndexed.reduceIndexedOrNull. One pass. On empty return null, otherwise reduce from index one. |
| [`KtxIterableWithCollection.runningFoldIndexed`](../lib/src/collections/with_collection.dart#L50) | R | Delegate to KtxIterableIndexed.runningFoldIndexed. Left fold emitting the seed and every prefix with zero-based indices. |
| [`KtxIterableWithCollection.runningReduceIndexed`](../lib/src/collections/with_collection.dart#L61) | R | Delegate to KtxIterableIndexed.runningReduceIndexed. Left reduction seeded with element zero, first callback index one. Empty returns []. |
| [`KtxIterableWithCollection.scanIndexed`](../lib/src/collections/with_collection.dart#L56) | R | Delegate to KtxIterableIndexed.scanIndexed. Same prefix values and seed as runningFoldIndexed. |
| [`KtxIterableWithCollection.sortedByDescending`](../lib/src/collections/with_collection.dart#L79) | R | Delegate to KtxIterableSort.sortedByDescending. Stable descending key order on a copy. One call per item. |
| [`KtxIterableWithCollection.sortedWith`](../lib/src/collections/with_collection.dart#L72) | R | Delegate to KtxIterableSort.sortedWith. Stable copy under the supplied comparator. |
| [`KtxList.dropLast`](../lib/src/collections/list.dart#L36) | 2 | Complementary prefix of the clamped final k elements. |
| [`KtxList.dropLastWhile`](../lib/src/collections/list.dart#L54) | 2 | Complementary prefix of the maximal matching tail. |
| [`KtxList.ifEmpty`](../lib/src/collections/list.dart#L153) | 2 | Call the fallback exactly when empty and otherwise keep identity. |
| [`KtxList.lastIndex`](../lib/src/collections/list.dart#L12) | 1 | Largest valid index, or -1 on empty input. |
| [`KtxList.onEach`](../lib/src/collections/list.dart#L127) | 4 | One ordered callback per element, returning the receiver. |
| [`KtxList.onEachIndexed`](../lib/src/collections/list.dart#L140) | 4 | One ordered callback per element, returning the receiver. |
| [`KtxList.removeAll`](../lib/src/collections/list.dart#L65) | 5 | Keep non-members in order. Report change exactly when items were removed. |
| [`KtxList.removeFirstOrNull`](../lib/src/collections/list.dart#L95) | 2 | Pop the first item, preserving remaining order, or null. |
| [`KtxList.removeLastOrNull`](../lib/src/collections/list.dart#L105) | 2 | Pop the last item, preserving remaining order, or null. |
| [`KtxList.retainAll`](../lib/src/collections/list.dart#L80) | 5 | Keep members in order. Report change exactly when items were removed. |
| [`KtxList.sortWith`](../lib/src/collections/list.dart#L118) | R | Stable in-place ordering under the supplied comparison. |
| [`KtxList.takeLast`](../lib/src/collections/list.dart#L24) | 3 | Suffix of the clamped final k elements. |
| [`KtxList.takeLastWhile`](../lib/src/collections/list.dart#L44) | 3 | Suffix of the maximal matching tail. |
| [`KtxListSearch.binarySearch`](../lib/src/collections/list.dart#L234) | 1 | Search by custom or natural order on the validated half-open range. |
| [`KtxListSearch.binarySearchBy`](../lib/src/collections/list.dart#L268) | 1 | Search by projected nullable key on the validated half-open range. |
| [`KtxListSlice.slice`](../lib/src/collections/list.dart#L178) | R | Gather in index order, preserving repeated indices. The first invalid access raises RangeError. |
| [`KtxListSort.sortBy`](../lib/src/collections/list.dart#L196) | 2 | Stable ascending key order in place. One call per item. |
| [`KtxListSort.sortByDescending`](../lib/src/collections/list.dart#L211) | 2 | Stable descending key order in place. One call per item. |
| [`KtxListWithCollection.sortByDescending`](../lib/src/collections/with_collection.dart#L96) | R | Delegate to KtxListSort.sortByDescending. Stable descending key order in place. One call per item. |
| [`KtxMap.filter`](../lib/src/collections/map.dart#L91) | 5 | **AST** Retain the ordered entries satisfying predicate(key,value). |
| [`KtxMap.filterKeys`](../lib/src/collections/map.dart#L113) | 5 | **AST** Retain the ordered entries satisfying predicate(key). |
| [`KtxMap.filterNot`](../lib/src/collections/map.dart#L102) | 5 | **AST** Retain the ordered entries satisfying !predicate(key,value). |
| [`KtxMap.filterValues`](../lib/src/collections/map.dart#L124) | 5 | **AST** Retain the ordered entries satisfying predicate(value). |
| [`KtxMap.flatMap`](../lib/src/collections/map.dart#L59) | 4 | **AST** Concatenate transform results in entry order. |
| [`KtxMap.getOrElseIfMissing`](../lib/src/collections/map.dart#L155) | 2 | Return the stored value including null. Only absence invokes the fallback. |
| [`KtxMap.getValue`](../lib/src/collections/map.dart#L137) | 2 | Return the stored value including null. Only absence throws StateError. |
| [`KtxMap.ifEmpty`](../lib/src/collections/map.dart#L198) | 2 | Call the fallback exactly when empty and otherwise keep identity. |
| [`KtxMap.mapKeys`](../lib/src/collections/map.dart#L71) | 5 | **AST** Transform keys in entry order with last-write wins. |
| [`KtxMap.mapNotNull`](../lib/src/collections/map.dart#L49) | 4 | **AST** Non-null transform results in entry order. |
| [`KtxMap.mapToList`](../lib/src/collections/map.dart#L17) | 4 | One result per entry in iteration order. |
| [`KtxMap.mapToListTo`](../lib/src/collections/map.dart#L33) | 4 | Append one result per entry in iteration order. |
| [`KtxMap.mapValues`](../lib/src/collections/map.dart#L81) | 5 | **AST** Transform values in entry order with last-write wins. |
| [`KtxMap.onEach`](../lib/src/collections/map.dart#L175) | 4 | One key/value callback per entry. Return the receiver. |
| [`KtxMap.onEachIndexed`](../lib/src/collections/map.dart#L187) | 5 | Call once per entry with its zero-based index. Return the receiver. |
| [`KtxMap.toList`](../lib/src/collections/map.dart#L165) | 4 | **AST** One pair per entry in iteration order. |
| [`KtxMapAggregate.all`](../lib/src/collections/map_aggregate.dart#L24) | 1 | Every entry passes, including vacuous truth. |
| [`KtxMapAggregate.any`](../lib/src/collections/map_aggregate.dart#L14) | 1 | Some entry passes. |
| [`KtxMapAggregate.count`](../lib/src/collections/map_aggregate.dart#L42) | 2 | Number of matching entries or the map size. |
| [`KtxMapAggregate.firstNotNullOf`](../lib/src/collections/map_aggregate.dart#L59) | 1 | Apply KtxIterableAggregate.firstNotNullOf to entries in iteration order. Return that first non-null result or throw StateError. |
| [`KtxMapAggregate.firstNotNullOfOrNull`](../lib/src/collections/map_aggregate.dart#L71) | 1 | Apply KtxIterableAggregate.firstNotNullOfOrNull to entries in iteration order. First non-null transform result, otherwise null. |
| [`KtxMapAggregate.maxBy`](../lib/src/collections/map_aggregate.dart#L82) | 1 | Apply KtxIterableAggregate.maxBy to entries in iteration order. First maximum element, StateError on empty. |
| [`KtxMapAggregate.maxByOrNull`](../lib/src/collections/map_aggregate.dart#L92) | 1 | Apply KtxIterableAggregate.maxByOrNull to entries in iteration order. First maximum element, null on empty. |
| [`KtxMapAggregate.maxOf`](../lib/src/collections/map_aggregate.dart#L122) | 1 | Apply KtxIterableAggregate.maxOf to entries in iteration order. First maximum projected key, StateError on empty. |
| [`KtxMapAggregate.maxOfOrNull`](../lib/src/collections/map_aggregate.dart#L133) | 1 | Apply KtxIterableAggregate.maxOfOrNull to entries in iteration order. First maximum projected key, null on empty. |
| [`KtxMapAggregate.maxOfWith`](../lib/src/collections/map_aggregate.dart#L165) | 1 | Apply KtxIterableAggregate.maxOfWith to entries in iteration order. First maximum projected key, StateError on empty. |
| [`KtxMapAggregate.maxOfWithOrNull`](../lib/src/collections/map_aggregate.dart#L177) | 1 | Apply KtxIterableAggregate.maxOfWithOrNull to entries in iteration order. First maximum projected key, null on empty. |
| [`KtxMapAggregate.maxWith`](../lib/src/collections/map_aggregate.dart#L211) | 1 | Apply KtxIterableAggregate.maxWith to entries in iteration order. First maximum element, StateError on empty. |
| [`KtxMapAggregate.maxWithOrNull`](../lib/src/collections/map_aggregate.dart#L220) | 1 | Apply KtxIterableAggregate.maxWithOrNull to entries in iteration order. First maximum element, null on empty. |
| [`KtxMapAggregate.minBy`](../lib/src/collections/map_aggregate.dart#L103) | 1 | Apply KtxIterableAggregate.minBy to entries in iteration order. First minimum element, StateError on empty. |
| [`KtxMapAggregate.minByOrNull`](../lib/src/collections/map_aggregate.dart#L113) | 1 | Apply KtxIterableAggregate.minByOrNull to entries in iteration order. First minimum element, null on empty. |
| [`KtxMapAggregate.minOf`](../lib/src/collections/map_aggregate.dart#L142) | 1 | Apply KtxIterableAggregate.minOf to entries in iteration order. First minimum projected key, StateError on empty. |
| [`KtxMapAggregate.minOfOrNull`](../lib/src/collections/map_aggregate.dart#L153) | 1 | Apply KtxIterableAggregate.minOfOrNull to entries in iteration order. First minimum projected key, null on empty. |
| [`KtxMapAggregate.minOfWith`](../lib/src/collections/map_aggregate.dart#L189) | 1 | Apply KtxIterableAggregate.minOfWith to entries in iteration order. First minimum projected key, StateError on empty. |
| [`KtxMapAggregate.minOfWithOrNull`](../lib/src/collections/map_aggregate.dart#L201) | 1 | Apply KtxIterableAggregate.minOfWithOrNull to entries in iteration order. First minimum projected key, null on empty. |
| [`KtxMapAggregate.minWith`](../lib/src/collections/map_aggregate.dart#L231) | 1 | Apply KtxIterableAggregate.minWith to entries in iteration order. First minimum element, StateError on empty. |
| [`KtxMapAggregate.minWithOrNull`](../lib/src/collections/map_aggregate.dart#L240) | 1 | Apply KtxIterableAggregate.minWithOrNull to entries in iteration order. First minimum element, null on empty. |
| [`KtxMapAggregate.none`](../lib/src/collections/map_aggregate.dart#L33) | 1 | No matching key/value pairs, or an empty map for omitted predicate. |
| [`KtxNullableIterable.isNullOrEmpty`](../lib/src/collections/iterable_transform.dart#L645) | 1 | True exactly for null or cardinality zero. |
| [`KtxNullableIterable.orEmpty`](../lib/src/collections/iterable_transform.dart#L637) | 1 | Preserve identity when present, otherwise supply an empty Iterable. |
| [`KtxNullableList.orEmpty`](../lib/src/collections/list.dart#L317) | 1 | Preserve identity when present, otherwise supply an empty List. |
| [`KtxNullableMap.isNullOrEmpty`](../lib/src/collections/map.dart#L218) | 1 | True exactly for null or cardinality zero. |
| [`KtxNullableMap.orEmpty`](../lib/src/collections/map.dart#L210) | 1 | Preserve identity when present, otherwise supply an empty Map. |
| [`KtxNullableSet.orEmpty`](../lib/src/collections/iterable_transform.dart#L656) | 1 | Preserve identity when present, otherwise supply an empty Set. |
| [`KtxNullableString.isNullOrBlank`](../lib/src/strings.dart#L509) | 1 | Null or isBlank(). |
| [`KtxNullableString.isNullOrEmpty`](../lib/src/strings.dart#L500) | 1 | Null or isEmpty. |
| [`KtxNullableString.orEmpty`](../lib/src/strings.dart#L491) | 1 | Replace null by the empty string. |
| [`KtxNumIterable.average`](../lib/src/collections/iterable_aggregate.dart#L482) | 2 | NaN on empty, otherwise a left-to-right double fold divided by count. |
| [`KtxNumIterable.sum`](../lib/src/collections/iterable_aggregate.dart#L469) | 4 | Dart left-add fold from typed zero. Mathematical integer sum when every partial result fits. |
| [`KtxPair.first`](../lib/src/tuples.dart#L30) | R | Projection of record component 1. |
| [`KtxPair.second`](../lib/src/tuples.dart#L37) | R | Projection of record component 2. |
| [`KtxPairToList.toList`](../lib/src/tuples.dart#L71) | R | List of 2 fields in record order. |
| [`KtxScope.also`](../lib/src/standard.dart#L18) | R | Call once with the receiver and return the receiver. |
| [`KtxScope.let`](../lib/src/standard.dart#L10) | R | Call once with the receiver and return the result. |
| [`KtxScope.takeIf`](../lib/src/standard.dart#L29) | 1 | Keep the receiver iff the predicate is true. |
| [`KtxScope.takeUnless`](../lib/src/standard.dart#L38) | 1 | Keep the receiver iff the predicate is false. |
| [`KtxSet.ifEmpty`](../lib/src/collections/iterable_transform.dart#L563) | 2 | Call the fallback exactly when empty and otherwise keep identity. |
| [`KtxSet.onEach`](../lib/src/collections/iterable_transform.dart#L538) | 4 | One ordered callback per element, returning the receiver. |
| [`KtxSet.onEachIndexed`](../lib/src/collections/iterable_transform.dart#L550) | 4 | One ordered callback per element, returning the receiver. |
| [`KtxString.chunked`](../lib/src/strings.dart#L252) | 2 | Consecutive nonempty blocks cover every input occurrence exactly once. |
| [`KtxString.commonPrefixWith`](../lib/src/strings.dart#L295) | 6 | Longest shared prefix ending at a code-point boundary. |
| [`KtxString.commonSuffixWith`](../lib/src/strings.dart#L310) | 7 | Longest shared suffix ending at a code-point boundary. |
| [`KtxString.drop`](../lib/src/strings.dart#L219) | 2 | Drop up to n leading UTF-16 code units. |
| [`KtxString.dropLast`](../lib/src/strings.dart#L241) | 1 | Drop up to n trailing UTF-16 code units. |
| [`KtxString.ifBlank`](../lib/src/strings.dart#L391) | 1 | Use the fallback exactly when isBlank() holds. |
| [`KtxString.ifEmpty`](../lib/src/strings.dart#L399) | 1 | Use the fallback exactly when isEmpty holds. |
| [`KtxString.isBlank`](../lib/src/strings.dart#L367) | 2 | Exactly the strings whose SDK trim result is empty. |
| [`KtxString.isNotBlank`](../lib/src/strings.dart#L383) | 1 | Complement of isBlank. |
| [`KtxString.lines`](../lib/src/strings.dart#L288) | 2 | Split on CRLF, CR and LF, retaining empty fields. |
| [`KtxString.prependIndent`](../lib/src/strings.dart#L464) | 4 | Prefix nonblank lines. Pad shorter blank lines to the indent width. |
| [`KtxString.removePrefix`](../lib/src/strings.dart#L165) | 1 | Remove the matching Prefix once, otherwise keep the input. |
| [`KtxString.removeSuffix`](../lib/src/strings.dart#L175) | 1 | Remove the matching Suffix once, otherwise keep the input. |
| [`KtxString.removeSurrounding`](../lib/src/strings.dart#L189) | 2 | Remove both matching affixes exactly when they do not overlap. |
| [`KtxString.replaceAfter`](../lib/src/strings.dart#L115) | 4 | Replace text after the first delimiter, or return the fallback. |
| [`KtxString.replaceAfterLast`](../lib/src/strings.dart#L153) | 4 | Replace text after the last delimiter, or return the fallback. |
| [`KtxString.replaceBefore`](../lib/src/strings.dart#L96) | 4 | Replace text before the first delimiter, or return the fallback. |
| [`KtxString.replaceBeforeLast`](../lib/src/strings.dart#L134) | 4 | Replace text before the last delimiter, or return the fallback. |
| [`KtxString.replaceFirstChar`](../lib/src/strings.dart#L332) | 2 | Replace the first code point and retain the remaining units. Empty input makes no call. |
| [`KtxString.reversed`](../lib/src/strings.dart#L347) | 5 | Reverse code points of well-formed UTF-16. No grapheme segmentation. |
| [`KtxString.substringAfter`](../lib/src/strings.dart#L41) | 3 | Extract text after the first delimiter, or return the fallback. |
| [`KtxString.substringAfterLast`](../lib/src/strings.dart#L77) | 3 | Extract text after the last delimiter, or return the fallback. |
| [`KtxString.substringBefore`](../lib/src/strings.dart#L25) | 3 | Extract text before the first delimiter, or return the fallback. |
| [`KtxString.substringBeforeLast`](../lib/src/strings.dart#L59) | 3 | Extract text before the last delimiter, or return the fallback. |
| [`KtxString.take`](../lib/src/strings.dart#L208) | 1 | Keep up to n leading UTF-16 code units. |
| [`KtxString.takeLast`](../lib/src/strings.dart#L230) | 2 | Keep up to n trailing UTF-16 code units. |
| [`KtxString.trimIndent`](../lib/src/strings.dart#L416) | 2 | Subtract the minimum nonblank indentation with clamping, then join retained lines. |
| [`KtxString.trimMargin`](../lib/src/strings.dart#L439) | 1 | Reject blank prefixes. Strip through the first non-space prefix when present. |
| [`KtxString.windowed`](../lib/src/strings.dart#L271) | R | Project each windowsOf interval onto UTF-16 code units. |
| [`KtxTo.to`](../lib/src/tuples.dart#L93) | R | Pair with receiver first, argument second. |
| [`KtxTriple.first`](../lib/src/tuples.dart#L47) | R | Projection of record component 1. |
| [`KtxTriple.second`](../lib/src/tuples.dart#L54) | R | Projection of record component 2. |
| [`KtxTriple.third`](../lib/src/tuples.dart#L61) | R | Projection of record component 3. |
| [`KtxTripleToList.toList`](../lib/src/tuples.dart#L81) | R | List of 3 fields in record order. |
| [`buildList`](../lib/src/collections/builders.dart#L19) | R | One builder call on an empty list, followed by an unmodifiable snapshot. |
| [`buildMap`](../lib/src/collections/builders.dart#L58) | R | One builder call on an empty map, followed by an unmodifiable snapshot. |
| [`buildSet`](../lib/src/collections/builders.dart#L38) | R | One builder call on an empty set, followed by an unmodifiable snapshot. |
| [`buildString`](../lib/src/strings.dart#L524) | 1 | Call builder once on a fresh buffer, return its string snapshot. |
| [`compareBy`](../lib/src/comparisons.dart#L70) | R | Lift the five-selector lexicographic order. |
| [`compareByDescending`](../lib/src/comparisons.dart#L101) | R | Use reverse key comparison. |
| [`compareByWith`](../lib/src/comparisons.dart#L89) | R | Use forward key comparison. |
| [`compareValues`](../lib/src/comparisons.dart#L10) | 2 | Nulls first, otherwise delegate to the comparison. |
| [`compareValuesBy`](../lib/src/comparisons.dart#L34) | 4 | First non-zero comparison among the present selectors, in priority order. |
| [`naturalOrder`](../lib/src/comparisons.dart#L109) | R | Preserve arguments of the underlying comparison. |
| [`nullsFirst`](../lib/src/comparisons.dart#L130) | 2 | Nulls first, otherwise delegate to the comparison. |
| [`nullsLast`](../lib/src/comparisons.dart#L150) | 2 | Nulls last, otherwise delegate to the comparison. |
| [`repeat`](../lib/src/standard.dart#L50) | 2 | Call exactly on [0, max(0,times)) in order. |
| [`reverseOrder`](../lib/src/comparisons.dart#L117) | R | Exchange arguments of the underlying comparison. |

## Internal declarations

| Source | SMT | Contract in the model |
| --- | ---: | --- |
| [`Grouping._source`](../lib/src/collections/grouping.dart#L21) | 1 | Preserve the constructor argument across reads. |
| [`KtxList._endOfPrefix`](../lib/src/collections/list.dart#L157) | 4 | Cut before the maximal trailing run of matches. |
| [`KtxListSearch._binarySearch`](../lib/src/collections/list.dart#L278) | 10 | On a sorted range return an equal index or the negated insertion position minus one. |
| [`KtxString._splitsPair`](../lib/src/strings.dart#L476) | 2 | A cut is internal to a UTF-16 pair iff preceded by a high surrogate and followed by a low one. |
| [`UseResult._`](../lib/src/meta.dart#L16) | R | Zero-field constant constructor. |
| [`_forEntry`](../lib/src/collections/map_aggregate.dart#L248) | R | Supply entry.key and entry.value to the callback, in that order. |
| [`_indicesOf`](../lib/src/collections/internal.dart#L218) | 1 | Identity permutation of the input positions. |
| [`_joinLines`](../lib/src/strings.dart#L534) | 5 | Omit only blank boundary lines, change remaining lines in order and separate with LF. |
| [`_lineEnd`](../lib/src/strings.dart#L530) | 1 | Consume CRLF as one delimiter, or a single CR or LF. |
| [`_reduceIndexed`](../lib/src/collections/iterable_transform.dart#L664) | 3 | Left reduction seeded with element zero, first callback index one. Input is nonempty. |
| [`_runLength`](../lib/src/collections/internal.dart#L115) | 1 | A positive, bounded power-of-two insertion run. |
| [`asHeld`](../lib/src/collections/internal.dart#L18) | 2 | Reuse lists, sets and queues. Otherwise materialize the iteration once. |
| [`asList`](../lib/src/collections/internal.dart#L13) | 1 | Preserve iteration order and reuse an existing list. |
| [`bestBy`](../lib/src/collections/internal.dart#L246) | 4 | First optimal occurrence under a total preorder, with its cached key. |
| [`bestOf`](../lib/src/collections/internal.dart#L230) | 3 | First optimal occurrence under a total preorder. |
| [`bestWith`](../lib/src/collections/internal.dart#L266) | 3 | First optimal occurrence under a total preorder. |
| [`copyOf`](../lib/src/collections/internal.dart#L81) | 5 | Fresh list with the same occurrences in order. |
| [`countWithin`](../lib/src/collections/internal.dart#L26) | 2 | Reject negative counts, otherwise clamp to the length. |
| [`defaultRandom`](../lib/src/collections/internal.dart#L6) | R | One shared random source on successful initialization. |
| [`elementsAt`](../lib/src/collections/internal.dart#L87) | 6 | Gather in index order on both storage paths. |
| [`isOrdered`](../lib/src/collections/internal.dart#L278) | 2 | True exactly when every adjacent comparison is nonpositive. |
| [`noElement`](../lib/src/collections/internal.dart#L10) | R | Construct StateError for the empty-input branch. |
| [`push`](../lib/src/collections/internal.dart#L95) | 5 | Append one value at the end of the given list. |
| [`put`](../lib/src/collections/internal.dart#L107) | 5 | Insert or replace a single entry, retaining first-key order. |
| [`stableSort`](../lib/src/collections/internal.dart#L128) | 31 | Stable permutation in place for a total preorder. Compare before committing the copy. |
| [`stableSortBy`](../lib/src/collections/internal.dart#L194) | 4 | Stable ordering by cached keys. Exactly n selector calls. |
| [`storesRecords`](../lib/src/collections/internal.dart#L76) | 1 | Choose a storage strategy without observing any input values. |
| [`useResult`](../lib/src/meta.dart#L10) | R | The constant annotation is the canonical zero-field instance. |
| [`windowsOf`](../lib/src/collections/internal.dart#L42) | 10 | Visit starts 0, step, ... below length. Drop incomplete windows unless partial, then truncate. |
