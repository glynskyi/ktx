/// Everything in `package:ktx/ktx.dart` except the names that
/// `package:collection` also has.
///
/// Dart reports a call as ambiguous when two imported extensions fit equally
/// well. Import this library next to `package:collection` and there is nothing
/// to hide:
///
/// ```dart
/// import 'package:collection/collection.dart';
/// import 'package:ktx/with_collection.dart';
/// ```
///
/// These names then come from `package:collection`: `average`, `binarySearch`,
/// `binarySearchBy`, `foldIndexed`, `forEachIndexed`, `isSortedBy`,
/// `mapIndexed`, `none`, `reduceIndexed`, `shuffled`, `slice`, `sortBy`,
/// `sortedBy` and `sum`. Some of them work differently there: `mapIndexed` is
/// lazy, `slice` takes a start and an end, `sortBy` is not stable, and
/// `sortedBy` needs `sortedBy<num>` for a number.
///
/// `toMap` on map entries is also left out, because the next version of
/// `package:collection`, 1.20, adds it. Use `Map.fromEntries` until then.
library;

export 'ktx.dart'
    hide
        KtxIterableCount,
        KtxIterableIndexed,
        KtxIterableOfEntries,
        KtxIterableRandom,
        KtxIterableSort,
        KtxListSearch,
        KtxListSlice,
        KtxListSort,
        KtxNumIterable;
export 'src/collections/with_collection.dart';
