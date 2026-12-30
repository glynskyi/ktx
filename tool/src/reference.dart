/// Builds `doc/operators.md`, the page with every function of KTX, from the
/// doc comments of the library.
library;

import 'dart:io';

import 'package:ktx/ktx.dart';

/// The sections of the page and the functions in each of them.
///
/// A plain name stands for the first member with that name, and for the
/// variants of it that only return a more precise type. A name such as
/// `Map.filter` stands for the member of that receiver.
const sections = {
  'Transform': [
    'mapNotNull',
    'mapNotNullTo',
    'mapIndexed',
    'mapIndexedTo',
    'mapIndexedNotNull',
    'flatMapIndexed',
    'flatten',
    'onEach',
    'onEachIndexed',
    'forEachIndexed',
  ],
  'Filter': ['filterNot', 'filterIndexed', 'distinctBy', 'partition'],
  'Split and pair': [
    'chunked',
    'chunkedTransform',
    'windowed',
    'windowedTransform',
    'zip',
    'zipWith',
    'zipWithNext',
    'zipWithNextTransform',
    'unzip',
  ],
  'Accumulate': [
    'reduceOrNull',
    'reduceIndexed',
    'reduceIndexedOrNull',
    'foldIndexed',
    'runningFold',
    'runningFoldIndexed',
    'runningReduce',
    'runningReduceIndexed',
    'scan',
    'scanIndexed',
  ],
  'Count, sum and check': [
    'count',
    'none',
    'sumOf',
    'sum',
    'average',
    'containsAll',
    'allDistinct',
    'allDistinctBy',
    'allEqual',
    'allEqualBy',
  ],
  'Largest and smallest': [
    'max',
    'maxOrNull',
    'maxBy',
    'maxByOrNull',
    'maxOf',
    'maxOfOrNull',
    'maxWith',
    'maxWithOrNull',
    'maxOfWith',
    'maxOfWithOrNull',
    'min',
    'minOrNull',
    'minBy',
    'minByOrNull',
    'minOf',
    'minOfOrNull',
    'minWith',
    'minWithOrNull',
    'minOfWith',
    'minOfWithOrNull',
  ],
  'Search': [
    'find',
    'findLast',
    'firstNotNullOf',
    'firstNotNullOfOrNull',
    'indexOfFirst',
    'indexOfLast',
    'binarySearch',
    'binarySearchBy',
  ],
  'Sort': [
    'sorted',
    'sortedDescending',
    'sortedBy',
    'sortedByDescending',
    'sortedWith',
    'sortBy',
    'sortByDescending',
    'sortWith',
    'sortDescending',
    'isSorted',
    'isSortedDescending',
    'isSortedBy',
    'isSortedByDescending',
    'isSortedWith',
  ],
  'Comparators': [
    'compareBy',
    'compareByDescending',
    'compareByWith',
    'thenBy',
    'thenByDescending',
    'thenComparator',
    'thenDescending',
    'reversed',
    'naturalOrder',
    'reverseOrder',
    'nullsFirst',
    'nullsLast',
    'compareValues',
    'compareValuesBy',
  ],
  'Group and build maps': [
    'associate',
    'associateBy',
    'associateByTo',
    'associateByTransform',
    'associateByTransformTo',
    'associateWith',
    'toMap',
    'groupBy',
    'groupByTo',
    'groupByTransform',
    'groupByTransformTo',
    'groupingBy',
    'Grouping.eachCount',
    'Grouping.eachCountTo',
    'Grouping.fold',
    'Grouping.foldTo',
    'Grouping.foldWithKey',
    'Grouping.foldWithKeyTo',
    'Grouping.reduce',
    'Grouping.reduceTo',
    'Grouping.aggregate',
    'Grouping.aggregateTo',
  ],
  'Maps': [
    'mapKeys',
    'mapValues',
    'mapToList',
    'mapToListTo',
    'Map.mapNotNull',
    'Map.flatMap',
    'Map.filter',
    'Map.filterNot',
    'filterKeys',
    'filterValues',
    'getValue',
    'getOrElseIfMissing',
    'Map.onEach',
    'Map.onEachIndexed',
    'Map.toList',
  ],
  'Search and check maps': [
    'Map.any',
    'Map.all',
    'Map.none',
    'Map.count',
    'Map.firstNotNullOf',
    'Map.firstNotNullOfOrNull',
    'Map.maxBy',
    'Map.maxByOrNull',
    'Map.maxOf',
    'Map.maxOfOrNull',
    'Map.maxWith',
    'Map.maxWithOrNull',
    'Map.maxOfWith',
    'Map.maxOfWithOrNull',
    'Map.minBy',
    'Map.minByOrNull',
    'Map.minOf',
    'Map.minOfOrNull',
    'Map.minWith',
    'Map.minWithOrNull',
    'Map.minOfWith',
    'Map.minOfWithOrNull',
  ],
  'Lists': [
    'lastIndex',
    'takeLast',
    'dropLast',
    'takeLastWhile',
    'dropLastWhile',
    'slice',
    'removeAll',
    'retainAll',
    'removeFirstOrNull',
    'removeLastOrNull',
  ],
  'Random elements': ['shuffled', 'random', 'randomOrNull'],
  'Empty and null': ['ifEmpty', 'orEmpty', 'isNullOrEmpty'],
  'Cut strings': [
    'substringBefore',
    'substringAfter',
    'substringBeforeLast',
    'substringAfterLast',
    'removePrefix',
    'removeSuffix',
    'removeSurrounding',
    'String.take',
    'String.drop',
    'String.takeLast',
    'String.dropLast',
  ],
  'Split and compare strings': [
    'String.chunked',
    'String.chunkedTransform',
    'String.windowed',
    'String.windowedTransform',
    'lines',
    'commonPrefixWith',
    'commonSuffixWith',
  ],
  'Change strings': [
    'replaceBefore',
    'replaceAfter',
    'replaceBeforeLast',
    'replaceAfterLast',
    'replaceFirstChar',
    'String.reversed',
    'trimIndent',
    'trimMargin',
    'prependIndent',
  ],
  'Blank and empty strings': [
    'isBlank',
    'isNotBlank',
    'ifBlank',
    'isNullOrBlank',
    'String.ifEmpty',
    'String.isNullOrEmpty',
    'String.orEmpty',
  ],
  'Builders': ['buildList', 'buildSet', 'buildMap', 'buildString'],
  'Scope functions': ['let', 'also', 'takeIf', 'takeUnless', 'repeat'],
  'Pairs and triples': [
    'Pair',
    'Triple',
    'first',
    'second',
    'third',
    'to',
    'Pair.toList',
  ],
};

