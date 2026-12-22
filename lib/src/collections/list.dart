import '../comparisons.dart';
import 'internal.dart';

/// Kotlin-style functions of a [List].
extension KtxList<T> on List<T> {
  /// The index of the last element, or `-1` when this list is empty.
  ///
  /// ```dart
  /// ['a', 'b', 'c'].lastIndex; // 2
  /// ```
  int get lastIndex => length - 1;

  /// Returns a list with the last [n] elements.
  ///
  /// Throws an [ArgumentError] when [n] is negative.
  ///
  /// ```dart
  /// [1, 2, 3, 4].takeLast(2); // [3, 4]
  /// ```
  List<T> takeLast(int n) => sublist(length - _atMostLength(n));

  /// Returns a list with all elements except the last [n].
  ///
  /// Throws an [ArgumentError] when [n] is negative.
  ///
  /// ```dart
  /// [1, 2, 3, 4].dropLast(1); // [1, 2, 3]
  /// ```
  List<T> dropLast(int n) => sublist(0, length - _atMostLength(n));

  /// Returns a list with the trailing elements that satisfy [predicate].
  ///
  /// ```dart
  /// [1, 2, 3, 4].takeLastWhile((e) => e > 2); // [3, 4]
  /// ```
  List<T> takeLastWhile(bool Function(T element) predicate) =>
      sublist(_endOfPrefix(predicate));

  /// Returns a list with all elements except the trailing ones that satisfy
  /// [predicate].
  ///
  /// ```dart
  /// [1, 2, 3, 4].dropLastWhile((e) => e > 2); // [1, 2]
  /// ```
  List<T> dropLastWhile(bool Function(T element) predicate) =>
      sublist(0, _endOfPrefix(predicate));

  /// Calls [action] on each element and returns this list.
  ///
  /// ```dart
  /// final List<int> same = [1, 2].onEach(print);
  /// ```
  List<T> onEach(void Function(T element) action) {
    forEach(action);
    return this;
  }

  /// Calls [action] on each element together with its index and returns this
  /// list.
  ///
  /// ```dart
  /// ['a', 'b'].onEachIndexed((index, e) => print('$index: $e'));
  /// ```
  List<T> onEachIndexed(void Function(int index, T element) action) {
    for (final (index, element) in indexed) {
      action(index, element);
    }
    return this;
  }

  /// Returns this list, or the result of [defaultValue] when it is empty.
  ///
  /// ```dart
  /// <String>[].ifEmpty(() => ['none']); // [none]
  /// ```
  List<T> ifEmpty(List<T> Function() defaultValue) =>
      isEmpty ? defaultValue() : this;

  int _atMostLength(int n) {
    if (n < 0) {
      throw ArgumentError.value(n, 'n', 'Must not be negative');
    }
    return n < length ? n : length;
  }

  /// The index after the last element that does not satisfy [predicate].
  int _endOfPrefix(bool Function(T element) predicate) {
    var end = length;
    while (end > 0 && predicate(this[end - 1])) {
      end--;
    }
    return end;
  }
}

/// Kotlin's `slice` for a [List].
extension KtxListSlice<T> on List<T> {
  /// Returns a list with the elements at the given [indices], in that order.
  ///
  /// Throws a [RangeError] when an index is out of bounds.
  ///
  /// ```dart
  /// ['a', 'b', 'c', 'd'].slice([3, 0]); // [d, a]
  /// ```
  List<T> slice(Iterable<int> indices) => [
    for (final index in indices) this[index],
  ];
}

/// Kotlin-style in-place sorting of a [List].
///
/// Every sort here is stable: elements that compare as equal keep their
/// original relative order.
extension KtxListSort<T> on List<T> {
  /// Sorts this list in place by the value of [selector], smallest first.
  ///
  /// A `null` value sorts before any other. The sort is stable. Use `sortedBy`
  /// to get a sorted copy instead.
  ///
  /// ```dart
  /// final words = ['pear', 'fig'];
  /// words.sortBy((e) => e.length); // words is now [fig, pear]
  /// ```
  void sortBy<R extends Comparable<Object>>(R? Function(T element) selector) =>
      stableSort(this, (a, b) => compareValues(selector(a), selector(b)));

