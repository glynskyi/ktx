import 'internal.dart';

/// A source of elements together with a function that gives the key of each
/// element, as in Kotlin's `Grouping`.
///
/// Created by `groupingBy`. Each operation reads the source once and keeps
/// one value per key. A method ending in `To` updates and returns the map
/// you pass in, using its key equality and iteration order. Otherwise the
/// result is a new map with keys in order of first appearance.
///
/// ```dart
/// final counts = ['apple', 'avocado', 'banana']
///     .groupingBy((e) => e[0])
///     .eachCount(); // {a: 2, b: 1}
/// ```
final class Grouping<T, K> {
  /// Creates a grouping of the elements of a source collection by the key
  /// that [keyOf] returns for each of them.
  ///
  /// Usually obtained from `groupingBy` instead.
  ///
  /// @law captures(_source, keyOf) && lazySource(_source)
  Grouping(this._source, this.keyOf);

  /// @law identical(result, initial(_source))
  final Iterable<T> _source;

  /// Returns the key of an element.
  ///
  /// @law identical(result, initial(keyOf))
  final K Function(T element) keyOf;

  /// Groups the elements by key and applies [operation] to the elements of
  /// each group in turn, passing the current accumulator of the group.
  ///
  /// For the first element of a group, `accumulator` is `null` and `first` is
  /// `true`.
  ///
  /// ```dart
  /// [1, 2, 3, 4].groupingBy((e) => e.isEven).aggregate<String>(
  ///   (key, text, e, first) => first ? '$e' : '$text+$e',
  /// ); // {false: 1+3, true: 2+4}
  /// ```
  ///
  /// @law result == aggregateBy(_source, keyOf, operation, first: absentKey)
  Map<K, R> aggregate<R>(
    R Function(K key, R? accumulator, T element, bool first) operation,
  ) => aggregateTo({}, operation);

  /// Applies [operation] once per element, updating [destination] in place.
  ///
  /// `first` is true only when the key is absent. An existing key with a
  /// null value passes `null` as the accumulator and `false` as `first`.
  /// If [operation] throws, earlier updates remain in [destination].
  ///
  /// ```dart
  /// final tags = <String, String?>{'a': null};
  /// ['ant', 'bee'].groupingBy((word) => word[0]).aggregateTo(
  ///   tags, (_, previous, word, first) => first ? word : previous,
  /// ); // {a: null, b: bee}
  /// ```
  ///
  /// @law aggregateInto(destination, _source, keyOf, operation,
  ///   first: absentKey) && identical(result, destination)
  Map<K, R> aggregateTo<R>(
    Map<K, R> destination,
    R Function(K key, R? accumulator, T element, bool first) operation,
  ) {
    final records = storesRecords<K>() || storesRecords<R>();
    for (final element in _source) {
      final key = keyOf(element);
      final accumulator = destination[key];
      final first = accumulator == null && !destination.containsKey(key);
      final value = operation(key, accumulator, element, first);
      put(destination, key, value, records: records);
    }
    return destination;
  }

  /// Groups the elements by key and folds each group, starting with
  /// [initialValue]. All groups start with the same value. Use [foldWithKey]
  /// to create a separate mutable accumulator for each key.
  ///
  /// ```dart
  /// ['fig', 'apple', 'avocado']
  ///     .groupingBy((e) => e[0])
  ///     .fold(0, (total, e) => total + e.length); // {f: 3, a: 12}
  /// ```
  ///
  /// @law result == foldBy(_source, keyOf, initialValue, operation)
  Map<K, R> fold<R>(
    R initialValue,
    R Function(R accumulator, T element) operation,
  ) => foldTo({}, initialValue, operation);

  /// Folds each group into [destination] and returns it. A new key starts
  /// with [initialValue]. An existing key continues from its stored value.
  ///
  /// ```dart
  /// final totals = {'tea': 5};
  /// [('tea', 3), ('cake', 4)].groupingBy((sale) => sale.first)
  ///     .foldTo(totals, 0, (sum, sale) => sum + sale.second);
  /// // {tea: 8, cake: 4}
  /// ```
  ///
  /// @law foldInto(destination, _source, keyOf, initialValue, operation) &&
  ///   identical(result, destination)
  Map<K, R> foldTo<R>(
    Map<K, R> destination,
    R initialValue,
    R Function(R accumulator, T element) operation,
  ) => aggregateTo(
    destination,
    (_, accumulator, element, first) =>
        operation(first ? initialValue : accumulator as R, element),
  );

