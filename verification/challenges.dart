import 'dart:io';

import 'package:path/path.dart' as path;

import 'source.dart';

/// One local change per member. The parser must still succeed, then both
/// solvers must find SAT for the specified negated conclusion. Changes to
/// unsupported statements and signatures are tested separately.
const challenges = [
  ('push', 'addAll([element])', 'addAll([element, element])', 'one append'),
  ('put', 'MapEntry(key, value)', 'MapEntry(value, key)', 'membership'),
  ('elementsAt', 'source[indices[index]]', 'source[index]', 'generated lookup'),
  ('_indicesOf', '(index) => index', '(index) => 0', 'identity index'),
  (
    'KtxString.reversed',
    'codeUnitAt(start + 1)',
    'codeUnitAt(start + 0)',
    'preserve surrogate order',
  ),
  (
    'KtxString.isBlank',
    'unit <= 0x0D',
    'unit < 0x0D',
    'skip exactly ASCII whitespace',
  ),
  (
    'KtxIterableAggregate.containsAll',
    '<Object?>{...elements}',
    'elements.toSet()',
    'list equality',
  ),
  ('bestBy', 'order < 0', 'order <= 0', 'strict improvement'),
  (
    'KtxIterableTransform.zipWith',
    'min(self.length',
    'max(self.length',
    'generated size',
  ),
  (
    'KtxScope.takeUnless',
    '? null : this',
    '? null : null',
    'nullable selection',
  ),
  ('KtxPairToList.toList', r'$1', r'$2', 'index 0'),
  ('KtxComparator.reversed', 'this(b, a)', 'this(a, a)', 'order'),
  ('naturalOrder', 'a.compareTo(b)', 'b.compareTo(b)', 'order'),
  (
    'compareBy',
    'second, third, fourth, fifth);',
    'third, second, fourth, fifth);',
    'compareValuesBy argument 3',
  ),
  (
    'KtxIterableTransform.windowed',
    'step: step',
    'step: size',
    'windowsOf argument 1',
  ),
  (
    'KtxIterableTransform.chunked',
    'step: size',
    'step: 1',
    'touching boundaries',
  ),
  ('checkWindowSize', 'step <= 0', 'step < 0', 'domain'),
  ('bufferedWindows', 'step - drop', 'step + drop', 'next start'),
  ('ListWindow.[]', '_start + index', '_start - index', 'source index'),
  ('ListWindow.fold', 'i = _start', 'i = 0', 'first index'),
  (
    'QueueWindow.iterator',
    '_buffer.iterator',
    '_buffer.toList().reversed.iterator',
    'queue order',
  ),
  (
    'KtxIterableTransform.windowedTransform',
    'ListWindow(source, start, end)',
    'ListWindow(source, 0, end)',
    'output item',
  ),
  (
    'KtxIterableTransform.chunkedTransform',
    'partialWindows: true',
    'partialWindows: false',
    'last block',
  ),
  (
    'KtxIterableTransform.zipWithNextTransform',
    'transform(previous, current)',
    'transform(current, previous)',
    'output item',
  ),
  (
    'KtxString.windowedTransform',
    'substring(start, end)',
    'substring(0, end)',
    'output item',
  ),
  (
    'KtxString.chunkedTransform',
    'step: size',
    'step: 1',
    'touching boundaries',
  ),
  (
    'KtxList.sortWith',
    'stableSort(this,',
    'stableSort(toList(),',
    'mutated target',
  ),
  (
    'KtxIterableSort.sortedByDescending',
    'descending: true',
    'descending: false',
    'key orientation',
  ),
  ('KtxString.windowed', 'size: size', 'size: step', 'windowsOf argument 0'),
  ('buildList', 'List.unmodifiable(list)', 'list', 'read-only'),
  ('KtxString.ifEmpty', 'isEmpty ?', '!isEmpty ?', 'value'),
  ('KtxScope.takeIf', '? this :', '? null :', 'nullable selection'),
  ('KtxTripleToList.toList', r'$2', r'$3', 'index 1'),
  (
    'repeat',
    'index < times',
    'index <= times',
    'one callback then strict progress',
  ),
  ('compareValues', '? 0 : -1', '? 0 : 1', 'extended order'),
  (
    'KtxComparator.thenDescending',
    'comparator(b, a)',
    'comparator(a, b)',
    'tie break',
  ),
  ('KtxIterableCount.count', 'count++', 'count--', 'append one arbitrary item'),
  ('KtxIterableAggregate.findLast', 'index >= 0', 'index > 0', 'reverse guard'),
  (
    'KtxIterableAggregate.maxBy',
    'largest: true',
    'largest: false',
    'preferred direction',
  ),
  ('KtxNumIterable.average', 'count++', 'count--', 'denominator'),
  ('KtxNumIterable.sum', 'sum +=', 'sum -=', 'no-overflow induction'),
  (
    'KtxIterableAggregate.sumOf',
    'a + selector(b)',
    'a - selector(b)',
    'window accumulation',
  ),
  (
    'KtxIterableTransform.mapNotNull',
    '?transform(element)',
    'if (false) ?transform(element)',
    'output size',
  ),
  (
    'KtxIterableIndexed.mapIndexed',
    'transform(index++, element)',
    'transform(++index, element)',
    'output item',
  ),
  (
    'KtxIterableIndexed.mapIndexedTo',
    'transform(index++, element)',
    'transform(element, index++)',
    'output item',
  ),
  (
    'KtxMap.mapValues',
    'transform(key, value)',
    'transform(value, key)',
    'lookup',
  ),
  (
    'KtxIterableAssociate.associateByTransformTo',
    'valueTransform(element)',
    'keySelector(element)',
    'lookup',
  ),
  (
    'KtxIterableAssociate.groupByTransformTo',
    'valueTransform(element)',
    'element',
    'bucket item',
  ),
  ('KtxMap.toList', '(key, value)', '(value, key)', 'output item'),
  (
    'KtxIterableTransform.filterNot',
    '!predicate(element)',
    'predicate(element)',
    'output size',
  ),
  (
    'KtxIterableTransform.partition',
    '? matching : rest',
    '? rest : rest',
    'matches size',
  ),
  (
    'KtxIterableTransform.zipWithNext',
    'source[index - 1]',
    'source[index - 0]',
    'output item',
  ),
  (
    'KtxIterableTransform.distinctBy',
    'if (seen.add',
    'if (!seen.add',
    'output size',
  ),
  ('_reduceIndexed', 'index = 1', 'index = 0', 'first callback index'),
  (
    'KtxMap.filterKeys',
    'if (predicate(key))',
    'if (!predicate(key))',
    'membership',
  ),
  ('KtxMap.getValue', '!containsKey(key)', 'containsKey(key)', 'absence'),
  (
    'KtxMapAggregate.any',
    'entries.any',
    'entries.every',
    'append one arbitrary item',
  ),
  ('KtxMap.onEachIndexed', 'index++', '++index', 'callbacks item'),
  (
    'Grouping.aggregateTo',
    '!destination.containsKey',
    'destination.containsKey',
    'first flag',
  ),
  (
    'Grouping.eachCountTo',
    '?? 0) + 1',
    '?? 0) + 2',
    'append one arbitrary item',
  ),
  ('Grouping.foldTo', 'first ?', '!first ?', 'lookup'),
  ('Grouping.reduceTo', 'first ?', '!first ?', 'lookup'),
  (
    'Grouping.foldWithKeyTo',
    'first ?',
    'accumulator == null ?',
    'initialize once',
  ),
  ('KtxList.removeFirstOrNull', 'removeAt(0)', 'removeLast()', 'popped item'),
  (
    'KtxListSearch._binarySearch',
    'middle + 1',
    'middle + 0',
    'strict shrink right',
  ),
  (
    'KtxIterableRandom.random',
    'nextInt(source.length)',
    'nextInt(source.length-1)',
    'all and only legal choices',
  ),
  (
    'windowsOf',
    'min(size, length - start)',
    'max(size, length - start)',
    'clamped end',
  ),
  (
    'stableSort',
    'source[right]) <= 0',
    'source[right]) < 0',
    'else minimum head and stable tie',
  ),
  (
    'stableSortBy',
    'elements[order[index]]',
    'elements[index]',
    'scatter from original copy',
  ),
  (
    'KtxString.removeSurrounding',
    'prefix.length <= end',
    'prefix.length < end',
    'nonoverlap',
  ),
  (
    'KtxString.substringBeforeLast',
    'lastIndexOf',
    'indexOf',
    'selected occurrence',
  ),
  (
    'KtxString.commonSuffixWith',
    'start > first',
    'start >= first',
    'aligned ranges',
  ),
  ('KtxString._splitsPair', '0xD800', '0xDC00', 'surrogate ranges'),
  ('KtxString.trimMargin', ': line;', ': text;', 'range'),
  (
    'KtxString.chunked',
    'partialWindows: true',
    'partialWindows: false',
    'last block',
  ),
  ('KtxNullableString.isNullOrBlank', '?? true', '?? false', 'lift'),
];