  /// Sorts this list in place by the value of [selector], largest first.
  ///
  /// A `null` value sorts after any other. The sort is stable. Use
  /// `sortedByDescending` to get a sorted copy instead.
  ///
  /// ```dart
  /// final words = ['fig', 'pear'];
  /// words.sortByDescending((e) => e.length); // words is now [pear, fig]
  /// ```
  void sortByDescending<R extends Comparable<Object>>(
    R? Function(T element) selector,
  ) => stableSort(this, (a, b) => compareValues(selector(b), selector(a)));
}

/// Kotlin-style binary search in a sorted [List].
extension KtxListSearch<T> on List<T> {
  /// Searches this list, or the range from [fromIndex] to [toIndex], for
  /// [element] using binary search.
  ///
  /// The list must be sorted in the order of [comparator], which defaults to
  /// the natural order of the elements. Returns the index of the element when
  /// it is found; otherwise returns `-(insertion point) - 1`, where the
  /// insertion point is the index at which the element should be inserted to
  /// keep the list sorted.
  ///
  /// ```dart
  /// [1, 3, 5, 7].binarySearch(5); // 2
  /// [1, 3, 5, 7].binarySearch(4); // -3
  /// ```
  int binarySearch(
    T element, {
    Comparator<T>? comparator,
    int fromIndex = 0,
    int? toIndex,
  }) {
    final compare = comparator ?? _naturalCompare;
    return _binarySearch(
      (candidate) => compare(candidate, element),
      fromIndex,
      toIndex,
    );
  }

  /// Searches this list, or the range from [fromIndex] to [toIndex], for an
  /// element whose [selector] value equals [key], using binary search.
  ///
  /// The list must be sorted by the value of [selector]. Returns the index of
  /// the element when it is found; otherwise returns `-(insertion point) - 1`.
  ///
  /// ```dart
  /// ['fig', 'pear', 'apple'].binarySearchBy(4, (e) => e.length); // 1
  /// ```
  int binarySearchBy<K extends Comparable<Object>>(
    K? key,
    K? Function(T element) selector, {
    int fromIndex = 0,
    int? toIndex,
  }) => _binarySearch(
    (candidate) => compareValues(selector(candidate), key),
    fromIndex,
    toIndex,
  );

  int _binarySearch(
    int Function(T candidate) comparison,
    int fromIndex,
    int? toIndex,
  ) {
    var low = fromIndex;
    var high = RangeError.checkValidRange(fromIndex, toIndex, length) - 1;
    while (low <= high) {
      final middle = (low + high) >>> 1;
      final result = comparison(this[middle]);
      if (result < 0) {
        low = middle + 1;
      } else if (result > 0) {
        high = middle - 1;
      } else {
        return middle;
      }
    }
    return -(low + 1);
  }
}

/// In-place sorting for a list of [Comparable] elements.
extension KtxComparableList<T extends Comparable<Object>> on List<T> {
  /// Sorts this list in place in descending natural order.
  ///
  /// The sort is stable.
  ///
  /// ```dart
  /// final numbers = [1, 3, 2];
  /// numbers.sortDescending(); // numbers is now [3, 2, 1]
  /// ```
  void sortDescending() => stableSort(this, reverseOrder());
}

/// Functions for a [List] that may be `null`.
extension KtxNullableList<T> on List<T>? {
  /// Returns this list, or an empty one when it is `null`.
  ///
  /// ```dart
  /// List<int>? ids;
  /// ids.orEmpty().length; // 0
  /// ```
  List<T> orEmpty() => this ?? <T>[];
}

int _naturalCompare<T>(T a, T b) => (a as Comparable<Object?>).compareTo(b);
