import 'dart:math';

import '../meta.dart';
import 'internal.dart';

/// Kotlin-style transformations of an [Iterable].
///
/// Like their Kotlin counterparts these are eager: each returns a new
/// collection and leaves the receiver untouched.
extension KtxIterableTransform<T> on Iterable<T> {
  /// Returns a list with only the non-null results of applying [transform] to
  /// each element.
  ///
  /// ```dart
  /// ['1', 'x', '3'].mapNotNull(int.tryParse); // [1, 3]
  /// ```
  ///
  /// ![Animated example of mapNotNull](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/mapNotNull.svg)
  List<R> mapNotNull<R extends Object>(R? Function(T element) transform) => [
    for (final element in this) ?transform(element),
  ];

  /// Applies [transform] to each element and appends only the non-null results
  /// to [destination], which is returned.
  ///
  /// ```dart
  /// ['2', 'x'].mapNotNullTo([1], int.tryParse); // [1, 2]
  /// ```
  List<R> mapNotNullTo<R>(
    List<R> destination,
    R? Function(T element) transform,
  ) {
    for (final element in this) {
      if (transform(element) case final result?) destination.add(result);
    }
    return destination;
  }

  /// Returns a list with the elements that do not satisfy [predicate].
  ///
  /// ```dart
  /// [1, 2, 3, 4].filterNot((e) => e.isEven); // [1, 3]
  /// ```
  ///
  /// ![Animated example of filterNot](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/filterNot.svg)
  @useResult
  List<T> filterNot(bool Function(T element) predicate) => [
    for (final element in this)
      if (!predicate(element)) element,
  ];

  /// Returns a list of pairs built from the elements of this collection and
  /// [other] with the same index.
  ///
  /// The result has the length of the shorter collection.
  ///
  /// ```dart
  /// ['Ann', 'Bob'].zip([31, 27]); // [(Ann, 31), (Bob, 27)]
  ///
  /// for (final (name, age) in ['Ann', 'Bob'].zip([31, 27])) {
  ///   print('$name is $age'); // Ann is 31, Bob is 27
  /// }
  /// ```
  ///
  /// ![Animated example of zip](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/zip.svg)
  List<(T, R)> zip<R>(Iterable<R> other) => zipWith(other, (a, b) => (a, b));

  /// Returns a list of values built by applying [transform] to the elements of
  /// this collection and [other] with the same index.
  ///
  /// The result has the length of the shorter collection.
  ///
  /// ```dart
  /// [1, 2, 3].zipWith([10, 20], (a, b) => a + b); // [11, 22]
  /// ```
  List<V> zipWith<R, V>(Iterable<R> other, V Function(T a, R b) transform) {
    final first = iterator;
    final second = other.iterator;
    final result = <V>[];
    while (first.moveNext() && second.moveNext()) {
      result.add(transform(first.current, second.current));
    }
    return result;
  }

  /// Returns a list of pairs of each two adjacent elements.
  ///
  /// The result is empty when this collection has fewer than two elements.
  ///
  /// ```dart
  /// [1, 2, 3].zipWithNext(); // [(1, 2), (2, 3)]
  /// ```
  ///
  /// ![Animated example of zipWithNext](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/zipWithNext.svg)
  List<(T, T)> zipWithNext() {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return [];
    final result = <(T, T)>[];
    var current = iterator.current;
    while (iterator.moveNext()) {
      final next = iterator.current;
      result.add((current, next));
      current = next;
    }
    return result;
  }

  /// Splits this collection into lists of at most [size] elements.
  ///
  /// The last list may have fewer elements than [size]. Throws an
  /// [ArgumentError] when [size] is not positive.
  ///
  /// ```dart
  /// [1, 2, 3, 4, 5].chunked(2); // [[1, 2], [3, 4], [5]]
  /// ```
  ///
  /// ![Animated example of chunked](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/chunked.svg)
  List<List<T>> chunked(int size) =>
      windowed(size, step: size, partialWindows: true);

