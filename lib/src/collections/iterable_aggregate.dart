import 'internal.dart';

/// Kotlin-style counting of the elements of an [Iterable].
extension KtxIterableCount<T> on Iterable<T> {
  /// Returns the number of elements that satisfy [predicate], or the number of
  /// all elements when no predicate is given.
  ///
  /// ```dart
  /// [1, 2, 3, 4].count((e) => e.isEven); // 2
  /// ```
  ///
  /// @law result == matches(this, predicate)
  int count([bool Function(T element)? predicate]) {
    if (predicate == null) return length;
    var count = 0;
    for (final element in this) {
      if (predicate(element)) count++;
    }
    return count;
  }

  /// Whether no element satisfies [predicate], or whether this collection is
  /// empty when no predicate is given.
  ///
  /// ```dart
  /// [1, 3, 5].none((e) => e.isEven); // true
  /// ```
  ///
  /// @law result == (matches(this, predicate) == 0)
  bool none([bool Function(T element)? predicate]) =>
      predicate == null ? isEmpty : !any(predicate);
}

/// Kotlin-style aggregate and search functions of an [Iterable].
extension KtxIterableAggregate<T> on Iterable<T> {
  /// Returns the sum of the values produced by [selector] for each element.
  ///
  /// The result is an `int` when [selector] returns ints and a `double` when
  /// it returns doubles; an empty collection gives zero of that type.
  ///
  /// ```dart
  /// ['apple', 'fig'].sumOf((e) => e.length); // 8
  /// [1, 2].sumOf((e) => e / 2); // 1.5
  /// ```
  ///
  /// ![Animated example of sumOf](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/sumOf.svg)
  ///
  /// @law result == sumLeft(map(selector), zero: typedZero)
  R sumOf<R extends num>(R Function(T element) selector) {
    num sum = R == double ? 0.0 : 0;
    final self = this;
    if (self is ListWindow<T>) {
      return self.fold<num>(sum, (a, b) => a + selector(b)) as R;
    }
    for (final element in this) {
      sum += selector(element);
    }
    return sum as R;
  }

  /// Returns the first element that satisfies [predicate], or `null` when
  /// there is none.
  ///
  /// ```dart
  /// [1, 2, 3, 4].find((e) => e.isEven); // 2
  /// ```
  ///
  /// @law result == firstMatch(this, predicate, missing: null)
  T? find(bool Function(T element) predicate) {
    for (final element in this) {
      if (predicate(element)) return element;
    }
    return null;
  }

  /// Returns the last element that satisfies [predicate], or `null` when there
  /// is none.
  ///
  /// ```dart
  /// [1, 2, 3, 4].findLast((e) => e.isEven); // 4
  /// ```
  ///
  /// @law result == lastMatch(this, predicate, missing: null)
  T? findLast(bool Function(T element) predicate) {
    final self = this;
    if (self is List<T>) {
      for (var index = self.length - 1; index >= 0; index--) {
        final element = self[index];
        if (predicate(element)) return element;
      }
      return null;
    }
    T? last;
    for (final element in self) {
      if (predicate(element)) last = element;
    }
    return last;
  }

  /// Returns the first non-null value produced by [transform].
  ///
  /// Throws a [StateError] when [transform] returns `null` for every element.
  ///
  /// ```dart
  /// ['x', '7', '9'].firstNotNullOf(int.tryParse); // 7
  /// ```
  ///
  /// @law result == firstNonNull(this, transform, missing: StateError)
  R firstNotNullOf<R extends Object>(R? Function(T element) transform) =>
      firstNotNullOfOrNull(transform) ??
      (throw StateError('No element was transformed to a non-null value'));

  /// Returns the first non-null value produced by [transform], or `null` when
  /// it returns `null` for every element.
  ///
  /// ```dart
  /// ['x', 'y'].firstNotNullOfOrNull(int.tryParse); // null
  /// ```
  ///
  /// @law result == firstNonNull(this, transform, missing: null)
  R? firstNotNullOfOrNull<R extends Object>(R? Function(T element) transform) {
    for (final element in this) {
      if (transform(element) case final result?) return result;
    }
    return null;
  }

