import 'dart:math';

/// Generator shared by `random` and `randomOrNull` when none is supplied.
final Random defaultRandom = Random();

/// The error thrown when an element is requested from an empty collection.
StateError noElement() => StateError('No element');

/// Returns [iterable] itself when it is already a list, or a copy otherwise.
List<T> asList<T>(Iterable<T> iterable) =>
    iterable is List<T> ? iterable : iterable.toList(growable: false);

/// Sorts [list] in place with a stable algorithm.
///
/// `List.sort` does not promise to keep equal elements in their original
/// order, so every element is paired with its position and ties are broken on
/// that position.
void stableSort<T>(List<T> list, Comparator<T> comparator) {
  if (list.length < 2) return;
  final decorated = list.indexed.toList(growable: false)
    ..sort(
      (a, b) => switch (comparator(a.$2, b.$2)) {
        0 => a.$1.compareTo(b.$1),
        final result => result,
      },
    );
  for (final (position, (_, element)) in decorated.indexed) {
    list[position] = element;
  }
}

/// Walks the rest of [iterator], which must already be positioned on its first
/// element, and returns the preferred element together with its key.
///
/// A later element replaces the current best only when [isBetter] says so,
/// which means the first of several equally good elements wins.
(T, R) bestOf<T, R>(
  Iterator<T> iterator,
  R Function(T element) selector,
  bool Function(R candidate, R best) isBetter,
) {
  var best = iterator.current;
  var bestKey = selector(best);
  while (iterator.moveNext()) {
    final candidate = iterator.current;
    final candidateKey = selector(candidate);
    if (isBetter(candidateKey, bestKey)) {
      best = candidate;
      bestKey = candidateKey;
    }
  }
  return (best, bestKey);
}

/// Whether [candidate] is strictly greater than [best].
bool isGreater(Comparable<Object> candidate, Comparable<Object> best) =>
    best.compareTo(candidate) < 0;

/// Whether [candidate] is strictly less than [best].
bool isLess(Comparable<Object> candidate, Comparable<Object> best) =>
    best.compareTo(candidate) > 0;

/// Whether each of [values] is not greater than the next one according to
/// [comparator].
bool isOrdered<T>(Iterable<T> values, Comparator<T> comparator) {
  final iterator = values.iterator;
  if (!iterator.moveNext()) return true;
  var previous = iterator.current;
  while (iterator.moveNext()) {
    final current = iterator.current;
    if (comparator(previous, current) > 0) return false;
    previous = current;
  }
  return true;
}

/// Returns [value] itself.
T itself<T>(T value) => value;
