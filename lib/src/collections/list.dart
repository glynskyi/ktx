import '../comparisons.dart';
import '../meta.dart';
import 'internal.dart';

/// Kotlin-style functions of a [List].
extension KtxList<T> on List<T> {
  /// The index of the last element, or `-1` when this list is empty.
  ///
  /// ```dart
  /// ['a', 'b', 'c'].lastIndex; // 2
  /// ```
  ///
  /// @law result == length - 1
  int get lastIndex => length - 1;

  /// Returns a list with the last [n] elements.
  ///
  /// Throws an [ArgumentError] when [n] is negative.
  ///
  /// ```dart
  /// [1, 2, 3, 4].takeLast(2); // [3, 4]
  /// ```
  ///
  /// ![Animated example of takeLast](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/takeLast.svg)
  ///
  /// @law result == suffix(this, count: n)
  @useResult
  List<T> takeLast(int n) => sublist(length - countWithin(length, n));

  /// Returns a list with all elements except the last [n].
  ///
  /// Throws an [ArgumentError] when [n] is negative.
  ///
  /// ```dart
  /// [1, 2, 3, 4].dropLast(1); // [1, 2, 3]
  /// ```
  ///
  /// ![Animated example of dropLast](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/dropLast.svg)
  ///
  /// @law result == withoutSuffix(this, count: n)
  @useResult
  List<T> dropLast(int n) => sublist(0, length - countWithin(length, n));

  /// Returns a list with the trailing elements that satisfy [predicate].
  ///
  /// ```dart
  /// [1, 2, 3, 4].takeLastWhile((e) => e > 2); // [3, 4]
  /// ```
  ///
  /// @law result == suffix(this, whileTrue: predicate)
  @useResult
  List<T> takeLastWhile(bool Function(T element) predicate) =>
      sublist(_endOfPrefix(predicate));

  /// Returns a list with all elements except the trailing ones that satisfy
  /// [predicate].
  ///
  /// ```dart
  /// [1, 2, 3, 4].dropLastWhile((e) => e > 2); // [1, 2]
  /// ```
  ///
  /// @law result == withoutSuffix(this, whileTrue: predicate)
  @useResult
  List<T> dropLastWhile(bool Function(T element) predicate) =>
      sublist(0, _endOfPrefix(predicate));

  /// Removes every element that is also in [elements], and returns whether
  /// this list changed.
  ///
  /// ```dart
  /// final numbers = [1, 2, 3, 2];
  /// numbers.removeAll([2, 5]); // true
  /// numbers; // [1, 3]
  /// ```
  ///
  /// @law this == nonMembers(old(this), elements) &&
  ///   result == (length != old(length))
  bool removeAll(Iterable<T> elements) {
    final lookup = elements is Set<T> ? elements : elements.toSet();
    final before = length;
    removeWhere(lookup.contains);
    return length != before;
  }

  /// Keeps only the elements that are also in [elements], and returns whether
  /// this list changed.
  ///
  /// ```dart
  /// final numbers = [1, 2, 3, 2];
  /// numbers.retainAll([2, 5]); // true
  /// numbers; // [2, 2]
  /// ```
  ///
  /// @law this == members(old(this), elements) &&
  ///   result == (length != old(length))
  bool retainAll(Iterable<T> elements) {
    final lookup = elements is Set<T> ? elements : elements.toSet();
    final before = length;
    retainWhere(lookup.contains);
    return length != before;
  }

  /// Removes the first element and returns it, or returns `null` when this
  /// list is empty.
  ///
  /// ```dart
  /// final queue = ['a', 'b'];
  /// queue.removeFirstOrNull(); // a
  /// queue; // [b]
  /// ```
  ///
  /// @law popFront(old(this), this, result, empty: null)
  T? removeFirstOrNull() => isEmpty ? null : removeAt(0);

  /// Removes the last element and returns it, or returns `null` when this list
  /// is empty.
  ///
  /// ```dart
  /// final stack = ['a', 'b'];
  /// stack.removeLastOrNull(); // b
  /// stack; // [a]
  /// ```
  ///
  /// @law popBack(old(this), this, result, empty: null)
  T? removeLastOrNull() => isEmpty ? null : removeLast();

  /// Sorts this list in place in the order of [comparator].
  ///
  /// The sort is stable: elements that compare as equal keep their order, which
  /// Dart's own [List.sort] does not promise. Use `sortedWith` to get a sorted
  /// copy instead.
  ///
  /// ```dart
  /// final words = ['pear', 'fig', 'kiwi'];
  /// words.sortWith(compareBy((e) => e.length));
  /// // words is now [fig, pear, kiwi]
  /// ```
  ///
  /// @law stableSortOf(this, old(this), comparator)
  void sortWith(Comparator<T> comparator) => stableSort(this, comparator);

