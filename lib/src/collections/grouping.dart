import 'internal.dart';

/// A source of elements together with a function that gives the key of each
/// element, as in Kotlin's `Grouping`.
///
/// Created by `groupingBy`. Unlike `groupBy` it does not build the groups in
/// memory: each operation folds the elements of a group as it goes.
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
  ) {
    final records = storesRecords<K>() || storesRecords<R>();
    final result = <K, R>{};
    for (final element in _source) {
      final key = keyOf(element);
      final accumulator = result[key];
      final first = accumulator == null && !result.containsKey(key);
      final value = operation(key, accumulator, element, first);
      put(result, key, value, records: records);
    }
    return result;
  }

  /// Groups the elements by key and folds each group, starting with
  /// [initialValue].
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
  ) => aggregate(
    (_, accumulator, element, first) =>
        operation(first ? initialValue : accumulator as R, element),
  );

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
      aggregate(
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
  Map<K, int> eachCount() {
    final records = storesRecords<K>();
    final result = <K, int>{};
    for (final element in _source) {
      final key = keyOf(element);
      put(result, key, (result[key] ?? 0) + 1, records: records);
    }
    return result;
  }
}
