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
  int count([bool Function(T element)? predicate]) =>
      KtxIterableCount(this).count(predicate);

  /// The same as [KtxIterableIndexed.mapIndexedTo].
  List<R> mapIndexedTo<R>(
    List<R> destination,
    R Function(int index, T element) transform,
  ) => KtxIterableIndexed(this).mapIndexedTo(destination, transform);

  /// The same as [KtxIterableIndexed.mapIndexedNotNull].
  List<R> mapIndexedNotNull<R extends Object>(
    R? Function(int index, T element) transform,
  ) => KtxIterableIndexed(this).mapIndexedNotNull(transform);

  /// The same as [KtxIterableIndexed.flatMapIndexed].
  List<R> flatMapIndexed<R>(
    Iterable<R> Function(int index, T element) transform,
  ) => KtxIterableIndexed(this).flatMapIndexed(transform);

  /// The same as [KtxIterableIndexed.filterIndexed].
  @useResult
  List<T> filterIndexed(bool Function(int index, T element) predicate) =>
      KtxIterableIndexed(this).filterIndexed(predicate);

  /// The same as [KtxIterableIndexed.onEachIndexed].
  Iterable<T> onEachIndexed(void Function(int index, T element) action) =>
      KtxIterableIndexed(this).onEachIndexed(action);

  /// The same as [KtxIterableIndexed.reduceIndexedOrNull].
  T? reduceIndexedOrNull(
    T Function(int index, T accumulator, T element) operation,
  ) => KtxIterableIndexed(this).reduceIndexedOrNull(operation);

  /// The same as [KtxIterableIndexed.runningFoldIndexed].
  List<R> runningFoldIndexed<R>(
    R initial,
    R Function(int index, R accumulator, T element) operation,
  ) => KtxIterableIndexed(this).runningFoldIndexed(initial, operation);

  /// The same as [KtxIterableIndexed.scanIndexed].
  List<R> scanIndexed<R>(
    R initial,
    R Function(int index, R accumulator, T element) operation,
  ) => KtxIterableIndexed(this).scanIndexed(initial, operation);

  /// The same as [KtxIterableIndexed.runningReduceIndexed].
  List<T> runningReduceIndexed(
    T Function(int index, T accumulator, T element) operation,
  ) => KtxIterableIndexed(this).runningReduceIndexed(operation);

  /// The same as [KtxIterableRandom.random].
  T random([Random? random]) => KtxIterableRandom(this).random(random);

  /// The same as [KtxIterableRandom.randomOrNull].
  T? randomOrNull([Random? random]) =>
      KtxIterableRandom(this).randomOrNull(random);

  /// The same as [KtxIterableSort.sortedWith].
  @useResult
  List<T> sortedWith(Comparator<T> comparator) =>
      KtxIterableSort(this).sortedWith(comparator);

  /// The same as [KtxIterableSort.sortedByDescending].
  @useResult
  List<T> sortedByDescending<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) => KtxIterableSort(this).sortedByDescending(selector);

  /// The same as [KtxIterableSort.isSortedWith].
  bool isSortedWith(Comparator<T> comparator) =>
      KtxIterableSort(this).isSortedWith(comparator);

  /// The same as [KtxIterableSort.isSortedByDescending].
  bool isSortedByDescending<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) => KtxIterableSort(this).isSortedByDescending(selector);
}

/// The in-place sorting that `package:collection` does not have.
extension KtxListWithCollection<T> on List<T> {
  /// The same as [KtxListSort.sortByDescending].
  void sortByDescending<R extends Comparable<Object?>>(
    R? Function(T element) selector,
  ) => KtxListSort(this).sortByDescending(selector);
}