/// A documented function, property or type of the library.
final class Member {
  Member(this.owner, this.name, this.doc);

  /// The extension or class that has this member, or `null` at the top level.
  final String? owner;

  final String name;

  /// The doc comment without its slashes.
  final String doc;

  /// The page of this member in the API documentation.
  String get url =>
      'https://pub.dev/documentation/ktx/latest/ktx/'
      '${owner == null ? '' : '$owner/'}$name.html';

  bool get hasExample => doc.contains('```dart');
}

/// Reads the public members of the library from its source.
List<Member> readMembers() {
  final files = Directory('lib/src')
      .listSync(recursive: true)
      .map((file) => file.path)
      .where((path) => path.endsWith('.dart'))
      .filterNot(_isInternal)
      .sorted();
  return [for (final path in files) ..._membersOf(File(path))];
}

/// Whether the file at [path] has nothing of its own to document.
bool _isInternal(String path) =>
    path.endsWith('/meta.dart') ||
    path.endsWith('/internal.dart') ||
    path.endsWith('/with_collection.dart');

List<Member> _membersOf(File file) {
  final members = <Member>[];
  final doc = <String>[];
  String? owner;
  for (final source in file.readAsLinesSync()) {
    final line = source.trimLeft();
    if (line.startsWith('///')) {
      doc.add(line.length > 3 ? line.substring(4) : '');
      continue;
    }
    if (line.startsWith('@') && !line.startsWith('@Deprecated')) continue;
    final comment = doc.join('\n').trim();
    doc.clear();
    if (comment.isEmpty || line.startsWith('@Deprecated')) continue;

    final isTopLevel = source == line;
    final type = RegExp(r'(?:extension|class) (\w+)').firstMatch(source);
    if (isTopLevel && type != null) {
      owner = type[1];
    } else if (_nameOf(line) case final name? when name != owner) {
      members.add(Member(isTopLevel ? null : owner, name, comment));
    }
  }
  return members;
}