  /// Calls [action] on each element and returns this list.
  ///
  /// ```dart
  /// final List<int> same = [1, 2].onEach(print); // [1, 2]
  /// ```
  ///
  /// @ensures calls(action) == length
  ///
  /// @law trace(action) == items(this) && identical(result, this)
  List<T> onEach(void Function(T element) action) {
    forEach(action);
    return this;
  }

  /// Calls [action] on each element together with its index and returns this
  /// list.
  ///
  /// ```dart
  /// ['a', 'b'].onEachIndexed((index, e) => print('$index: $e')); // 0: a, 1: b
  /// ```
  ///
  /// @ensures calls(action) == length
  ///
  /// @law trace(action) == indexed(this) && identical(result, this)
  List<T> onEachIndexed(void Function(int index, T element) action) {
    var index = 0;
    for (final element in this) {
      action(index++, element);
    }
    return this;
  }

  /// Returns this list, or the result of [defaultValue] when it is empty.
  ///
  /// ```dart
  /// <String>[].ifEmpty(() => ['none']); // [none]
  /// ```
  ///
  /// @law result == (isEmpty ? defaultValue() : this)
  List<T> ifEmpty(List<T> Function() defaultValue) =>
      isEmpty ? defaultValue() : this;

  /// The index after the last element that does not satisfy [predicate].
  ///
  /// @law result == length - matchingSuffix(this, predicate).length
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
  ///
  /// ![Animated example of slice](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/slice.svg)
  ///
  /// @law result == gather(this, indices, invalid: RangeError)
  @useResult
  List<T> slice(Iterable<int> indices) => elementsAt(this, asList(indices));
}

/// Kotlin-style in-place sorting of a [List].
///
/// Every sort here is stable: elements that compare as equal keep their
/// original relative order.
extension KtxListSort<T> on List<T> {
  /// Sorts this list in place by the value of [selector], smallest first.
  ///
  /// A `null` value sorts before any other. The sort is stable, and [selector]
  /// is called once for each element. Use `sortedBy` to get a sorted copy
  /// instead.
  ///
  /// ```dart
  /// final words = ['pear', 'fig'];
  /// words.sortBy((e) => e.length); // words is now [fig, pear]
  /// ```
  ///
  /// @law stableSortOf(this, old(this), byKey(selector, descending: false)) &&
  ///   calls(selector) == length
  void sortBy<R extends Comparable<Object?>>(R? Function(T element) selector) =>
      stableSortBy(this, selector);

  /// Sorts this list in place by the value of [selector], largest first.
  ///
  /// A `null` value sorts after any other. The sort is stable, and [selector]
  /// is called once for each element. Use `sortedByDescending` to get a sorted
  /// copy instead.
  ///
  /// ```dart
  /// final words = ['fig', 'pear'];
  /// words.sortByDescending((e) => e.length); // words is now [pear, fig]
  /// ```
  ///
  /// @law stableSortOf(this, old(this), byKey(selector, descending: true)) &&
  ///   calls(selector) == length
  void sortByDescending<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) => stableSortBy(this, selector, descending: true);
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
  ///
  /// @law matchOrInsertion(result, this, byValue(comparator, element),
  ///   fromIndex, toIndex)
  int binarySearch(
    T element, {
    Comparator<T>? comparator,
    int fromIndex = 0,
    int? toIndex,
  }) {
    if (comparator == null) {
      // Checks the type of the list once, not of an element for each comparison.
      if (this case final List<Comparable<Object?>> self) {
        return self._binarySearch(
          (candidate) => candidate.compareTo(element),
          fromIndex,
          toIndex,
        );
      }
    }
    final compare =
        comparator ?? (T a, T b) => (a as Comparable<Object?>).compareTo(b);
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
  ///
  /// @law matchOrInsertion(result, this, byKey(selector, key), fromIndex,
  ///   toIndex)
  int binarySearchBy<K extends Comparable<Object?>>(
    K? key,
    K? Function(T element) selector, {
    int fromIndex = 0,
    int? toIndex,
  }) => _binarySearch(
    (candidate) => compareValues(selector(candidate), key),
    fromIndex,
    toIndex,
  );

  /// @law matchOrInsertion(result, this, comparison, fromIndex, toIndex)
  int _binarySearch(
    int Function(T candidate) comparison,
    int fromIndex,
    int? toIndex,
  ) {
    var low = fromIndex;
    var high = RangeError.checkValidRange(fromIndex, toIndex, length) - 1;
    // @invariant fromIndex <= low && low <= high + 1 && high < (toIndex ?? length)
    // @invariant forall(fromIndex, low, (i) => comparison(this[i]) < 0)
    // @invariant forall(high + 1, toIndex ?? length, (i) => comparison(this[i]) > 0)
    // @decreases high - low + 1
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
  ///
  /// @law stableSortOf(this, old(this), reverseOrder())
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
  ///
  /// @law result == (this ?? emptyList())
  List<T> orEmpty() => this ?? <T>[];
}
