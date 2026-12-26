import 'iterable_aggregate.dart';

/// Kotlin-style checks, search and aggregate functions of the entries of a
/// [Map].
///
/// Callbacks receive the key and the value as two arguments. [maxBy], [minBy]
/// and their variants return the [MapEntry] they find.
extension KtxMapAggregate<K, V> on Map<K, V> {
  /// Whether at least one entry satisfies [predicate].
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.any((_, score) => score > 5); // true
  /// ```
  ///
  /// @law result == entries.any(onEntry(predicate))
  bool any(bool Function(K key, V value) predicate) =>
      entries.any(_forEntry(predicate));

  /// Whether every entry satisfies [predicate].
  ///
  /// An empty map gives `true`.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.all((_, score) => score > 5); // false
  /// ```
  ///
  /// @law result == entries.every(onEntry(predicate))
  bool all(bool Function(K key, V value) predicate) =>
      entries.every(_forEntry(predicate));

  /// Whether no entry satisfies [predicate], or whether this map is empty when
  /// no predicate is given.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.none((_, score) => score > 9); // true
  /// ```
  ///
  /// @law result == (matchingEntries(this, predicate) == 0)
  bool none([bool Function(K key, V value)? predicate]) =>
      predicate == null ? isEmpty : !any(predicate);

  /// Returns the number of entries that satisfy [predicate], or the number of
  /// all entries when no predicate is given.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8, 'cid': 9}.count((_, score) => score > 5); // 2
  /// ```
  ///
  /// @law result == matchingEntries(this, predicate)
  int count([bool Function(K key, V value)? predicate]) {
    if (predicate == null) return length;
    var count = 0;
    forEach((key, value) {
      if (predicate(key, value)) count++;
    });
    return count;
  }

  /// Returns the first non-null value produced by [transform].
  ///
  /// Throws a [StateError] when [transform] returns `null` for every entry.
  ///
  /// ```dart
  /// const settings = {'theme': 'dark', 'size': '12'};
  /// settings.firstNotNullOf((_, value) => int.tryParse(value)); // 12
  /// ```
  ///
  /// @law result == firstNonNull(entries, onEntry(transform),
  ///   missing: StateError)
  R firstNotNullOf<R extends Object>(R? Function(K key, V value) transform) =>
      entries.firstNotNullOf(_forEntry(transform));

  /// Returns the first non-null value produced by [transform], or `null` when
  /// it returns `null` for every entry.
  ///
  /// ```dart
  /// {'theme': 'dark'}.firstNotNullOfOrNull((_, value) => int.tryParse(value));
  /// // null
  /// ```
  ///
  /// @law result == firstNonNull(entries, onEntry(transform), missing: null)
  R? firstNotNullOfOrNull<R extends Object>(
    R? Function(K key, V value) transform,
  ) => entries.firstNotNullOfOrNull(_forEntry(transform));

  /// Returns the first entry with the largest value of [selector].
  ///
  /// Throws a [StateError] when this map is empty.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.maxBy((_, score) => score).key; // bob
  /// ```
  ///
  /// @law result == firstBest(entries, largest: true, by: onEntry(selector),
  ///   empty: StateError)
  MapEntry<K, V> maxBy<R extends Comparable<Object?>>(
    R Function(K key, V value) selector,
  ) => entries.maxBy(_forEntry(selector));

  /// Returns the first entry with the largest value of [selector], or `null`
  /// when this map is empty.
  ///
  /// ```dart
  /// <String, int>{}.maxByOrNull((_, score) => score)?.key; // null
  /// ```
  ///
  /// @law result == firstBest(entries, largest: true, by: onEntry(selector),
  ///   empty: null)
  MapEntry<K, V>? maxByOrNull<R extends Comparable<Object?>>(
    R Function(K key, V value) selector,
  ) => entries.maxByOrNull(_forEntry(selector));

  /// Returns the first entry with the smallest value of [selector].
  ///
  /// Throws a [StateError] when this map is empty.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.minBy((_, score) => score).key; // ann
  /// ```
  ///
  /// @law result == firstBest(entries, largest: false, by: onEntry(selector),
  ///   empty: StateError)
  MapEntry<K, V> minBy<R extends Comparable<Object?>>(
    R Function(K key, V value) selector,
  ) => entries.minBy(_forEntry(selector));

  /// Returns the first entry with the smallest value of [selector], or `null`
  /// when this map is empty.
  ///
  /// ```dart
  /// <String, int>{}.minByOrNull((_, score) => score)?.key; // null
  /// ```
  ///
  /// @law result == firstBest(entries, largest: false, by: onEntry(selector),
  ///   empty: null)
  MapEntry<K, V>? minByOrNull<R extends Comparable<Object?>>(
    R Function(K key, V value) selector,
  ) => entries.minByOrNull(_forEntry(selector));

  /// Returns the largest value produced by [selector].
  ///
  /// Throws a [StateError] when this map is empty.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.maxOf((_, score) => score); // 8
  /// ```
  ///
  /// @law result == firstBest(entries, largest: true,
  ///   project: onEntry(selector), empty: StateError)
  R maxOf<R extends Comparable<Object?>>(R Function(K key, V value) selector) =>
      entries.maxOf(_forEntry(selector));

  /// Returns the largest value produced by [selector], or `null` when this map
  /// is empty.
  ///
  /// ```dart
  /// <String, int>{}.maxOfOrNull((_, score) => score); // null
  /// ```
  ///
  /// @law result == firstBest(entries, largest: true,
  ///   project: onEntry(selector), empty: null)
  R? maxOfOrNull<R extends Comparable<Object?>>(
    R Function(K key, V value) selector,
  ) => entries.maxOfOrNull(_forEntry(selector));

