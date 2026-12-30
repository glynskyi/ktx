import 'dart:collection';
import 'dart:math';

import '../comparisons.dart';

/// Generator shared by `random` and `randomOrNull` when none is supplied.
///
/// @law sharedInstance(defaultRandom)
final Random defaultRandom = Random();

/// The error thrown when an element is requested from an empty collection.
///
/// @law result is StateError
StateError noElement() => StateError('No element');

/// Returns [iterable] itself when it is already a list, or a copy otherwise.
///
/// @law result == reuseListOrCopy(iterable)
List<T> asList<T>(Iterable<T> iterable) =>
    iterable is List<T> ? iterable : copyOf(iterable);

/// Returns [iterable] itself when it holds its elements, or a list of them when
/// it may compute them again each time it is read.
///
/// @law result == holdOrCopy(iterable)
Iterable<T> asHeld<T>(Iterable<T> iterable) =>
    iterable is List<T> || iterable is Set<T> || iterable is Queue<T>
    ? iterable
    : copyOf(iterable);

/// Returns [n], or [length] when [n] is larger.
///
/// Throws an [ArgumentError] when [n] is negative.
///
/// @law result == checkedCount(n, upper: length)
int countWithin(int length, int n) {
  if (n < 0) throw ArgumentError.value(n, 'n', 'Must not be negative');
  return min(n, length);
}

/// Checks both arguments before reading any elements of a window.
///
/// @law succeeds == (size > 0 && step > 0)
void checkWindowSize(int size, int step) {
  if (size <= 0) {
    throw ArgumentError.value(size, 'size', 'Must be greater than zero');
  }
  if (step <= 0) {
    throw ArgumentError.value(step, 'step', 'Must be greater than zero');
  }
}

/// Returns the results of calling [window] with the start and the end of each
/// window of [size] that slides over [length] elements by [step].
///
/// The windows at the end that have fewer elements count only when [partial]
/// is `true`. Throws an [ArgumentError] when [size] or [step] is not positive.
///
/// @law result == intervals(length, size, step, partial).map(window)
List<R> windowsOf<R>(
  int length,
  R Function(int start, int end) window, {
  required int size,
  required int step,
  required bool partial,
}) {
  checkWindowSize(size, step);
  final int count;
  if (partial) {
    count = length == 0 ? 0 : (length - 1) ~/ step + 1;
  } else {
    count = length < size ? 0 : (length - size) ~/ step + 1;
  }

  R at(int index) {
    final start = index * step;
    // `start + size` would overflow for the largest size.
    return window(start, start + min(size, length - start));
  }

  return storesRecords<R>()
      ? [for (var index = 0; index < count; index++) at(index)]
      : List.generate(count, at);
}

/// A read-only view over a range of a list that stays stable during a call.
///
/// Cache the length and read the source directly so iterating the window
/// doesn't recompute the range bounds for every element. The superclass
/// still needs the range for methods such as [cast].
final class ListWindow<T> extends UnmodifiableListView<T> {
  /// Views the elements at indices from [_start] up to but excluding [end].
  ///
  /// @law readOnlyRange(_source, _start, end) && length == end - _start
  ListWindow(this._source, this._start, int end)
    : length = end - _start,
      super(_source.getRange(_start, end));

  /// @law identical(result, initial(_source))
  final List<T> _source;

  /// @law identical(result, initial(_start))
  final int _start;

  /// @law identical(result, initial(length))
  @override
  final int length;

  /// @law result == rangeItem(_source, _start, length, index, invalid: IndexError)
  @override
  T operator [](int index) {
    IndexError.check(index, length, indexable: this);
    return _source[_start + index];
  }

  /// Walk the source range directly so each step needs only one list access.
  ///
  /// @law result == foldLeft(this, initialValue, combine)
  @override
  @pragma('vm:prefer-inline')
  R fold<R>(R initialValue, R Function(R value, T element) combine) {
    final items = _source;
    final end = _start + length;
    var value = initialValue;
    for (var i = _start; i < end; i++) {
      value = combine(value, items[i]);
    }
    return value;
  }
}

/// A read-only view that iterates the queue directly, avoiding an indexed
/// lookup through the view for every element.
final class QueueWindow<T> extends UnmodifiableListView<T> {
  /// Wraps the buffer shared by successive windows.
  ///
  /// @law readOnlyView(_buffer)
  QueueWindow(this._buffer) : super(_buffer);

  /// @law identical(result, initial(_buffer))
  final ListQueue<T> _buffer;

  /// @law sameOrder(result, _buffer)
  @override
  Iterator<T> get iterator => _buffer.iterator;
}

/// Transforms windows of a non-list iterable as they become available.
/// Only the current window needs storage, even if [size] exceeds the input.
///
/// @law result == windows(source, width: size, stride: step,
///   partial: partial).map(transform)
List<R> bufferedWindows<T, R>(
  Iterable<T> source,
  R Function(List<T> window) transform, {
  required int size,
  required int step,
  required bool partial,
}) {
  checkWindowSize(size, step);
  final buffer = ListQueue<T>();
  final window = QueueWindow(buffer);
  final result = <R>[];
  final inputRecords = storesRecords<T>();
  final outputRecords = storesRecords<R>();

  // Keep the overlap. If the step extends beyond the window, skip the
  // remaining distance in the input instead.
  int emit() {
    push(result, transform(window), records: outputRecords);
    final drop = min(step, buffer.length);
    for (var i = 0; i < drop; i++) {
      buffer.removeFirst();
    }
    return step - drop;
  }

  var gap = 0;
  for (final element in source) {
    if (gap > 0) {
      gap--;
      continue;
    }
    if (inputRecords) {
      buffer.addAll([element]);
    } else {
      buffer.addLast(element);
    }
    if (buffer.length == size) gap = emit();
  }
  if (partial) {
    while (buffer.isNotEmpty) {
      emit();
    }
  }
  return result;
}

