import 'dart:collection';
import 'dart:math';

import '../comparisons.dart';

/// Generator shared by `random` and `randomOrNull` when none is supplied.
final Random defaultRandom = Random();

/// The error thrown when an element is requested from an empty collection.
StateError noElement() => StateError('No element');

/// Returns [iterable] itself when it is already a list, or a copy otherwise.
List<T> asList<T>(Iterable<T> iterable) =>
    iterable is List<T> ? iterable : iterable.toList(growable: false);

/// Returns [iterable] itself when it holds its elements, or a list of them when
/// it may compute them again each time it is read.
Iterable<T> asHeld<T>(Iterable<T> iterable) =>
    iterable is List<T> || iterable is Set<T> || iterable is Queue<T>
    ? iterable
    : iterable.toList(growable: false);

/// Returns [n], or [length] when [n] is larger.
///
/// Throws an [ArgumentError] when [n] is negative.
int countWithin(int length, int n) {
  if (n < 0) throw ArgumentError.value(n, 'n', 'Must not be negative');
  return min(n, length);
}

/// Returns the results of calling [window] with the start and the end of each
/// window of [size] that slides over [length] elements by [step].
///
/// The windows at the end that have fewer elements count only when [partial]
/// is `true`. Throws an [ArgumentError] when [size] or [step] is not positive.
List<R> windowsOf<R>(
  int length,
  R Function(int start, int end) window, {
  required int size,
  required int step,
  required bool partial,
}) {
  if (size <= 0) {
    throw ArgumentError.value(size, 'size', 'Must be greater than zero');
  }
  if (step <= 0) {
    throw ArgumentError.value(step, 'step', 'Must be greater than zero');
  }
  final windows = <R>[];
  for (var start = 0; start < length; start += step) {
    // `start + size <= length` would overflow for the largest size.
    final left = length - start;
    if (size > left && !partial) break;
    windows.add(window(start, start + min(size, left)));
  }
  return windows;
}

/// The length of the runs that [stableSort] sorts by insertion.
const _runLength = 16;

/// Sorts [list] in place and keeps equal elements in their original order,
/// which `List.sort` does not promise.
///
/// This is a merge sort: it sorts short runs by insertion, then merges
/// neighbouring runs until one is left. The list is changed only at the end,
/// so it stays as it was when [comparator] throws.
///
/// It is one long function that swaps its two lists through a third variable on
/// purpose. Splitting it up, or swapping with a record, made the compiled code
/// up to 40% slower.
void stableSort<T>(List<T> list, Comparator<T> comparator) {
  final length = list.length;
  if (length < 2) return;

  var source = list.toList(growable: false);
  for (var start = 0; start < length; start += _runLength) {
    final end = min(start + _runLength, length);
    for (var next = start + 1; next < end; next++) {
      final element = source[next];
      var hole = next;
      while (hole > start && comparator(source[hole - 1], element) > 0) {
        source[hole] = source[hole - 1];
        hole--;
      }
      source[hole] = element;
    }
  }

  if (length > _runLength) {
    var target = source.toList(growable: false);
    for (var width = _runLength; width < length; width *= 2) {
      for (var start = 0; start < length; start += 2 * width) {
        final middle = min(start + width, length);
        final end = min(middle + width, length);
        var left = start;
        var right = middle;
        var next = start;
        // Skip the merge when there is no second run, or both are in order.
        if (middle < end &&
            comparator(source[middle - 1], source[middle]) > 0) {
          while (left < middle && right < end) {
            // On a tie take the element of the left run: it came first.
            if (comparator(source[left], source[right]) <= 0) {
              target[next++] = source[left++];
            } else {
              target[next++] = source[right++];
            }
          }
        }
        // Copy what is left of either run.
        target.setRange(next, next += middle - left, source, left);
        target.setRange(next, end, source, right);
      }
      final merged = target;
      target = source;
      source = merged;
    }
  }
  list.setAll(0, source);
}

/// Sorts [list] in place by the value of [selector], as [stableSort] does.
///
/// [selector] is called once for each element, in order.
void stableSortBy<T, R extends Comparable<Object?>>(
  List<T> list,
  R? Function(T element) selector, {
  bool descending = false,
}) {
  if (list.length < 2) {
    // Even a single element has a key. The selector can have effects or throw.
    if (list.isNotEmpty) selector(list.first);
    return;
  }
  final elements = list.toList(growable: false);
  final keys = [for (final element in elements) selector(element)];
  final order = List<int>.generate(elements.length, itself, growable: false);
  stableSort<int>(
    order,
    descending
        ? (a, b) => compareValues<Comparable<Object?>>(keys[b], keys[a])
        : (a, b) => compareValues<Comparable<Object?>>(keys[a], keys[b]),
  );
  for (var index = 0; index < order.length; index++) {
    list[index] = elements[order[index]];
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
bool isGreater(Comparable<Object?> candidate, Comparable<Object?> best) =>
    best.compareTo(candidate) < 0;

/// Whether [candidate] is strictly less than [best].
bool isLess(Comparable<Object?> candidate, Comparable<Object?> best) =>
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