  /// Returns the smallest value produced by [selector].
  ///
  /// Throws a [StateError] when this map is empty.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.minOf((_, score) => score); // 3
  /// ```
  ///
  /// @law result == firstBest(entries, largest: false,
  ///   project: onEntry(selector), empty: StateError)
  R minOf<R extends Comparable<Object?>>(R Function(K key, V value) selector) =>
      entries.minOf(_forEntry(selector));

  /// Returns the smallest value produced by [selector], or `null` when this map
  /// is empty.
  ///
  /// ```dart
  /// <String, int>{}.minOfOrNull((_, score) => score); // null
  /// ```
  ///
  /// @law result == firstBest(entries, largest: false,
  ///   project: onEntry(selector), empty: null)
  R? minOfOrNull<R extends Comparable<Object?>>(
    R Function(K key, V value) selector,
  ) => entries.minOfOrNull(_forEntry(selector));

  /// Returns the value of [selector] that [comparator] orders last.
  ///
  /// Throws a [StateError] when this map is empty.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.maxOfWith(reverseOrder(), (_, score) => score); // 3
  /// ```
  ///
  /// @law result == firstBest(entries, largest: true,
  ///   project: onEntry(selector), order: comparator, empty: StateError)
  R maxOfWith<R>(
    Comparator<R> comparator,
    R Function(K key, V value) selector,
  ) => entries.maxOfWith(comparator, _forEntry(selector));

  /// Returns the value of [selector] that [comparator] orders last, or `null`
  /// when this map is empty.
  ///
  /// ```dart
  /// <String, int>{}.maxOfWithOrNull(reverseOrder(), (_, score) => score);
  /// // null
  /// ```
  ///
  /// @law result == firstBest(entries, largest: true,
  ///   project: onEntry(selector), order: comparator, empty: null)
  R? maxOfWithOrNull<R>(
    Comparator<R> comparator,
    R Function(K key, V value) selector,
  ) => entries.maxOfWithOrNull(comparator, _forEntry(selector));

  /// Returns the value of [selector] that [comparator] orders first.
  ///
  /// Throws a [StateError] when this map is empty.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.minOfWith(reverseOrder(), (_, score) => score); // 8
  /// ```
  ///
  /// @law result == firstBest(entries, largest: false,
  ///   project: onEntry(selector), order: comparator, empty: StateError)
  R minOfWith<R>(
    Comparator<R> comparator,
    R Function(K key, V value) selector,
  ) => entries.minOfWith(comparator, _forEntry(selector));

  /// Returns the value of [selector] that [comparator] orders first, or `null`
  /// when this map is empty.
  ///
  /// ```dart
  /// <String, int>{}.minOfWithOrNull(reverseOrder(), (_, score) => score);
  /// // null
  /// ```
  ///
  /// @law result == firstBest(entries, largest: false,
  ///   project: onEntry(selector), order: comparator, empty: null)
  R? minOfWithOrNull<R>(
    Comparator<R> comparator,
    R Function(K key, V value) selector,
  ) => entries.minOfWithOrNull(comparator, _forEntry(selector));

  /// Returns the first entry that [comparator] orders last.
  ///
  /// [comparator] compares two entries. Throws a [StateError] when this map is
  /// empty.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.maxWith(compareBy((e) => e.value)).key; // bob
  /// ```
  ///
  /// @law result == firstBest(entries, largest: true, order: comparator,
  ///   empty: StateError)
  MapEntry<K, V> maxWith(Comparator<MapEntry<K, V>> comparator) =>
      entries.maxWith(comparator);

  /// Returns the first entry that [comparator] orders last, or `null` when this
  /// map is empty.
  ///
  /// ```dart
  /// <String, int>{}.maxWithOrNull(compareBy((e) => e.value))?.key; // null
  /// ```
  ///
  /// @law result == firstBest(entries, largest: true, order: comparator,
  ///   empty: null)
  MapEntry<K, V>? maxWithOrNull(Comparator<MapEntry<K, V>> comparator) =>
      entries.maxWithOrNull(comparator);

  /// Returns the first entry that [comparator] orders first.
  ///
  /// [comparator] compares two entries. Throws a [StateError] when this map is
  /// empty.
  ///
  /// ```dart
  /// {'ann': 3, 'bob': 8}.minWith(compareBy((e) => e.value)).key; // ann
  /// ```
  ///
  /// @law result == firstBest(entries, largest: false, order: comparator,
  ///   empty: StateError)
  MapEntry<K, V> minWith(Comparator<MapEntry<K, V>> comparator) =>
      entries.minWith(comparator);

  /// Returns the first entry that [comparator] orders first, or `null` when
  /// this map is empty.
  ///
  /// ```dart
  /// <String, int>{}.minWithOrNull(compareBy((e) => e.value))?.key; // null
  /// ```
  ///
  /// @law result == firstBest(entries, largest: false, order: comparator,
  ///   empty: null)
  MapEntry<K, V>? minWithOrNull(Comparator<MapEntry<K, V>> comparator) =>
      entries.minWithOrNull(comparator);
}

/// Returns a function that calls [callback] with the key and the value of an
/// entry.
///
/// @law result(entry) == callback(entry.key, entry.value)
R Function(MapEntry<K, V> entry) _forEntry<K, V, R>(
  R Function(K key, V value) callback,
) =>
    (entry) => callback(entry.key, entry.value);