  /// Folds each group from a value chosen by [initialValueSelector].
  ///
  /// The selector receives the key and the group's first element once.
  /// [operation] receives the key, accumulator and element for every item,
  /// including that first element.
  ///
  /// ```dart
  /// ['ant', 'bee', 'apple'].groupingBy((word) => word[0]).foldWithKey(
  ///   (_, _) => <int>[],
  ///   (_, lengths, word) => lengths..add(word.length),
  /// ); // {a: [3, 5], b: [3]}
  /// ```
  ///
  /// @law result == foldByKey(_source, keyOf, initialValueSelector, operation)
  Map<K, R> foldWithKey<R>(
    R Function(K key, T element) initialValueSelector,
    R Function(K key, R accumulator, T element) operation,
  ) => foldWithKeyTo({}, initialValueSelector, operation);

  /// Folds each group into [destination] and returns it.
  ///
  /// Calls [initialValueSelector] only for missing keys. [operation] runs
  /// for every element, including the first one for each new key.
  ///
  /// ```dart
  /// final stock = {'tea': 10};
  /// final opening = {'tea': 5, 'cake': 8};
  /// ['tea', 'cake', 'tea'].groupingBy((item) => item).foldWithKeyTo(
  ///   stock, (item, _) => opening[item]!, (_, left, _) => left - 1,
  /// ); // {tea: 8, cake: 7}
  /// ```
  ///
  /// @law foldByKeyInto(destination, _source, keyOf, initialValueSelector,
  ///   operation) && identical(result, destination)
  Map<K, R> foldWithKeyTo<R>(
    Map<K, R> destination,
    R Function(K key, T element) initialValueSelector,
    R Function(K key, R accumulator, T element) operation,
  ) => aggregateTo(destination, (key, accumulator, element, first) {
    final value = first ? initialValueSelector(key, element) : accumulator as R;
    return operation(key, value, element);
  });

  /// Groups the elements by key and reduces each group, starting with its
  /// first element.
  ///
  /// ```dart
  /// ['fig', 'apple', 'avocado']
  ///     .groupingBy((e) => e[0])
  ///     .reduce((_, longest, e) => e.length > longest.length ? e : longest);
  /// // {f: fig, a: avocado}
  /// ```
  ///
  /// @law result == reduceBy(_source, keyOf, operation)
  Map<K, T> reduce(T Function(K key, T accumulator, T element) operation) =>
      reduceTo({}, operation);

  /// Reduces each group into [destination] and returns it.
  ///
  /// A new key takes its first element as the starting value. For keys
  /// already in the map, [operation] runs even on the first element.
  ///
  /// ```dart
  /// final longest = {'a': 'ant'};
  /// ['apple', 'bee'].groupingBy((word) => word[0]).reduceTo(
  ///   longest, (_, a, b) => a.length >= b.length ? a : b,
  /// ); // {a: apple, b: bee}
  /// ```
  ///
  /// @law reduceInto(destination, _source, keyOf, operation) &&
  ///   identical(result, destination)
  Map<K, T> reduceTo(
    Map<K, T> destination,
    T Function(K key, T accumulator, T element) operation,
  ) => aggregateTo(
    destination,
    (key, accumulator, element, first) =>
        first ? element : operation(key, accumulator as T, element),
  );

  /// Groups the elements by key and counts the elements of each group.
  ///
  /// ```dart
  /// ['apple', 'avocado', 'banana'].groupingBy((e) => e[0]).eachCount();
  /// // {a: 2, b: 1}
  /// ```
  ///
  /// ![Animated example of eachCount](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/eachCount.svg)
  ///
  /// @law result == frequencies(_source, keyOf)
  Map<K, int> eachCount() => eachCountTo({});

  /// Adds the count for each key to [destination] and returns it.
  /// Missing keys start at zero.
  ///
  /// ```dart
  /// final counts = {'red': 2};
  /// ['red', 'blue', 'red'].groupingBy((color) => color).eachCountTo(counts);
  /// // {red: 4, blue: 1}
  /// ```
  ///
  /// @law addFrequencies(destination, _source, keyOf) &&
  ///   identical(result, destination)
  Map<K, int> eachCountTo(Map<K, int> destination) {
    final records = storesRecords<K>();
    for (final element in _source) {
      final key = keyOf(element);
      put(destination, key, (destination[key] ?? 0) + 1, records: records);
    }
    return destination;
  }
}