  /// Returns a list of snapshots of a window of the given [size] sliding along
  /// this collection with the given [step].
  ///
  /// Trailing windows with fewer than [size] elements are dropped unless
  /// [partialWindows] is `true`. Throws an [ArgumentError] when [size] or
  /// [step] is not positive.
  ///
  /// ```dart
  /// [1, 2, 3, 4].windowed(2); // [[1, 2], [2, 3], [3, 4]]
  /// [1, 2, 3, 4].windowed(3, step: 2, partialWindows: true); // [[1, 2, 3], [3, 4]]
  /// ```
  ///
  /// ![Animated example of windowed](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/windowed.svg)
  List<List<T>> windowed(
    int size, {
    int step = 1,
    bool partialWindows = false,
  }) {
    final source = asList(this);
    return windowsOf(
      source.length,
      source.sublist,
      size: size,
      step: step,
      partial: partialWindows,
    );
  }

  /// Splits this collection into a pair of lists: the elements that satisfy
  /// [predicate] and the elements that do not.
  ///
  /// ```dart
  /// final (even, odd) = [1, 2, 3, 4].partition((e) => e.isEven);
  /// // ([2, 4], [1, 3])
  /// ```
  ///
  /// ![Animated example of partition](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/partition.svg)
  (List<T>, List<T>) partition(bool Function(T element) predicate) {
    final matching = <T>[];
    final rest = <T>[];
    for (final element in this) {
      (predicate(element) ? matching : rest).add(element);
    }
    return (matching, rest);
  }

  /// Returns a list with only the first element for each distinct key returned
  /// by [selector].
  ///
  /// ```dart
  /// ['apple', 'avocado', 'banana'].distinctBy((e) => e[0]); // [apple, banana]
  /// ```
  ///
  /// ![Animated example of distinctBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/distinctBy.svg)
  @useResult
  List<T> distinctBy<K>(K Function(T element) selector) {
    final seen = <K>{};
    return [
      for (final element in this)
        if (seen.add(selector(element))) element,
    ];
  }

  /// Like [Iterable.reduce], but returns `null` instead of throwing when this
  /// collection is empty.
  ///
  /// ```dart
  /// <int>[].reduceOrNull((a, b) => a + b); // null
  /// ```
  T? reduceOrNull(T Function(T accumulator, T element) operation) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    var accumulator = iterator.current;
    while (iterator.moveNext()) {
      accumulator = operation(accumulator, iterator.current);
    }
    return accumulator;
  }

  /// Returns a list with every successive accumulation value, starting with
  /// [initial].
  ///
  /// The result always has one more element than this collection.
  ///
  /// ```dart
  /// [1, 2, 3].runningFold(0, (sum, e) => sum + e); // [0, 1, 3, 6]
  /// ```
  ///
  /// ![Animated example of runningFold](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/runningFold.svg)
  List<R> runningFold<R>(
    R initial,
    R Function(R accumulator, T element) operation,
  ) {
    var accumulator = initial;
    return [
      accumulator,
      for (final element in this) accumulator = operation(accumulator, element),
    ];
  }

  /// The same as [runningFold].
  ///
  /// ```dart
  /// [1, 2, 3].scan(0, (sum, e) => sum + e); // [0, 1, 3, 6]
  /// ```
  List<R> scan<R>(R initial, R Function(R accumulator, T element) operation) =>
      runningFold(initial, operation);

  /// Returns a list with every successive accumulation value, starting with
  /// the first element.
  ///
  /// The result has as many elements as this collection.
  ///
  /// ```dart
  /// [1, 2, 3].runningReduce((sum, e) => sum + e); // [1, 3, 6]
  /// ```
  List<T> runningReduce(T Function(T accumulator, T element) operation) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return [];
    var accumulator = iterator.current;
    final result = [accumulator];
    while (iterator.moveNext()) {
      accumulator = operation(accumulator, iterator.current);
      result.add(accumulator);
    }
    return result;
  }

  /// Calls [action] on each element and returns this collection.
  ///
  /// A list or a set returns itself with its own type. A lazy iterable, such as
  /// the result of [Iterable.map], is computed once and returned as a list.
  ///
  /// ```dart
  /// [1, 2].map((e) => e * 2).onEach(print).toList(); // 2, 4
  /// ```
  Iterable<T> onEach(void Function(T element) action) {
    final elements = asHeld(this);
    elements.forEach(action);
    return elements;
  }

  /// Returns this collection, or the result of [defaultValue] when it is
  /// empty.
  ///
  /// A list or a set takes and returns its own type.
  ///
  /// ```dart
  /// <String>[].ifEmpty(() => ['none']); // [none]
  /// ```
  Iterable<T> ifEmpty(Iterable<T> Function() defaultValue) =>
      isEmpty ? defaultValue() : this;
}