/// The name that the declaration at the start of [line] gives.
String? _nameOf(String line) => [
  RegExp(r'^typedef (\w+)'),
  RegExp(r'\bget (\w+)'),
  RegExp(r'\b([a-z]\w*)(?:<.*?>)?\('),
].firstNotNullOfOrNull((pattern) => pattern.firstMatch(line)?[1]);

/// Finds the member that [entry] of [sections] stands for.
Member findMember(List<Member> members, String entry) {
  final (owner, name) = switch (entry.split('.')) {
    [final owner, final name] => (owner, name),
    _ => (null, entry),
  };
  return members.firstWhere(
    (member) =>
        member.name == name &&
        (owner == null || (member.owner ?? '').contains(owner)),
    orElse: () => throw StateError('$entry is not in the library'),
  );
}

/// The heading of [entry] on the page, which no other entry shares.
String headingOf(String entry) => switch (entry.split('.')) {
  [final owner, final name] => '$name ($owner)',
  _ => entry,
};

/// The part of a link after `#` that leads to [heading], the same on GitHub and
/// in the API documentation.
String anchorOf(String heading) => heading
    .toLowerCase()
    .replaceAll(RegExp('[^a-z ]'), '')
    .replaceAll(' ', '-');

/// Writes the page.
String operatorsPage(List<Member> members) {
  final count = sections.values.sumOf((entries) => entries.length);
  final page = StringBuffer('''
<!-- Written by tool/generate.dart from the doc comments. Do not edit. -->

# Operators

Everything in KTX on one page: $count functions, each with an example that a test
runs. A comment in an example is what `print` shows. The link below an example
leads to the signature.

''');
  sections.forEach((title, entries) {
    final links = entries.map(
      (entry) => '[${entry.split('.').last}](#${anchorOf(headingOf(entry))})',
    );
    page.writeln('- **[$title](#${anchorOf(title)}):** ${links.join(', ')}');
  });
  sections.forEach((title, entries) {
    page.write('\n## $title\n');
    for (final entry in entries) {
      final member = findMember(members, entry);
      page.write('''

### ${headingOf(entry)}

${_operatorDoc(member.doc)}

[`${member.name}` in the API documentation](${member.url})
''');
    }
  });
  return '$page';
}

/// Link the source contracts to their interpretation in the guide.
String _operatorDoc(String doc) => _withoutReferences(
  doc.replaceAllMapped(
    RegExp(r'^@(?:ensures|law) .+(?:\n  .+)*', multiLine: true),
    (match) {
      final law = match[0]!
          .replaceAll(RegExp(r'\n +'), ' ')
          .replaceFirstMapped(RegExp(r'^@law `(.+)`$'), (m) => '@law ${m[1]}');
      return '[Pur contract](https://pub.dev/documentation/ktx/latest/topics/Verification-topic.html) '
          '`$law`';
    },
  ).trimRight(),
);

/// Replaces the links of [doc] to other code, which work only in the API
/// documentation, with plain code.
String _withoutReferences(String doc) => doc.replaceAllMapped(
  // Code and links to a page stay as they are.
  RegExp(r'```[^]*?```|`[^`]*`|\[[^\]]*\]\([^)]*\)|\[([\w.]+)\]'),
  (match) => match[1] == null ? match[0]! : '`${match[1]}`',
);