  /// Returns the index of the first element that satisfies [predicate], or
  /// `-1` when there is none.
  ///
  /// ```dart
  /// [1, 2, 3, 4].indexOfFirst((e) => e.isEven); // 1
  /// ```
  ///
  /// @law result == firstIndex(this, predicate, missing: -1)
  int indexOfFirst(bool Function(T element) predicate) {
    var index = 0;
    for (final element in this) {
      if (predicate(element)) return index;
      index++;
    }
    return -1;
  }

  /// Returns the index of the last element that satisfies [predicate], or `-1`
  /// when there is none.
  ///
  /// ```dart
  /// [1, 2, 3, 4].indexOfLast((e) => e.isEven); // 3
  /// ```
  ///
  /// @law result == lastIndex(this, predicate, missing: -1)
  int indexOfLast(bool Function(T element) predicate) {
    final self = this;
    if (self is List<T>) {
      for (var index = self.length - 1; index >= 0; index--) {
        if (predicate(self[index])) return index;
      }
      return -1;
    }
    var last = -1;
    var index = 0;
    for (final element in self) {
      if (predicate(element)) last = index;
      index++;
    }
    return last;
  }

  /// Whether this collection contains every one of [elements].
  ///
  /// ```dart
  /// [1, 2, 3].containsAll([3, 1]); // true
  /// [1, 2, 3].containsAll([3, 4]); // false
  /// ```
  ///
  /// @law result == elements.every(this.contains)
  bool containsAll(Iterable<T> elements) {
    final self = this;
    if (self is List<T> &&
        (elements is List<T> || elements is Set<T>) &&
        elements.length <= self.length ~/ 2) {
      // Use the list's ==. A set's toSet() can preserve custom equality.
      final missing = <Object?>{...elements};
      if (missing.isEmpty) return true;
      for (final element in self) {
        if (missing.remove(element) && missing.isEmpty) return true;
      }
      return false;
    }
    final lookup = self is Set<T> ? self : self.toSet();
    return elements.every(lookup.contains);
  }

