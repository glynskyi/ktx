import '../comparisons.dart';
import '../meta.dart';
import 'internal.dart';

/// Kotlin-style sorting that returns a new list.
///
/// Every sort here is stable: elements that compare as equal keep their
/// original relative order.
extension KtxIterableSort<T> on Iterable<T> {
  /// Returns a new list with the elements ordered by [comparator].
  ///
  /// ```dart
  /// ['pear', 'fig'].sortedWith(compareBy((e) => e.length)); // [fig, pear]
  /// ```
  ///
  /// @law stableSortOf(result, this, comparator) && fresh(result)
  @useResult
  List<T> sortedWith(Comparator<T> comparator) {
    final result = copyOf(this);
    stableSort(result, comparator);
    return result;
  }

  /// Returns a new list with the elements ordered by the value of [selector],
  /// smallest first.
  ///
  /// A `null` value sorts before any other. [selector] is called once for each
  /// element.
  ///
  /// A `bool` or an enum value cannot be compared in Dart: use `? 1 : 0` or its
  /// `index` as the key.
  ///
  /// ```dart
  /// ['Xi', 'Alpha', 'Beta'].sortedBy((e) => e.length); // [Xi, Beta, Alpha]
  /// ```
  ///
  /// ![Animated example of sortedBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/sortedBy.svg)
  ///
  /// @law stableSortOf(result, this, byKey(selector, descending: false)) &&
  ///   calls(selector) == length
  @useResult
  List<T> sortedBy<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) {
    final result = copyOf(this);
    stableSortBy(result, selector);
    return result;
  }

  /// Returns a new list with the elements ordered by the value of [selector],
  /// largest first.
  ///
  /// A `null` value sorts after any other. [selector] is called once for each
  /// element.
  ///
  /// ```dart
  /// ['Xi', 'Alpha', 'Beta'].sortedByDescending((e) => e.length); // [Alpha, Beta, Xi]
  /// ```
  ///
  /// @law stableSortOf(result, this, byKey(selector, descending: true)) &&
  ///   calls(selector) == length
  @useResult
  List<T> sortedByDescending<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) {
    final result = copyOf(this);
    stableSortBy(result, selector, descending: true);
    return result;
  }

  /// Appends the elements to [destination], sorts it with [comparator] and
  /// returns it.
  ///
  /// @law stableSortOf(destination, concat(old(destination), this),
  ///   comparator) && identical(result, destination)
  @Deprecated('Use sortedWith instead. Will be removed in 3.0.0.')
  List<T> sortTo(List<T> destination, Comparator<T> comparator) {
    destination.addAll(this);
    stableSort(destination, comparator);
    return destination;
  }

  /// Whether the elements are in the order imposed by [comparator].
  ///
  /// Each element must be not greater than the next one. An empty collection
  /// is sorted. Added to Kotlin in 2.4.
  ///
  /// ```dart
  /// ['fig', 'apple'].isSortedWith(compareBy((e) => e.length)); // true
  /// ```
  ///
  /// @law result == ordered(this, order: comparator, descending: false)
  bool isSortedWith(Comparator<T> comparator) => isOrdered(this, comparator);

  /// Whether the values produced by [selector] are in ascending order.
  ///
  /// Each value must be not greater than the next one; a `null` value is less
  /// than any other. An empty collection is sorted. Added to Kotlin in 2.4.
  ///
  /// ```dart
  /// ['fig', 'pear', 'apple'].isSortedBy((e) => e.length); // true
  /// ```
  ///
  /// @law result == ordered(this, by: selector, descending: false)
  bool isSortedBy<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) => isOrdered(map(selector), compareValues);

  /// Whether the values produced by [selector] are in descending order.
  ///
  /// Each value must be not less than the next one; a `null` value is less
  /// than any other. An empty collection is sorted. Added to Kotlin in 2.4.
  ///
  /// ```dart
  /// ['apple', 'pear', 'fig'].isSortedByDescending((e) => e.length); // true
  /// ```
  ///
  /// @law result == ordered(this, by: selector, descending: true)
  bool isSortedByDescending<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) => isOrdered(map(selector), (R? a, R? b) => compareValues(b, a));
}