/// Kotlin-style functions that pass the index of each element along with
/// the element.
extension KtxIterableIndexed<T> on Iterable<T> {
  /// Returns a list with the results of applying [transform] to each element
  /// and its index.
  ///
  /// ```dart
  /// ['a', 'b'].mapIndexed((index, e) => '$index$e'); // [0a, 1b]
  /// ```
  ///
  /// ![Animated example of mapIndexed](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/mapIndexed.svg)
  List<R> mapIndexed<R>(R Function(int index, T element) transform) => [
    for (final (index, element) in indexed) transform(index, element),
  ];

  /// Applies [transform] to each element and its index and appends the results
  /// to [destination], which is returned.
  ///
  /// ```dart
  /// ['b', 'c'].mapIndexedTo(['a'], (index, e) => '$index$e'); // [a, 0b, 1c]
  /// ```
  List<R> mapIndexedTo<R>(
    List<R> destination,
    R Function(int index, T element) transform,
  ) {
    for (final (index, element) in indexed) {
      destination.add(transform(index, element));
    }
    return destination;
  }

  /// Returns a list with only the non-null results of applying [transform] to
  /// each element and its index.
  ///
  /// ```dart
  /// ['a', 'b', 'c'].mapIndexedNotNull((i, e) => i.isEven ? e : null); // [a, c]
  /// ```
  List<R> mapIndexedNotNull<R extends Object>(
    R? Function(int index, T element) transform,
  ) => [for (final (index, element) in indexed) ?transform(index, element)];

  /// Returns a single list with all elements produced by applying [transform]
  /// to each element and its index.
  ///
  /// ```dart
  /// ['a', 'b'].flatMapIndexed((i, e) => List.filled(i + 1, e)); // [a, b, b]
  /// ```
  List<R> flatMapIndexed<R>(
    Iterable<R> Function(int index, T element) transform,
  ) => [for (final (index, element) in indexed) ...transform(index, element)];

  /// Returns a list with the elements that satisfy [predicate], which also
  /// receives the index of each element.
  ///
  /// ```dart
  /// ['a', 'b', 'c'].filterIndexed((index, _) => index != 1); // [a, c]
  /// ```
  @useResult
  List<T> filterIndexed(bool Function(int index, T element) predicate) => [
    for (final (index, element) in indexed)
      if (predicate(index, element)) element,
  ];

  /// Calls [action] on each element together with its index.
  ///
  /// ```dart
  /// ['a', 'b'].forEachIndexed((index, e) => print('$index: $e')); // 0: a, 1: b
  /// ```
  void forEachIndexed(void Function(int index, T element) action) {
    for (final (index, element) in indexed) {
      action(index, element);
    }
  }

  /// Calls [action] on each element together with its index and returns this
  /// collection.
  ///
  /// A list or a set returns itself with its own type. A lazy iterable, such as
  /// the result of [Iterable.map], is computed once and returned as a list.
  ///
  /// ```dart
  /// ['a', 'b'].onEachIndexed((index, e) => print('$index: $e')); // 0: a, 1: b
  /// ```
  Iterable<T> onEachIndexed(void Function(int index, T element) action) {
    final elements = asHeld(this);
    for (final (index, element) in elements.indexed) {
      action(index, element);
    }
    return elements;
  }

  /// Accumulates a value starting with [initial] and applying [operation] from
  /// left to right to the current accumulator, each element and its index.
  ///
  /// ```dart
  /// [10, 20].foldIndexed(0, (index, sum, e) => sum + index * e); // 20
  /// ```
  R foldIndexed<R>(
    R initial,
    R Function(int index, R accumulator, T element) operation,
  ) {
    var accumulator = initial;
    for (final (index, element) in indexed) {
      accumulator = operation(index, accumulator, element);
    }
    return accumulator;
  }

