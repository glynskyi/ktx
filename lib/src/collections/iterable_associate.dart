import 'grouping.dart';
import 'internal.dart';

/// Kotlin-style functions that build maps from an [Iterable].
///
/// Every returned map keeps the iteration order of the original collection.
extension KtxIterableAssociate<T> on Iterable<T> {
  /// Returns a map with the key-value pairs produced by [transform] for each
  /// element.
  ///
  /// When several elements produce the same key, the last one wins.
  ///
  /// ```dart
  /// ['fig', 'pear'].associate((e) => (e[0], e.length)); // {f: 3, p: 4}
  /// ```
  ///
  /// @law result == lastByKey(map(transform))
  Map<K, V> associate<K, V>((K, V) Function(T element) transform) => {
    for (final (key, value) in map(transform)) key: value,
  };

  /// Returns a map with the elements indexed by the key that [keySelector]
  /// returns for each of them.
  ///
  /// When several elements have the same key, the last one wins.
  ///
  /// ```dart
  /// ['fig', 'pear'].associateBy((e) => e.length); // {3: fig, 4: pear}
  /// ```
  ///
  /// ![Animated example of associateBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/associateBy.svg)
  ///
  /// @law result == {for (final x in this) keySelector(x): x}
  Map<K, T> associateBy<K>(K Function(T element) keySelector) => {
    for (final element in this) keySelector(element): element,
  };

  /// Adds the elements to [destination], indexed by the key that [keySelector]
  /// returns for each of them, and returns it.
  ///
  /// When several elements have the same key, the last one wins.
  ///
  /// ```dart
  /// ['fig'].associateByTo({4: 'pear'}, (e) => e.length); // {4: pear, 3: fig}
  /// ```
  ///
  /// @law writeLastByKey(destination, this, keySelector) &&
  ///   identical(result, destination)
  Map<K, T> associateByTo<K>(
    Map<K, T> destination,
    K Function(T element) keySelector,
  ) {
    final records = storesRecords<K>() || storesRecords<T>();
    for (final element in this) {
      put(destination, keySelector(element), element, records: records);
    }
    return destination;
  }

  /// Returns a map with the elements as keys and the results of
  /// [valueSelector] as their values.
  ///
  /// When several elements are equal, the last one wins.
  ///
  /// ```dart
  /// ['fig', 'pear'].associateWith((e) => e.length); // {fig: 3, pear: 4}
  /// ```
  ///
  /// @law result == {for (final x in this) x: valueSelector(x)}
  Map<T, V> associateWith<V>(V Function(T element) valueSelector) => {
    for (final element in this) element: valueSelector(element),
  };

  /// Groups the elements by the key that [keySelector] returns for each of
  /// them.
  ///
  /// ```dart
  /// ['fig', 'pear', 'kiwi'].groupBy((e) => e.length);
  /// // {3: [fig], 4: [pear, kiwi]}
  /// ```
  ///
  /// ![Animated example of groupBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/groupBy.svg)
  ///
  /// @law result == orderedGroups(this, keySelector)
  Map<K, List<T>> groupBy<K>(K Function(T element) keySelector) =>
      groupByTo({}, keySelector);

  /// Groups the elements by the key that [keySelector] returns for each of
  /// them, adds the groups to [destination] and returns it.
  ///
  /// ```dart
  /// final byLength = {3: ['fig']};
  /// ['pear', 'nut'].groupByTo(byLength, (e) => e.length);
  /// // {3: [fig, nut], 4: [pear]}
  /// ```
  ///
  /// @law appendGroups(destination, this, keySelector) &&
  ///   identical(result, destination)
  Map<K, List<T>> groupByTo<K>(
    Map<K, List<T>> destination,
    K Function(T element) keySelector,
  ) {
    final records = storesRecords<T>();
    for (final element in this) {
      final group = destination[keySelector(element)] ??= [];
      push(group, element, records: records);
    }
    return destination;
  }

  /// Creates a [Grouping] of the elements by the key that [keySelector]
  /// returns for each of them, to be folded later without building the groups.
  ///
  /// ```dart
  /// ['apple', 'avocado', 'banana'].groupingBy((e) => e[0]).eachCount();
  /// // {a: 2, b: 1}
  /// ```
  ///
  /// @law result == lazyGroups(this, keySelector)
  Grouping<T, K> groupingBy<K>(K Function(T element) keySelector) =>
      Grouping(this, keySelector);
}
