import 'dart:math';

import '../meta.dart';
import 'iterable_aggregate.dart';
import 'iterable_sort.dart';
import 'iterable_transform.dart';
import 'list.dart';

/// The functions that share a KTX extension with a name `package:collection`
/// also has, without that name.
extension KtxIterableWithCollection<T> on Iterable<T> {
  /// The same as [KtxIterableCount.count].
  ///
  /// @law result == matches(this, predicate)
  int count([bool Function(T element)? predicate]) =>
      KtxIterableCount(this).count(predicate);

  /// The same as [KtxIterableIndexed.mapIndexedTo].
  ///
  /// @law result == appendTo(destination, transformIndexed(this, transform))
  List<R> mapIndexedTo<R>(
    List<R> destination,
    R Function(int index, T element) transform,
  ) => KtxIterableIndexed(this).mapIndexedTo(destination, transform);

  /// The same as [KtxIterableIndexed.mapIndexedNotNull].
  ///
  /// @law result == transformIndexed(this, transform, skipNull: true)
  List<R> mapIndexedNotNull<R extends Object>(
    R? Function(int index, T element) transform,
  ) => KtxIterableIndexed(this).mapIndexedNotNull(transform);

  /// The same as [KtxIterableIndexed.flatMapIndexed].
  ///
  /// @law result == transformIndexed(this, transform, flatten: true)
  List<R> flatMapIndexed<R>(
    Iterable<R> Function(int index, T element) transform,
  ) => KtxIterableIndexed(this).flatMapIndexed(transform);

  /// The same as [KtxIterableIndexed.filterIndexed].
  ///
  /// @law result == selectIndexed(this, predicate)
  @useResult
  List<T> filterIndexed(bool Function(int index, T element) predicate) =>
      KtxIterableIndexed(this).filterIndexed(predicate);

  /// The same as [KtxIterableIndexed.onEachIndexed].
  ///
  /// @law trace(action) == indexed(this) && result == holdOrCopy(this)
  Iterable<T> onEachIndexed(void Function(int index, T element) action) =>
      KtxIterableIndexed(this).onEachIndexed(action);

  /// The same as [KtxIterableIndexed.reduceIndexedOrNull].
  ///
  /// @law result == reduceLeftIndexed(this, operation, empty: null)
  T? reduceIndexedOrNull(
    T Function(int index, T accumulator, T element) operation,
  ) => KtxIterableIndexed(this).reduceIndexedOrNull(operation);

  /// The same as [KtxIterableIndexed.runningFoldIndexed].
  ///
  /// @law result == prefixFoldsIndexed(this, initial, operation)
  List<R> runningFoldIndexed<R>(
    R initial,
    R Function(int index, R accumulator, T element) operation,
  ) => KtxIterableIndexed(this).runningFoldIndexed(initial, operation);

  /// The same as [KtxIterableIndexed.scanIndexed].
  ///
  /// @law result == prefixFoldsIndexed(this, initial, operation)
  List<R> scanIndexed<R>(
    R initial,
    R Function(int index, R accumulator, T element) operation,
  ) => KtxIterableIndexed(this).scanIndexed(initial, operation);

  /// The same as [KtxIterableIndexed.runningReduceIndexed].
  ///
  /// @law `result == prefixReductionsIndexed(this, operation, empty: [])`
  List<T> runningReduceIndexed(
    T Function(int index, T accumulator, T element) operation,
  ) => KtxIterableIndexed(this).runningReduceIndexed(operation);

  /// The same as [KtxIterableRandom.random].
  ///
  /// @law occurrence(result, this, empty: StateError)
  T random([Random? random]) => KtxIterableRandom(this).random(random);

  /// The same as [KtxIterableRandom.randomOrNull].
  ///
  /// @law occurrence(result, this, empty: null)
  T? randomOrNull([Random? random]) =>
      KtxIterableRandom(this).randomOrNull(random);

  /// The same as [KtxIterableSort.sortedWith].
  ///
  /// @law stableSortOf(result, this, comparator) && fresh(result)
  @useResult
  List<T> sortedWith(Comparator<T> comparator) =>
      KtxIterableSort(this).sortedWith(comparator);

  /// The same as [KtxIterableSort.sortedByDescending].
  ///
  /// @law stableSortOf(result, this, byKey(selector, descending: true)) &&
  ///   calls(selector) == length
  @useResult
  List<T> sortedByDescending<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) => KtxIterableSort(this).sortedByDescending(selector);

  /// The same as [KtxIterableSort.isSortedWith].
  ///
  /// @law result == ordered(this, order: comparator, descending: false)
  bool isSortedWith(Comparator<T> comparator) =>
      KtxIterableSort(this).isSortedWith(comparator);

  /// The same as [KtxIterableSort.isSortedByDescending].
  ///
  /// @law result == ordered(this, by: selector, descending: true)
  bool isSortedByDescending<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) => KtxIterableSort(this).isSortedByDescending(selector);
}

/// The in-place sorting that `package:collection` does not have.
extension KtxListWithCollection<T> on List<T> {
  /// The same as [KtxListSort.sortByDescending].
  ///
  /// @law stableSortOf(this, old(this), byKey(selector, descending: true)) &&
  ///   calls(selector) == length
  void sortByDescending<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) => KtxListSort(this).sortByDescending(selector);
}