  /// Accumulates a value starting with the first element and applying
  /// [operation] from left to right to the current accumulator, each following
  /// element and its index.
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// [1, 2, 3].reduceIndexed((index, sum, e) => sum + index * e); // 9
  /// ```
  T reduceIndexed(T Function(int index, T accumulator, T element) operation) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) throw noElement();
    return _reduceIndexed(iterator, operation);
  }

  /// Like [reduceIndexed], but returns `null` instead of throwing when this
  /// collection is empty.
  ///
  /// ```dart
  /// <int>[].reduceIndexedOrNull((index, sum, e) => sum + index * e); // null
  /// ```
  T? reduceIndexedOrNull(
    T Function(int index, T accumulator, T element) operation,
  ) {
    final iterator = this.iterator;
    return iterator.moveNext() ? _reduceIndexed<T>(iterator, operation) : null;
  }

  /// Returns a list with every successive accumulation value, starting with
  /// [initial]. The [operation] also receives the index of each element.
  ///
  /// The result always has one more element than this collection.
  ///
  /// ```dart
  /// ['a', 'b'].runningFoldIndexed('', (index, text, e) => '$text$index$e');
  /// // [, 0a, 0a1b]
  /// ```
  List<R> runningFoldIndexed<R>(
    R initial,
    R Function(int index, R accumulator, T element) operation,
  ) {
    var accumulator = initial;
    return [
      accumulator,
      for (final (index, element) in indexed)
        accumulator = operation(index, accumulator, element),
    ];
  }

  /// The same as [runningFoldIndexed].
  ///
  /// ```dart
  /// [5, 5, 5].scanIndexed(0, (index, sum, e) => sum + index * e); // [0, 0, 5, 15]
  /// ```
  List<R> scanIndexed<R>(
    R initial,
    R Function(int index, R accumulator, T element) operation,
  ) => runningFoldIndexed(initial, operation);

  /// Returns a list with every successive accumulation value, starting with
  /// the first element. The [operation] also receives the index of each
  /// following element.
  ///
  /// The result has as many elements as this collection.
  ///
  /// ```dart
  /// [1, 2, 3].runningReduceIndexed((index, sum, e) => sum + index * e); // [1, 3, 9]
  /// ```
  List<T> runningReduceIndexed(
    T Function(int index, T accumulator, T element) operation,
  ) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return [];
    var accumulator = iterator.current;
    final result = [accumulator];
    for (var index = 1; iterator.moveNext(); index++) {
      accumulator = operation(index, accumulator, iterator.current);
      result.add(accumulator);
    }
    return result;
  }
}

/// Kotlin-style random access to the elements of an [Iterable].
extension KtxIterableRandom<T> on Iterable<T> {
  /// Returns a new list with the elements of this collection in random order.
  ///
  /// ```dart
  /// [1, 2, 3].shuffled(Random(42));
  /// ```
  @useResult
  List<T> shuffled([Random? random]) => toList()..shuffle(random);

  /// Returns a random element.
  ///
  /// Throws a [StateError] when this collection is empty.
  ///
  /// ```dart
  /// ['heads', 'tails'].random();
  /// ```
  T random([Random? random]) {
    final source = asList(this);
    if (source.isEmpty) throw noElement();
    return source[(random ?? defaultRandom).nextInt(source.length)];
  }

  /// Returns a random element, or `null` when this collection is empty.
  ///
  /// ```dart
  /// <String>[].randomOrNull(); // null
  /// ```
  T? randomOrNull([Random? random]) {
    final source = asList(this);
    if (source.isEmpty) return null;
    return source[(random ?? defaultRandom).nextInt(source.length)];
  }
}

/// Kotlin-style functions of a [Set] that return the set itself.
extension KtxSet<T> on Set<T> {
  /// Calls [action] on each element and returns this set.
  ///
  /// ```dart
  /// final Set<int> same = {1, 2}.onEach(print); // {1, 2}
  /// ```
  Set<T> onEach(void Function(T element) action) {
    forEach(action);
    return this;
  }

