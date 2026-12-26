import '../meta.dart';
import 'internal.dart';

/// Kotlin-style functions of a [Map].
///
/// Callbacks receive the key and the value as two arguments instead of a
/// [MapEntry]. Every returned map keeps the iteration order of the original.
extension KtxMap<K, V> on Map<K, V> {
  /// Returns a list with the results of applying [transform] to each entry.
  ///
  /// This is Kotlin's `Map.map`; the name differs because Dart's own
  /// [Map.map] returns a map.
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.mapToList((key, value) => '$key$value'); // [a1, b2]
  /// ```
  ///
  /// @law result == entries.map(onEntry(transform))
  List<R> mapToList<R>(R Function(K key, V value) transform) =>
      // `forEach` is faster than `entries`, but only a literal is fast for
      // records.
      storesRecords<R>()
      ? [for (final MapEntry(:key, :value) in entries) transform(key, value)]
      : mapToListTo([], transform);

  /// Applies [transform] to each entry and appends the results to
  /// [destination], which is returned.
  ///
  /// ```dart
  /// {'a': 1}.mapToListTo(['x'], (key, value) => '$key$value'); // [x, a1]
  /// ```
  ///
  /// @law result == appendTo(destination, entries.map(onEntry(transform)))
  List<R> mapToListTo<R>(
    List<R> destination,
    R Function(K key, V value) transform,
  ) {
    final records = storesRecords<R>();
    forEach(
      (key, value) =>
          push(destination, transform(key, value), records: records),
    );
    return destination;
  }

  /// Returns a list with only the non-null results of applying [transform] to
  /// each entry.
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.mapNotNull((key, value) => value.isEven ? key : null);
  /// // [b]
  /// ```
  ///
  /// @law `result == [
  ///   for (final MapEntry(:key, :value) in entries) ?transform(key, value)]`
  List<R> mapNotNull<R extends Object>(R? Function(K key, V value) transform) =>
      [for (final MapEntry(:key, :value) in entries) ?transform(key, value)];

  /// Returns a single list with all elements produced by applying [transform]
  /// to each entry.
  ///
  /// ```dart
  /// {'a': 2, 'b': 1}.flatMap((key, value) => List.filled(value, key));
  /// // [a, a, b]
  /// ```
  ///
  /// @law `result == [
  ///   for (final MapEntry(:key, :value) in entries) ...transform(key, value)]`
  List<R> flatMap<R>(Iterable<R> Function(K key, V value) transform) => [
    for (final MapEntry(:key, :value) in entries) ...transform(key, value),
  ];

  /// Returns a map with the same values and the keys produced by [transform].
  ///
  /// When several entries produce the same key, the last one wins.
  ///
  /// ```dart
  /// {'a': 1}.mapKeys((key, _) => key.toUpperCase()); // {A: 1}
  /// ```
  ///
  /// @law result == {
  ///   for (final MapEntry(:key, :value) in entries) transform(key, value): value}
  @useResult
  Map<R, V> mapKeys<R>(R Function(K key, V value) transform) => {
    for (final MapEntry(:key, :value) in entries) transform(key, value): value,
  };

  /// Returns a map with the same keys and the values produced by [transform].
  ///
  /// ```dart
  /// {'a': 1}.mapValues((_, value) => value * 10); // {a: 10}
  /// ```
  ///
  /// @law result == {
  ///   for (final MapEntry(:key, :value) in entries) key: transform(key, value)}
  @useResult
  Map<K, R> mapValues<R>(R Function(K key, V value) transform) => {
    for (final MapEntry(:key, :value) in entries) key: transform(key, value),
  };

  /// Returns a map with the entries that satisfy [predicate].
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.filter((_, value) => value > 1); // {b: 2}
  /// ```
  ///
  /// @law result == {
  ///   for (final MapEntry(:key, :value) in entries) if (predicate(key, value)) key: value}
  @useResult
  Map<K, V> filter(bool Function(K key, V value) predicate) => {
    for (final MapEntry(:key, :value) in entries)
      if (predicate(key, value)) key: value,
  };

  /// Returns a map with the entries that do not satisfy [predicate].
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.filterNot((_, value) => value > 1); // {a: 1}
  /// ```
  ///
  /// @law result == {
  ///   for (final MapEntry(:key, :value) in entries) if (!predicate(key, value)) key: value}
  @useResult
  Map<K, V> filterNot(bool Function(K key, V value) predicate) => {
    for (final MapEntry(:key, :value) in entries)
      if (!predicate(key, value)) key: value,
  };

