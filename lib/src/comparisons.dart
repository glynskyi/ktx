/// Compares two nullable [Comparable] values.
///
/// `null` is considered less than any other value, as in Kotlin's
/// `compareValues`.
///
/// ```dart
/// compareValues(1, 2); // -1
/// compareValues<num>(null, 2); // -1
/// ```
///
/// @law result == compareNullable(a, b, nullsLast: false)
int compareValues<T extends Comparable<Object?>>(T? a, T? b) {
  if (a == null) return b == null ? 0 : -1;
  if (b == null) return 1;
  return a.compareTo(b);
}

/// Compares two values by the result of [selector] and, while the results are
/// equal, by [second], [third], [fourth] and [fifth].
///
/// This is the short way to write `compareTo` for a class with several fields.
/// A `null` result is less than any other.
///
/// ```dart
/// final a = (major: 1, minor: 4), b = (major: 1, minor: 2);
/// compareValuesBy(a, b, (v) => v.major, (v) => v.minor); // 1
/// ```
///
/// @law `result == lexicographic(a, b, [selector, second, third, fourth, fifth])`
int compareValuesBy<T>(
  T a,
  T b,
  Comparable<Object?>? Function(T value) selector, [
  Comparable<Object?>? Function(T value)? second,
  Comparable<Object?>? Function(T value)? third,
  Comparable<Object?>? Function(T value)? fourth,
  Comparable<Object?>? Function(T value)? fifth,
]) {
  var result = compareValues(selector(a), selector(b));
  if (result == 0 && second != null) {
    result = compareValues(second(a), second(b));
  }
  if (result == 0 && third != null) {
    result = compareValues(third(a), third(b));
  }
  if (result == 0 && fourth != null) {
    result = compareValues(fourth(a), fourth(b));
  }
  if (result == 0 && fifth != null) {
    result = compareValues(fifth(a), fifth(b));
  }
  return result;
}

/// Creates a comparator that orders values by the result of [selector] and,
/// while the results are equal, by [second], [third], [fourth] and [fifth].
///
/// A `null` result sorts before any other value. Use [compareByWith] and
/// [nullsLast] to sort it after them.
///
/// ```dart
/// final byLength = compareBy<String>((word) => word.length);
/// ['pear', 'fig'].sortedWith(byLength); // [fig, pear]
///
/// final byLengthThenName = compareBy<String>((w) => w.length, (w) => w);
/// ['pear', 'kiwi', 'fig'].sortedWith(byLengthThenName); // [fig, kiwi, pear]
/// ```
///
/// @law `result(a, b) == lexicographic(a, b,
///   [selector, second, third, fourth, fifth])`
Comparator<T> compareBy<T>(
  Comparable<Object?>? Function(T value) selector, [
  Comparable<Object?>? Function(T value)? second,
  Comparable<Object?>? Function(T value)? third,
  Comparable<Object?>? Function(T value)? fourth,
  Comparable<Object?>? Function(T value)? fifth,
]) => (second ?? third ?? fourth ?? fifth) == null
    ? (a, b) => compareValues(selector(a), selector(b))
    : (a, b) => compareValuesBy(a, b, selector, second, third, fourth, fifth);

/// Creates a comparator that orders values by the result of [selector], and
/// compares the results with [comparator].
///
/// This is Kotlin's `compareBy(comparator, selector)`. It helps when the
/// natural order of the results is not the one you need, or when they have
/// none.
///
/// ```dart
/// final menu = [('tea', 3), ('soup', null), ('cake', 2)];
/// menu.sortedWith(compareByWith(nullsLast(), (item) => item.$2));
/// // [(cake, 2), (tea, 3), (soup, null)]
/// ```
///
/// @law result(a, b) == keyOrder(selector, comparator)(a, b)
Comparator<T> compareByWith<T, K>(
  Comparator<K> comparator,
  K Function(T value) selector,
) =>
    (a, b) => comparator(selector(a), selector(b));

/// Creates a comparator that orders values by the result of [selector],
/// largest first.
///
/// ```dart
/// final longestFirst = compareByDescending<String>((word) => word.length);
/// ['fig', 'pear'].sortedWith(longestFirst); // [pear, fig]
/// ```
///
/// @law result(a, b) == keyOrder(selector, compareValues)(b, a)
Comparator<T> compareByDescending<T>(
  Comparable<Object?>? Function(T value) selector,
) =>
    (a, b) => compareValues(selector(b), selector(a));

/// Returns a comparator that uses the natural order of [T].
///
/// ```dart
/// [3, 1, 2].sortedWith(naturalOrder()); // [1, 2, 3]
/// ```
///
/// @law result(a, b) == a.compareTo(b)
Comparator<T> naturalOrder<T extends Comparable<Object?>>() =>
    (a, b) => a.compareTo(b);