  /// Calls [action] on each element together with its index and returns this
  /// set.
  ///
  /// ```dart
  /// final letters = {'a', 'b'}.onEachIndexed((index, e) => print('$index: $e'));
  /// // {a, b}
  /// ```
  Set<T> onEachIndexed(void Function(int index, T element) action) {
    for (final (index, element) in indexed) {
      action(index, element);
    }
    return this;
  }

  /// Returns this set, or the result of [defaultValue] when it is empty.
  ///
  /// ```dart
  /// <String>{}.ifEmpty(() => {'none'}); // {none}
  /// ```
  Set<T> ifEmpty(Set<T> Function() defaultValue) =>
      isEmpty ? defaultValue() : this;
}

/// Functions for a collection of collections.
extension KtxIterableOfIterables<T> on Iterable<Iterable<T>> {
  /// Returns a single list with all elements of all nested collections.
  ///
  /// ```dart
  /// [[1, 2], [3]].flatten(); // [1, 2, 3]
  /// ```
  ///
  /// ![Animated example of flatten](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/flatten.svg)
  @useResult
  List<T> flatten() => [for (final elements in this) ...elements];
}

/// Functions for a collection of pairs.
extension KtxIterableOfPairs<A, B> on Iterable<(A, B)> {
  /// Returns a pair of lists: the first values of every pair and the second
  /// values of every pair.
  ///
  /// ```dart
  /// final (names, ages) = [('Ann', 31), ('Bob', 27)].unzip();
  /// // ([Ann, Bob], [31, 27])
  /// ```
  ///
  /// ![Animated example of unzip](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/unzip.svg)
  (List<A>, List<B>) unzip() {
    final firsts = <A>[];
    final seconds = <B>[];
    for (final (first, second) in this) {
      firsts.add(first);
      seconds.add(second);
    }
    return (firsts, seconds);
  }

  /// Returns a map with the first value of every pair as a key and the second
  /// as its value.
  ///
  /// When several pairs share a key, the last one wins.
  ///
  /// ```dart
  /// [('a', 1), ('b', 2)].toMap(); // {a: 1, b: 2}
  /// ```
  Map<A, B> toMap() => {for (final (key, value) in this) key: value};
}

/// Functions for a collection of map entries.
extension KtxIterableOfEntries<K, V> on Iterable<MapEntry<K, V>> {
  /// Returns a map with these entries.
  ///
  /// When several entries share a key, the last one wins.
  ///
  /// ```dart
  /// final prices = {'tea': 3, 'soup': 7, 'cake': 4};
  /// prices.entries.where((e) => e.value < 5).toMap(); // {tea: 3, cake: 4}
  /// ```
  Map<K, V> toMap() => Map.fromEntries(this);
}

/// Functions for an [Iterable] that may be `null`.
extension KtxNullableIterable<T> on Iterable<T>? {
  /// Returns this collection, or an empty one when it is `null`.
  ///
  /// ```dart
  /// Iterable<int>? ids;
  /// ids.orEmpty().length; // 0
  /// ```
  Iterable<T> orEmpty() => this ?? Iterable<T>.empty();

  /// Whether this collection is `null` or has no elements.
  ///
  /// ```dart
  /// List<int>? ids;
  /// ids.isNullOrEmpty(); // true
  /// ```
  bool isNullOrEmpty() => this?.isEmpty ?? true;
}

/// Functions for a [Set] that may be `null`.
extension KtxNullableSet<T> on Set<T>? {
  /// Returns this set, or an empty one when it is `null`.
  ///
  /// ```dart
  /// Set<int>? ids;
  /// ids.orEmpty().length; // 0
  /// ```
  Set<T> orEmpty() => this ?? <T>{};
}

/// Reduces what is left of [iterator], which must already be positioned on its
/// first element.
T _reduceIndexed<T>(
  Iterator<T> iterator,
  T Function(int index, T accumulator, T element) operation,
) {
  var accumulator = iterator.current;
  for (var index = 1; iterator.moveNext(); index++) {
    accumulator = operation(index, accumulator, iterator.current);
  }
  return accumulator;
}
