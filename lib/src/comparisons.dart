/// Compares two nullable [Comparable] values.
///
/// `null` is considered less than any other value, as in Kotlin's
/// `compareValues`.
///
/// ```dart
/// compareValues(1, 2); // negative
/// compareValues<num>(null, 2); // -1
/// ```
int compareValues<T extends Comparable<Object>>(T? a, T? b) => switch ((a, b)) {
  (null, null) => 0,
  (null, _) => -1,
  (_, null) => 1,
  (final a?, final b?) => a.compareTo(b),
};

/// Creates a comparator that orders values by the result of [selector].
///
/// A `null` result sorts before any other value.
///
/// ```dart
/// final byLength = compareBy<String>((word) => word.length);
/// ['pear', 'fig'].sortedWith(byLength); // [fig, pear]
/// ```
Comparator<T> compareBy<T>(Comparable<Object>? Function(T value) selector) =>
    (a, b) => compareValues(selector(a), selector(b));

/// Creates a comparator that orders values by the result of [selector],
/// largest first.
///
/// ```dart
/// final longestFirst = compareByDescending<String>((word) => word.length);
/// ['fig', 'pear'].sortedWith(longestFirst); // [pear, fig]
/// ```
Comparator<T> compareByDescending<T>(
  Comparable<Object>? Function(T value) selector,
) =>
    (a, b) => compareValues(selector(b), selector(a));

/// Returns a comparator that uses the natural order of [T].
///
/// ```dart
/// [3, 1, 2].sortedWith(naturalOrder()); // [1, 2, 3]
/// ```
Comparator<T> naturalOrder<T extends Comparable<Object>>() =>
    (a, b) => a.compareTo(b);

/// Returns a comparator that uses the reverse of the natural order of [T].
///
/// ```dart
/// [3, 1, 2].sortedWith(reverseOrder()); // [3, 2, 1]
/// ```
Comparator<T> reverseOrder<T extends Comparable<Object>>() =>
    (a, b) => b.compareTo(a);

/// Extends [comparator] to nullable values, ordering `null` before any other
/// value.
///
/// ```dart
/// <int?>[3, null, 1].sortedWith(nullsFirst(naturalOrder())); // [null, 1, 3]
/// ```
Comparator<T?> nullsFirst<T extends Object>(Comparator<T> comparator) =>
    (a, b) => switch ((a, b)) {
      (null, null) => 0,
      (null, _) => -1,
      (_, null) => 1,
      (final a?, final b?) => comparator(a, b),
    };

/// Extends [comparator] to nullable values, ordering `null` after any other
/// value.
///
/// ```dart
/// <int?>[3, null, 1].sortedWith(nullsLast(naturalOrder())); // [1, 3, null]
/// ```
Comparator<T?> nullsLast<T extends Object>(Comparator<T> comparator) =>
    (a, b) => switch ((a, b)) {
      (null, null) => 0,
      (null, _) => 1,
      (_, null) => -1,
      (final a?, final b?) => comparator(a, b),
    };

/// Kotlin-style combinators for [Comparator] functions.
extension KtxComparator<T> on Comparator<T> {
  /// Returns a comparator that uses this comparator first and, when it reports
  /// two values as equal, orders them by the result of [selector].
  ///
  /// ```dart
  /// final order = compareBy<String>((w) => w.length).thenBy((w) => w);
  /// ['pear', 'kiwi', 'fig'].sortedWith(order); // [fig, kiwi, pear]
  /// ```
  Comparator<T> thenBy(Comparable<Object>? Function(T value) selector) =>
      (a, b) => switch (this(a, b)) {
        0 => compareValues(selector(a), selector(b)),
        final result => result,
      };

  /// Returns a comparator that uses this comparator first and, when it reports
  /// two values as equal, orders them by the result of [selector], largest
  /// first.
  ///
  /// ```dart
  /// final order = compareBy<String>((w) => w.length)
  ///     .thenByDescending((w) => w);
  /// ['kiwi', 'pear', 'fig'].sortedWith(order); // [fig, pear, kiwi]
  /// ```
  Comparator<T> thenByDescending(
    Comparable<Object>? Function(T value) selector,
  ) =>
      (a, b) => switch (this(a, b)) {
        0 => compareValues(selector(b), selector(a)),
        final result => result,
      };

  /// Returns a comparator that imposes the reverse order of this comparator.
  ///
  /// ```dart
  /// final longestFirst = compareBy<String>((w) => w.length).reversed();
  /// ```
  Comparator<T> reversed() =>
      (a, b) => this(b, a);
}