/// Returns a comparator that uses the reverse of the natural order of [T].
///
/// ```dart
/// [3, 1, 2].sortedWith(reverseOrder()); // [3, 2, 1]
/// ```
///
/// @law result(a, b) == b.compareTo(a)
Comparator<T> reverseOrder<T extends Comparable<Object?>>() =>
    (a, b) => b.compareTo(a);

/// Extends [comparator] to nullable values, ordering `null` before any other
/// value.
///
/// Without a [comparator] the other values keep their natural order, so they
/// must be [Comparable].
///
/// ```dart
/// <int?>[3, null, 1].sortedWith(nullsFirst()); // [null, 1, 3]
/// <int?>[3, null, 1].sortedWith(nullsFirst(reverseOrder())); // [null, 3, 1]
/// ```
///
/// @law result(a, b) == compareNullable(a, b, nullsLast: false,
///   order: comparator)
Comparator<T?> nullsFirst<T extends Object>([Comparator<T>? comparator]) {
  final compare =
      comparator ?? (T a, T b) => (a as Comparable<Object?>).compareTo(b);
  return (a, b) {
    if (a == null) return b == null ? 0 : -1;
    if (b == null) return 1;
    return compare(a, b);
  };
}

/// Extends [comparator] to nullable values, ordering `null` after any other
/// value.
///
/// Without a [comparator] the other values keep their natural order, so they
/// must be [Comparable].
///
/// ```dart
/// <int?>[3, null, 1].sortedWith(nullsLast()); // [1, 3, null]
/// <int?>[3, null, 1].sortedWith(nullsLast(reverseOrder())); // [3, 1, null]
/// ```
///
/// @law result(a, b) == compareNullable(a, b, nullsLast: true,
///   order: comparator)
Comparator<T?> nullsLast<T extends Object>([Comparator<T>? comparator]) {
  final compare =
      comparator ?? (T a, T b) => (a as Comparable<Object?>).compareTo(b);
  return (a, b) {
    if (a == null) return b == null ? 0 : 1;
    if (b == null) return -1;
    return compare(a, b);
  };
}

/// Kotlin-style combinators for [Comparator] functions.
extension KtxComparator<T> on Comparator<T> {
  /// Returns a comparator that uses this comparator first and, when it reports
  /// two values as equal, orders them by the result of [selector].
  ///
  /// ```dart
  /// final order = compareBy<String>((w) => w.length).thenBy((w) => w);
  /// ['pear', 'kiwi', 'fig'].sortedWith(order); // [fig, kiwi, pear]
  /// ```
  ///
  /// @law result(a, b) == onTie(this(a, b),
  ///   keyOrder(selector, compareValues)(a, b))
  Comparator<T> thenBy(Comparable<Object?>? Function(T value) selector) =>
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
  ///
  /// @law result(a, b) == onTie(this(a, b),
  ///   keyOrder(selector, compareValues)(b, a))
  Comparator<T> thenByDescending(
    Comparable<Object?>? Function(T value) selector,
  ) =>
      (a, b) => switch (this(a, b)) {
        0 => compareValues(selector(b), selector(a)),
        final result => result,
      };

  /// Returns a comparator that uses this comparator first and, when it reports
  /// two values as equal, [comparator].
  ///
  /// This is also Kotlin's `then`, which `package:collection` has for the same
  /// purpose.
  ///
  /// ```dart
  /// final order = compareBy<String>((w) => w.length)
  ///     .thenComparator((a, b) => a.compareTo(b));
  /// ['pear', 'kiwi', 'fig'].sortedWith(order); // [fig, kiwi, pear]
  /// ```
  ///
  /// @law result(a, b) == onTie(this(a, b), comparator(a, b))
  Comparator<T> thenComparator(Comparator<T> comparator) =>
      (a, b) => switch (this(a, b)) {
        0 => comparator(a, b),
        final result => result,
      };

  /// Returns a comparator that uses this comparator first and, when it reports
  /// two values as equal, the reverse order of [comparator].
  ///
  /// ```dart
  /// final order = compareBy<String>((w) => w.length)
  ///     .thenDescending(naturalOrder());
  /// ['kiwi', 'pear', 'fig'].sortedWith(order); // [fig, pear, kiwi]
  /// ```
  ///
  /// @law result(a, b) == onTie(this(a, b), comparator(b, a))
  Comparator<T> thenDescending(Comparator<T> comparator) =>
      (a, b) => switch (this(a, b)) {
        0 => comparator(b, a),
        final result => result,
      };

  /// Returns a comparator that imposes the reverse order of this comparator.
  ///
  /// ```dart
  /// final longestFirst = compareBy<String>((w) => w.length).reversed();
  /// ['fig', 'pear'].sortedWith(longestFirst); // [pear, fig]
  /// ```
  ///
  /// @law result(a, b) == this(b, a)
  Comparator<T> reversed() =>
      (a, b) => this(b, a);
}