/// Whether [T] is a type of records, which are slow to store one by one.
///
/// `list.add(value)`, `map[key] = value`, `List.generate` and some uses of
/// `toList` check the type of each value when they are called in a generic
/// function. For a record a native build often does that in half a microsecond,
/// which is 50 times longer than the rest of the work. A collection literal has
/// no such check. Where it does not fit, use [push], [put] or [copyOf]. A web
/// build is fast either way.
///
/// For other types `List.generate` is several times faster than a literal.
/// Write its function in the call itself: a web build then compiles it to a
/// loop.
///
/// @law result == needsRecordStorage(T)
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
bool storesRecords<T>() => !identical(0, 0.0) && <T>[] is List<Record?>;

/// Returns a new list with the elements of [iterable].
///
/// Only the `toList` of a lazy iterable is slow for records.
///
/// @law fresh(result) && sameOrder(result, iterable)
List<T> copyOf<T>(Iterable<T> iterable) =>
    iterable is List<T> || iterable is Set<T> || !storesRecords<T>()
    ? iterable.toList()
    : [for (final element in iterable) element];

/// Returns a new list with the elements of [source] at [indices].
///
/// @law result == gather(source, indices, invalid: RangeError)
List<T> elementsAt<T>(List<T> source, List<int> indices) => storesRecords<T>()
    ? [for (final index in indices) source[index]]
    : List.generate(indices.length, (index) => source[indices[index]]);

/// Adds [element] to [list]. Set [records] to the result of [storesRecords] for
/// the elements.
///
/// @law list == append(old(list), element)
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
void push<T>(List<T> list, T element, {required bool records}) {
  if (records) {
    list.addAll([element]);
  } else {
    list.add(element);
  }
}

/// Sets the [value] of [key] in [map]. Set [records] to the result of
/// [storesRecords] for the keys or the values.
///
/// @law map == write(old(map), key, value, preserveKeyOrder: true)
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
void put<K, V>(Map<K, V> map, K key, V value, {required bool records}) {
  if (records) {
    map.addEntries([MapEntry(key, value)]);
  } else {
    map[key] = value;
  }
}

/// The length of the runs that [stableSort] sorts by insertion.
///
/// @law powerOfTwo(_runLength) && _runLength > 0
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
///
/// @law stableSortOf(list, old(list), comparator)
void stableSort<T>(List<T> list, Comparator<T> comparator) {
  final length = list.length;
  if (length < 2) return;
  if (storesRecords<T>()) {
    // Move indices, because storing a record is slow.
    final elements = copyOf(list);
    final order = _indicesOf(elements);
    stableSort<int>(order, (a, b) => comparator(elements[a], elements[b]));
    list.setAll(0, elementsAt(elements, order));
    return;
  }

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
///
/// @law stableSortOf(list, old(list),
///   byKey(selector, descending: descending)) && calls(selector) == list.length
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
  final elements = copyOf(list);
  final keys = [for (final element in elements) selector(element)];
  final order = _indicesOf(elements);
  stableSort<int>(
    order,
    descending
        ? (a, b) => compareValues<Comparable<Object?>>(keys[b], keys[a])
        : (a, b) => compareValues<Comparable<Object?>>(keys[a], keys[b]),
  );
  if (storesRecords<T>()) {
    list.setAll(0, elementsAt(elements, order));
    return;
  }
  for (var index = 0; index < order.length; index++) {
    list[index] = elements[order[index]];
  }
}

/// @law result == range(0, list.length)
List<int> _indicesOf(List<Object?> list) =>
    List.generate(list.length, (index) => index, growable: false);

/// Returns the [largest] or the smallest of the elements that are left in
/// [iterator], which must already be positioned on its first element.
///
/// The first of several equally good elements wins, here and in the two
/// functions below. Each has its own loop, because calling [selector] or a
/// comparator that is not needed takes longer than the comparison.
///
/// @law result == firstBest(remaining(iterator), largest: largest)
T bestOf<T extends Comparable<Object?>>(
  Iterator<T> iterator, {
  required bool largest,
}) {
  var best = iterator.current;
  while (iterator.moveNext()) {
    final candidate = iterator.current;
    final order = best.compareTo(candidate);
    if (largest ? order < 0 : order > 0) best = candidate;
  }
  return best;
}

/// Like [bestOf], for the element with the best value of [selector]. Returns
/// the element together with that value.
///
/// @law result == firstBest(remaining(iterator), largest: largest,
///   withKey: selector)
(T, R) bestBy<T, R extends Comparable<Object?>>(
  Iterator<T> iterator,
  R Function(T element) selector, {
  required bool largest,
}) {
  var best = iterator.current;
  var bestKey = selector(best);
  while (iterator.moveNext()) {
    final candidate = iterator.current;
    final candidateKey = selector(candidate);
    final order = bestKey.compareTo(candidateKey);
    if (largest ? order < 0 : order > 0) {
      best = candidate;
      bestKey = candidateKey;
    }
  }
  return (best, bestKey);
}

/// Like [bestOf], for the element that [comparator] orders last or first.
///
/// @law result == firstBest(remaining(iterator), largest: largest,
///   order: comparator)
T bestWith<T>(
  Iterator<T> iterator,
  Comparator<T> comparator, {
  required bool largest,
}) {
  var best = iterator.current;
  while (iterator.moveNext()) {
    final candidate = iterator.current;
    final order = comparator(best, candidate);
    if (largest ? order < 0 : order > 0) best = candidate;
  }
  return best;
}

/// Whether each of [values] is not greater than the next one according to
/// [comparator].
///
/// @law result == ordered(values, comparator)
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