// The bound of this extension must stay `Comparable<Object>`. That makes it more
// specific than the extension of `package:collection` that has `sorted`, `max`
// and others as well; with `Comparable<Object?>` such a call is ambiguous when
// both packages are imported. `test/with_collection_test.dart` would fail.

/// Functions for a collection of [Comparable] elements, which use their
/// natural order.
///
/// Doubles are ordered by `compareTo`, so `NaN` is greater than any other
/// value and `-0.0` is less than `0.0`.
///
/// For a class that implements `Comparable` without a type argument, use
/// `sortedBy((e) => e)` or `maxBy((e) => e)` instead.
///
/// [max], [min], [maxOrNull] and [minOrNull] are getters, and [sorted] and
/// [isSorted] accept an optional comparator, as in `package:collection`, so
/// that the two packages agree when both are imported.
extension KtxComparableIterable<T extends Comparable<Object>> on Iterable<T> {
  /// Returns a new list with the elements in ascending natural order.
  ///
  /// When [comparator] is given it is used instead of the natural order, which
  /// is the same as `sortedWith`.
  ///
  /// ```dart
  /// [3, 1, 2].sorted(); // [1, 2, 3]
  /// ```
  ///
  /// @law stableSortOf(result, this, comparator ?? naturalOrder())
  @useResult
  List<T> sorted([Comparator<T>? comparator]) =>
      sortedWith(comparator ?? naturalOrder());

  /// Returns a new list with the elements in descending natural order.
  ///
  /// ```dart
  /// [3, 1, 2].sortedDescending(); // [3, 2, 1]
  /// ```
  ///
  /// @law stableSortOf(result, this, reverseOrder())
  @useResult
  List<T> sortedDescending() => sortedWith(reverseOrder());

  /// Whether the elements are in ascending natural order.
  ///
  /// Each element must be not greater than the next one. An empty collection
  /// is sorted. When [comparator] is given it is used instead of the natural
  /// order, which is the same as `isSortedWith`. Added to Kotlin in 2.4.
  ///
  /// ```dart
  /// [1, 2, 2, 5].isSorted(); // true
  /// ```
  ///
  /// @law result == ordered(this, order: comparator, descending: false)
  bool isSorted([Comparator<T>? comparator]) =>
      isOrdered(this, comparator ?? naturalOrder());

  /// Whether the elements are in descending natural order.
  ///
  /// Each element must be not less than the next one. An empty collection is
  /// sorted. Added to Kotlin in 2.4.
  ///
  /// ```dart
  /// [5, 2, 2, 1].isSortedDescending(); // true
  /// ```
  ///
  /// @law result == ordered(this, by: natural, descending: true)
  bool isSortedDescending() => isOrdered(this, (T a, T b) => b.compareTo(a));

  /// The largest element.
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// [3, 9, 2].max; // 9
  /// ```
  ///
  /// @law result == firstBest(this, largest: true, empty: StateError)
  T get max {
    final iterator = this.iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestOf(iterator, largest: true);
  }

  /// The largest element, or `null` when this collection is empty.
  ///
  /// ```dart
  /// <int>[].maxOrNull; // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: true, empty: null)
  T? get maxOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? bestOf(iterator, largest: true) : null;
  }

  /// The smallest element.
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// [3, 9, 2].min; // 2
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, empty: StateError)
  T get min {
    final iterator = this.iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestOf(iterator, largest: false);
  }

  /// The smallest element, or `null` when this collection is empty.
  ///
  /// ```dart
  /// <int>[].minOrNull; // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, empty: null)
  T? get minOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? bestOf(iterator, largest: false) : null;
  }
}