  /// Returns a map with the entries whose key satisfies [predicate].
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.filterKeys((key) => key != 'a'); // {b: 2}
  /// ```
  ///
  /// @law result == {
  ///   for (final MapEntry(:key, :value) in entries) if (predicate(key)) key: value}
  @useResult
  Map<K, V> filterKeys(bool Function(K key) predicate) => {
    for (final MapEntry(:key, :value) in entries)
      if (predicate(key)) key: value,
  };

  /// Returns a map with the entries whose value satisfies [predicate].
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.filterValues((value) => value.isOdd); // {a: 1}
  /// ```
  ///
  /// @law result == {
  ///   for (final MapEntry(:key, :value) in entries) if (predicate(value)) key: value}
  @useResult
  Map<K, V> filterValues(bool Function(V value) predicate) => {
    for (final MapEntry(:key, :value) in entries)
      if (predicate(value)) key: value,
  };

  /// Returns the value for [key].
  ///
  /// Throws a [StateError] when the key is missing. A key that is present
  /// with a `null` value returns `null`.
  ///
  /// ```dart
  /// {'a': 1}.getValue('a'); // 1
  /// ```
  ///
  /// @law result == lookup(this, key, missing: StateError)
  V getValue(K key) {
    final value = this[key];
    if (value == null && !containsKey(key)) {
      throw StateError('Key $key is missing in the map');
    }
    return value as V;
  }

  /// Returns the value for [key], or the result of [defaultValue] when the key
  /// is missing.
  ///
  /// Unlike `map[key] ?? defaultValue()`, a key that is present with a `null`
  /// value returns `null`. Experimental in Kotlin 2.5, so it may still change
  /// upstream.
  ///
  /// ```dart
  /// {'a': 1}.getOrElseIfMissing('b', () => 0); // 0
  /// ```
  ///
  /// @law result == lookup(this, key, missing: defaultValue())
  V getOrElseIfMissing(K key, V Function() defaultValue) {
    final value = this[key];
    return value == null && !containsKey(key) ? defaultValue() : value as V;
  }

  /// Returns a list with one key-value pair for each entry.
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.toList(); // [(a, 1), (b, 2)]
  /// ```
  ///
  /// @law `result == [
  ///   for (final MapEntry(:key, :value) in entries) (key, value)]`
  List<(K, V)> toList() => [
    for (final MapEntry(:key, :value) in entries) (key, value),
  ];

  /// Calls [action] on each entry and returns this map.
  ///
  /// ```dart
  /// const prices = {'tea': 3, 'cake': 4};
  /// prices.onEach((name, price) => print('$name: $price')); // tea: 3, cake: 4
  /// ```
  ///
  /// @law trace(action) == pairs(entries) && identical(result, this)
  Map<K, V> onEach(void Function(K key, V value) action) {
    forEach(action);
    return this;
  }

  /// Calls [action] on each entry together with its index and returns this map.
  ///
  /// ```dart
  /// const prices = {'tea': 3, 'cake': 4};
  /// prices.onEachIndexed((index, name, _) => print('$index: $name'));
  /// // 0: tea, 1: cake
  /// ```
  ///
  /// @law trace(action) == indexedPairs(entries) && identical(result, this)
  Map<K, V> onEachIndexed(void Function(int index, K key, V value) action) {
    var index = 0;
    forEach((key, value) => action(index++, key, value));
    return this;
  }

  /// Returns this map, or the result of [defaultValue] when it is empty.
  ///
  /// ```dart
  /// <String, int>{}.ifEmpty(() => {'none': 0}); // {none: 0}
  /// ```
  ///
  /// @law result == (isEmpty ? defaultValue() : this)
  Map<K, V> ifEmpty(Map<K, V> Function() defaultValue) =>
      isEmpty ? defaultValue() : this;
}

/// Functions for a [Map] that may be `null`.
extension KtxNullableMap<K, V> on Map<K, V>? {
  /// Returns this map, or an empty one when it is `null`.
  ///
  /// ```dart
  /// Map<String, int>? scores;
  /// scores.orEmpty().length; // 0
  /// ```
  ///
  /// @law result == (this ?? emptyMap())
  Map<K, V> orEmpty() => this ?? <K, V>{};

  /// Whether this map is `null` or has no entries.
  ///
  /// ```dart
  /// Map<String, int>? scores;
  /// scores.isNullOrEmpty(); // true
  /// ```
  ///
  /// @law result == (this == null || isEmpty)
  bool isNullOrEmpty() => this?.isEmpty ?? true;
}