  /// Returns the first element with the largest value of [selector].
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// ['fig', 'apple', 'pear'].maxBy((e) => e.length); // apple
  /// ```
  ///
  /// ![Animated example of maxBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/maxBy.svg)
  ///
  /// @law result == firstBest(this, largest: true, by: selector,
  ///   empty: StateError)
  T maxBy<R extends Comparable<Object?>>(R Function(T element) selector) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestBy(iterator, selector, largest: true).$1;
  }

  /// Returns the first element with the largest value of [selector], or `null`
  /// when this collection is empty.
  ///
  /// ```dart
  /// <String>[].maxByOrNull((e) => e.length); // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: true, by: selector, empty: null)
  T? maxByOrNull<R extends Comparable<Object?>>(
    R Function(T element) selector,
  ) {
    final iterator = this.iterator;
    return iterator.moveNext()
        ? bestBy(iterator, selector, largest: true).$1
        : null;
  }

  /// Returns the first element with the smallest value of [selector].
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// ['apple', 'fig', 'pear'].minBy((e) => e.length); // fig
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, by: selector,
  ///   empty: StateError)
  T minBy<R extends Comparable<Object?>>(R Function(T element) selector) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestBy(iterator, selector, largest: false).$1;
  }

  /// Returns the first element with the smallest value of [selector], or
  /// `null` when this collection is empty.
  ///
  /// ```dart
  /// <String>[].minByOrNull((e) => e.length); // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, by: selector, empty: null)
  T? minByOrNull<R extends Comparable<Object?>>(
    R Function(T element) selector,
  ) {
    final iterator = this.iterator;
    return iterator.moveNext()
        ? bestBy(iterator, selector, largest: false).$1
        : null;
  }

  /// Returns the largest value produced by [selector].
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// ['fig', 'apple'].maxOf((e) => e.length); // 5
  /// ```
  ///
  /// @law result == firstBest(this, largest: true, project: selector,
  ///   empty: StateError)
  R maxOf<R extends Comparable<Object?>>(R Function(T element) selector) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestBy(iterator, selector, largest: true).$2;
  }

  /// Returns the largest value produced by [selector], or `null` when this
  /// collection is empty.
  ///
  /// ```dart
  /// <String>[].maxOfOrNull((e) => e.length); // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: true, project: selector,
  ///   empty: null)
  R? maxOfOrNull<R extends Comparable<Object?>>(
    R Function(T element) selector,
  ) {
    final iterator = this.iterator;
    return iterator.moveNext()
        ? bestBy(iterator, selector, largest: true).$2
        : null;
  }

  /// Returns the smallest value produced by [selector].
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// ['fig', 'apple'].minOf((e) => e.length); // 3
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, project: selector,
  ///   empty: StateError)
  R minOf<R extends Comparable<Object?>>(R Function(T element) selector) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestBy(iterator, selector, largest: false).$2;
  }

  /// Returns the smallest value produced by [selector], or `null` when this
  /// collection is empty.
  ///
  /// ```dart
  /// <String>[].minOfOrNull((e) => e.length); // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, project: selector,
  ///   empty: null)
  R? minOfOrNull<R extends Comparable<Object?>>(
    R Function(T element) selector,
  ) {
    final iterator = this.iterator;
    return iterator.moveNext()
        ? bestBy(iterator, selector, largest: false).$2
        : null;
  }

  /// Returns the value of [selector] that [comparator] orders last.
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// ['fig', 'apple'].maxOfWith(reverseOrder(), (e) => e.length); // 3
  /// ```
  ///
  /// @law result == firstBest(this, largest: true, project: selector,
  ///   order: comparator, empty: StateError)
  R maxOfWith<R>(Comparator<R> comparator, R Function(T element) selector) {
    final iterator = map(selector).iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestWith(iterator, comparator, largest: true);
  }

  /// Returns the value of [selector] that [comparator] orders last, or `null`
  /// when this collection is empty.
  ///
  /// ```dart
  /// <String>[].maxOfWithOrNull(reverseOrder(), (e) => e.length); // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: true, project: selector,
  ///   order: comparator, empty: null)
  R? maxOfWithOrNull<R>(
    Comparator<R> comparator,
    R Function(T element) selector,
  ) {
    final iterator = map(selector).iterator;
    return iterator.moveNext()
        ? bestWith<R>(iterator, comparator, largest: true)
        : null;
  }

  /// Returns the value of [selector] that [comparator] orders first.
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// ['fig', 'apple'].minOfWith(reverseOrder(), (e) => e.length); // 5
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, project: selector,
  ///   order: comparator, empty: StateError)
  R minOfWith<R>(Comparator<R> comparator, R Function(T element) selector) {
    final iterator = map(selector).iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestWith(iterator, comparator, largest: false);
  }

  /// Returns the value of [selector] that [comparator] orders first, or `null`
  /// when this collection is empty.
  ///
  /// ```dart
  /// <String>[].minOfWithOrNull(reverseOrder(), (e) => e.length); // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, project: selector,
  ///   order: comparator, empty: null)
  R? minOfWithOrNull<R>(
    Comparator<R> comparator,
    R Function(T element) selector,
  ) {
    final iterator = map(selector).iterator;
    return iterator.moveNext()
        ? bestWith<R>(iterator, comparator, largest: false)
        : null;
  }

  /// Returns the first element that [comparator] orders last.
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// ['fig', 'apple'].maxWith(compareBy((e) => e.length)); // apple
  /// ```
  ///
  /// @law result == firstBest(this, largest: true, order: comparator,
  ///   empty: StateError)
  T maxWith(Comparator<T> comparator) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestWith(iterator, comparator, largest: true);
  }

  /// Returns the first element that [comparator] orders last, or `null` when
  /// this collection is empty.
  ///
  /// ```dart
  /// <String>[].maxWithOrNull(compareBy((e) => e.length)); // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: true, order: comparator,
  ///   empty: null)
  T? maxWithOrNull(Comparator<T> comparator) {
    final iterator = this.iterator;
    return iterator.moveNext()
        ? bestWith<T>(iterator, comparator, largest: true)
        : null;
  }

  /// Returns the first element that [comparator] orders first.
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// ['apple', 'fig'].minWith(compareBy((e) => e.length)); // fig
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, order: comparator,
  ///   empty: StateError)
  T minWith(Comparator<T> comparator) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) throw noElement();
    return bestWith(iterator, comparator, largest: false);
  }

  /// Returns the first element that [comparator] orders first, or `null` when
  /// this collection is empty.
  ///
  /// ```dart
  /// <String>[].minWithOrNull(compareBy((e) => e.length)); // null
  /// ```
  ///
  /// @law result == firstBest(this, largest: false, order: comparator,
  ///   empty: null)
  T? minWithOrNull(Comparator<T> comparator) {
    final iterator = this.iterator;
    return iterator.moveNext()
        ? bestWith<T>(iterator, comparator, largest: false)
        : null;
  }

  /// Whether no two elements are equal.
  ///
  /// Elements are compared with `==`; an empty collection has only distinct
  /// elements. Experimental in Kotlin 2.5, so it may still change upstream.
  ///
  /// ```dart
  /// [1, 2, 3].allDistinct(); // true
  /// [1, 2, 1].allDistinct(); // false
  /// ```
  ///
  /// @law result == pairwiseDistinct(this)
  bool allDistinct() {
    // With `<T>{}` each `add` would check the type; see `storesRecords`.
    final seen = <Object?>{};
    for (final element in this) {
      if (!seen.add(element)) return false;
    }
    return true;
  }

  /// Whether [selector] produces a different value for every element.
  ///
  /// Values are compared with `==`. Experimental in Kotlin 2.5, so it may
  /// still change upstream.
  ///
  /// ```dart
  /// ['fig', 'pear', 'kiwi'].allDistinctBy((e) => e.length); // false
  /// ```
  ///
  /// @law result == pairwiseDistinct(map(selector))
  bool allDistinctBy<K>(K Function(T element) selector) =>
      map(selector).allDistinct();

  /// Whether all elements are equal to each other.
  ///
  /// The first element is compared with every other one using `==`; an empty
  /// collection has only equal elements. Experimental in Kotlin 2.5, so it may
  /// still change upstream.
  ///
  /// ```dart
  /// [7, 7, 7].allEqual(); // true
  /// ```
  ///
  /// @law result == equalToFirst(this)
  bool allEqual() {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return true;
    final first = iterator.current;
    while (iterator.moveNext()) {
      if (first != iterator.current) return false;
    }
    return true;
  }

  /// Whether [selector] produces the same value for every element.
  ///
  /// Values are compared with `==`. Experimental in Kotlin 2.5, so it may
  /// still change upstream.
  ///
  /// ```dart
  /// ['pear', 'kiwi'].allEqualBy((e) => e.length); // true
  /// ```
  ///
  /// @law result == equalToFirst(map(selector))
  bool allEqualBy<K>(K Function(T element) selector) =>
      map(selector).allEqual();
}

