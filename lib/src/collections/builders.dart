import 'dart:collection';

/// Builds an unmodifiable list by filling a mutable one inside
/// [builderAction].
///
/// For simple cases a collection literal with `if` and `for` elements is
/// enough; `buildList` helps when the logic needs statements.
///
/// ```dart
/// final List<int> fibonacci = buildList((list) {
///   list.addAll([1, 1]);
///   while (list.length < 6) {
///     list.add(list[list.length - 1] + list[list.length - 2]);
///   }
/// }); // [1, 1, 2, 3, 5, 8]
/// ```
///
/// @ensures calls(builderAction) == 1
///
/// @law result == frozenSnapshot(emptyList(), builderAction)
List<E> buildList<E>(void Function(List<E> list) builderAction) {
  final list = <E>[];
  builderAction(list);
  return List.unmodifiable(list);
}

/// Builds an unmodifiable set by filling a mutable one inside
/// [builderAction].
///
/// The set keeps the order in which elements were added.
///
/// ```dart
/// final Set<String> tags = buildSet((set) {
///   set.add('dart');
///   set.addAll(['kotlin', 'dart']);
/// }); // {dart, kotlin}
/// ```
///
/// @ensures calls(builderAction) == 1
///
/// @law result == frozenSnapshot(emptySet(), builderAction)
Set<E> buildSet<E>(void Function(Set<E> set) builderAction) {
  final set = <E>{};
  builderAction(set);
  return Set.unmodifiable(set);
}

/// Builds an unmodifiable map by filling a mutable one inside
/// [builderAction].
///
/// The map keeps the order in which keys were added.
///
/// ```dart
/// final Map<String, int> lengths = buildMap((map) {
///   for (final word in ['fig', 'pear']) {
///     map[word] = word.length;
///   }
/// }); // {fig: 3, pear: 4}
/// ```
///
/// @ensures calls(builderAction) == 1
///
/// @law result == frozenSnapshot(emptyMap(), builderAction)
Map<K, V> buildMap<K, V>(void Function(Map<K, V> map) builderAction) {
  final map = <K, V>{};
  builderAction(map);
  // Copying with a literal is several times faster than `Map.unmodifiable`.
  return UnmodifiableMapView({...map});
}