/// These edits are confined to scanner comments. No executable token changes.
/// A successful negative control needs an actual countermodel, so a failed
/// pattern match or a changed lock file cannot satisfy it.
const falseLaws = [
  (
    'KtxIterableTransform.mapNotNull',
    '?transform(x)',
    'transform(x)',
    'output size',
  ),
  ('KtxIterableOfPairs.toMap', 'k: v', 'v: k', 'membership'),
  (
    'KtxIterableAssociate.associateByTransform',
    'valueTransform(x)',
    'x',
    'lookup',
  ),
  (
    'KtxIterableAggregate.containsAll',
    'elements.every',
    'elements.any',
    'append one arbitrary item',
  ),
  (
    'KtxIterableTransform.windowed',
    'stride: step',
    'stride: size',
    'windowsOf argument 1',
  ),
  (
    'KtxString.windowedTransform',
    'partial: partialWindows',
    'partial: false',
    'windowsOf argument 2',
  ),
  (
    'KtxIterableSort.sortedBy',
    'descending: false',
    'descending: true',
    'key orientation',
  ),
  (
    'stableSortBy',
    'calls(selector) == list.length',
    'calls(selector) == 1',
    'selector calls',
  ),
  (
    'KtxListSearch._binarySearch',
    '@decreases high - low + 1',
    '@decreases high - low + 0',
    'initial interval',
  ),
  ('KtxScope.takeIf', '? this : null', '? null : null', 'nullable selection'),
  ('KtxPair.first', r'this.$1', r'this.$2', 'projection'),
  (
    'KtxString.substringBefore',
    'occurrence: first',
    'occurrence: last',
    'selected occurrence',
  ),
  (
    'KtxComparableIterable.max',
    'largest: true',
    'largest: false',
    'preferred direction',
  ),
  (
    'KtxComparableIterable.minOrNull',
    'empty: null',
    'empty: StateError',
    'empty and projection',
  ),
];

Surface altered(Directory root, Surface source, {bool comments = false}) {
  final edits = <String, String>{};
  // Disjoint edits in reverse offset order leave every earlier offset valid.
  final plan = (comments ? falseLaws : challenges).toList()
    ..sort(
      (a, b) => source.members[b.$1]!.node.offset.compareTo(
        source.members[a.$1]!.node.offset,
      ),
    );
  for (final (id, old, change, _) in plan) {
    final m = source.members[id]!;
    final input =
        edits[m.path] ?? File(path.join(root.path, m.path)).readAsStringSync();
    final start = comments
        ? m.declaration.documentationComment!.offset
        : m.node.offset;
    final end = comments && old.startsWith('@decreases')
        ? m.node.end
        : comments
        ? m.declaration.documentationComment!.end
        : m.node.end;
    final body = input.substring(start, end);
    if (old.allMatches(body).length != 1) {
      throw StateError('Review the $id mutant: $old');
    }
    edits[m.path] = input.replaceRange(
      start,
      end,
      body.replaceFirst(old, change),
    );
  }
  return Surface(root, edits: edits);
}