/// Aggregate properties of a collection of numbers.
///
/// These are getters, as in `package:collection`, so that the two packages
/// agree when both are imported.
extension KtxNumIterable<T extends num> on Iterable<T> {
  /// The sum of all elements.
  ///
  /// The result has the element type, so a list of ints sums to an `int`. An
  /// empty collection gives zero.
  ///
  /// ```dart
  /// [1, 2, 3].sum; // 6
  /// [0.5, 1.5].sum; // 2.0
  /// ```
  ///
  /// @law result == sumLeft(this, zero: typedZero)
  T get sum {
    num sum = T == double ? 0.0 : 0;
    final self = this;
    if (self is ListWindow<T>) {
      return self.fold<num>(sum, (a, b) => a + b) as T;
    }
    for (final element in this) {
      sum += element;
    }
    return sum as T;
  }

  /// The average of all elements, or `NaN` when this collection is empty.
  ///
  /// ```dart
  /// [1, 2, 4].average; // 2.3333333333333335
  /// ```
  ///
  /// @law result == meanLeft(this, empty: double.nan)
  double get average {
    final self = this;
    if (self is ListWindow<T>) {
      final sum = self.fold<double>(0.0, (a, b) => a + b);
      return self.isEmpty ? double.nan : sum / self.length;
    }
    var sum = 0.0;
    var count = 0;
    for (final element in this) {
      sum += element;
      count++;
    }
    return count == 0 ? double.nan : sum / count;
  }
}
