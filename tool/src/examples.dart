/// Turns the examples of the documentation into a program that runs them and
/// compares each result with the comment next to it.
///
/// An example is a `dart` code block in a doc comment or a Markdown file. The
/// comment after a statement, on the same line or on the lines directly below
/// it, is what `print` shows for its result:
///
/// ```dart
/// [1, 2, 3].take(2); // (1, 2)
/// final list = [1, 2]; // [1, 2]
/// list.add(3); // list is now [1, 2, 3]
/// print(list.length); // 3
/// list.elementAt(9); // throws IndexError
/// list.forEach(print); // 1, 2, 3
/// ```
///
/// Other comments go on a line of their own, with an empty line or nothing
/// before them.
library;

import 'dart:io';

/// The names that `package:ktx/with_collection.dart` leaves to
/// `package:collection`.
const namesLeftToCollection = [
  'average',
  'binarySearch',
  'binarySearchBy',
  'foldIndexed',
  'forEachIndexed',
  'isSortedBy',
  'mapIndexed',
  'none',
  'reduceIndexed',
  'shuffled',
  'slice',
  'sortBy',
  'sortedBy',
  'sum',
];

/// A piece of documented code.
final class Example {
  Example(this.path, this.line, this.code);

  /// The file that contains the example.
  final String path;

  /// The number of its first line in that file.
  final int line;

  final String code;

  /// Whether the example says itself what to import.
  bool get hasImports => code.contains(RegExp(r'^import ', multiLine: true));

  /// Whether the example can also run next to `package:collection`.
  bool get worksWithCollection =>
      !hasImports &&
      !code.contains(RegExp('\\.(${namesLeftToCollection.join('|')})\\b')) &&
      !code.contains(RegExp(r'\bentries\b[^;]*\.toMap\('));
}

/// Finds the examples in the Dart or Markdown file at [path].
List<Example> examplesIn(String path) {
  final lines = File(path).readAsLinesSync();
  if (path.startsWith('example/')) return [Example(path, 1, lines.join('\n'))];

  final isDart = path.endsWith('.dart');
  final docComment = RegExp(r'^\s*/// ?');
  final examples = <Example>[];
  List<String>? code;
  for (final (index, source) in lines.indexed) {
    if (isDart && !source.startsWith(docComment)) continue;
    final line = isDart ? source.replaceFirst(docComment, '') : source;
    if (code == null) {
      if (line == '```dart') code = [];
    } else if (line == '```') {
      final first = index + 1 - code.length;
      examples.add(Example(path, first, code.join('\n')));
      code = null;
    } else {
      code.add(line);
    }
  }
  return examples;
}

/// Writes a program that runs [examples] to the empty [directory], and returns
/// its main file.
///
/// Every example is a library of its own. An example that
/// [Example.worksWithCollection] runs a second time with that package imported.
File writeProgram(Directory directory, List<Example> examples) {
  void write(String name, String content) =>
      File('${directory.path}/$name').writeAsStringSync(content);

  final imports = StringBuffer();
  final calls = StringBuffer();
  void add(String name, Example example, String libraries) {
    write('$name.dart', _library(example, libraries));
    imports.writeln("import '$name.dart' as $name;");
    calls.writeln("  await doc.run('${example.path}', $name.example);");
  }

  for (final example in examples) {
    final name = '${example.path}_${example.line}'.replaceAll(
      RegExp(r'\W'),
      '_',
    );
    add(name, example, '''
import 'dart:math';
import 'package:ktx/ktx.dart';''');
    if (example.worksWithCollection) {
      add('${name}_with_collection', example, '''
import 'dart:math';
import 'package:collection/collection.dart';
import 'package:ktx/with_collection.dart';''');
    }
  }
  write('doc.dart', _support);
  write('main.dart', '''
import 'doc.dart' as doc;
$imports
Future<void> main() async {
$calls  doc.report();
}
''');
  return File('${directory.path}/main.dart');
}

/// Checks results while the examples run.
const _support = r'''
import 'dart:async';
import 'dart:io';

final _printed = <String>[];
final _failures = <String>[];
var _results = 0;

/// Runs [example] and keeps what it prints for [printed].
Future<void> run(String path, Future<void> Function() example) => runZoned(
  () async {
    _printed.clear();
    try {
      await example();
    } catch (error, stack) {
      _failures.add('$path threw $error\n$stack');
    }
  },
  zoneSpecification: ZoneSpecification(
    print: (_, _, _, line) => _printed.add(line),
  ),
);

/// Compares the value of [code] with its comment.
void result(String where, String code, Object? value, String comment) =>
    _compare(where, code, ['$value'], comment);

/// Compares what [code] printed with its comment.
void printed(String where, String code, String comment) {
  _compare(where, code, [_printed.join(', '), _printed.join(' ')], comment);
  _printed.clear();
}

/// Checks that [code] throws the error that its comment names.
void throws(String where, String code, Object? Function() run, String name) {
  Object? error;
  try {
    run();
  } catch (caught) {
    error = caught.runtimeType;
  }
  _compare(where, code, ['$error'], name);
}

void _compare(String where, String code, List<String> actual, String comment) {
  _results++;
  if (actual.contains(comment)) return;
  _failures.add('$where\n  $code\n  says $comment\n  gave ${actual.first}');
}

void report() {
  print('$_results results checked, ${_failures.length} differ');
  _failures.forEach(print);
  if (_failures.isNotEmpty) exitCode = 1;
}
''';

/// The library that runs [example].
String _library(Example example, String libraries) {
  final declarations = StringBuffer();
  final body = StringBuffer();

  void add(List<_Statement> statements) {
    for (final statement in statements) {
      if (_main.firstMatch(statement.code) case final match?) {
        final inner = statement.code.substring(
          match.end,
          statement.code.length - 1,
        );
        final skipped = '\n'.allMatches(match[0]!).length;
        add(_statementsOf(inner, statement.line + skipped));
      } else if (statement.code.startsWith(_declaration)) {
        declarations.writeln(statement.code);
      } else {
        body.writeln(_checked(statement, '${example.path}:${statement.line}'));
      }
    }
  }

  add(_statementsOf(example.code, example.line));
  final order = declarations.toString().split('\n');
  return '''
${example.hasImports ? '' : libraries}
${order.where((line) => line.startsWith('import ')).join('\n')}
import 'doc.dart' as doc;
${order.where((line) => !line.startsWith('import ')).join('\n')}
Future<void> example() async {
$body}
''';
}

final _main = RegExp(r'^(?:Future<void>|void) main\(\)(?: async)? \{');

final _declaration = RegExp(
  '(?:import|typedef|enum|extension|mixin|class|(?:abstract|base|final|'
  r'interface|sealed) class|@\w+) ',
);

/// The code of [statement], followed by a check of its result.
String _checked(_Statement statement, String where) {
  final (:code, :comment, line: _) = statement;
  if (comment == null) return code;

  String literal(String text) =>
      "'${text.replaceAllMapped(RegExp(r"[\\$']"), (m) => '\\${m[0]}')}'"
          .replaceAll('\n', r'\n');
  final expression = code.endsWith(';')
      ? code.substring(0, code.length - 1)
      : code;
  final about = '${literal(where)}, ${literal(code)}';

  if (RegExp(r'^(\w+) is now (.*)$').firstMatch(comment) case final match?) {
    return '$code\ndoc.result($about, ${match[1]}, ${literal(match[2]!)});';
  }
  final variable = _variable.firstMatch(code);
  if (variable == null && code.contains(RegExp(r'\bprint\b'))) {
    return '$code\ndoc.printed($about, ${literal(comment)});';
  }
  if (comment.startsWith('throws ')) {
    return 'doc.throws($about, () => $expression, ${literal(comment.substring(7))});';
  }
  if (variable != null) {
    return '$code\ndoc.result($about, ${variable[1]}, ${literal(comment)});';
  }
  // A variable of its own keeps the parameter type out of the inference.
  return '{\n  final value = $expression;\n'
      '  doc.result($about, value, ${literal(comment)});\n}';
}

/// A declared variable, or the variables of a record pattern.
final _variable = RegExp(
  r'^(?:final|var|const)\s+(?:[A-Z][\w<>(), ?]*\s+)?(\w+|\([\w, ]+\))\s*=(?!=)',
);

/// A statement and the comment that gives its result.
typedef _Statement = ({int line, String code, String? comment});

/// Splits [code], which starts at [firstLine] of its file, into statements.
List<_Statement> _statementsOf(String code, int firstLine) {
  final statements = <_Statement>[];
  var index = 0;
  while (true) {
    // Skip empty lines and the comments that say what follows.
    while (index < code.length) {
      if (code[index].trim().isEmpty) {
        index++;
      } else if (code.startsWith('//', index)) {
        index = _endOfLine(code, index);
      } else {
        break;
      }
    }
    if (index >= code.length) return statements;

    final start = index;
    index = _endOfStatement(code, start);
    final text = code.substring(start, index);
    final comments = <String>[];
    while (true) {
      // On the same line, or on the line directly below.
      final match = RegExp(r'[ \t]*\n?[ \t]*//(.*)').matchAsPrefix(code, index);
      if (match == null) break;
      comments.add(match[1]!.trim());
      index = match.end;
    }
    if (comments.isEmpty) {
      // A comment inside a loop tells what the loop prints.
      final inner = RegExp(r'print\(.*\); // (.*)').allMatches(text);
      if (inner.length == 1 && !text.startsWith(_main)) {
        comments.add(inner.single[1]!);
      }
    }
    statements.add((
      line: firstLine + '\n'.allMatches(code.substring(0, start)).length,
      code: text,
      comment: comments.isEmpty ? null : comments.join(' '),
    ));
  }
}

int _endOfLine(String code, int start) {
  final end = code.indexOf('\n', start);
  return end < 0 ? code.length : end;
}

/// The index after the statement that starts at [start]: after a `;`, or after
/// a `}` that nothing on the same line or in the next one continues.
int _endOfStatement(String code, int start) {
  final continued = RegExp(r'[ \t]*(?:[^\s/]|\n\s*(?:[.;,)]|else\b))');
  for (var index = start; index < code.length;) {
    final character = code[index];
    if (character == ';') return index + 1;
    index = _next(code, index);
    if (character == '{' && continued.matchAsPrefix(code, index) == null) {
      return index;
    }
  }
  return code.length;
}

/// The index after the token at [index]: a comment, a string, everything
/// between two brackets, or a single character.
int _next(String code, int index) {
  switch (code[index]) {
    case '/' when code.startsWith('//', index):
      return _endOfLine(code, index);
    case '(' || '[' || '{':
      var end = index + 1;
      while (!')]}'.contains(code[end])) {
        end = _next(code, end);
      }
      return end + 1;
    case "'" || '"':
      final isRaw = index > 0 && code[index - 1] == 'r';
      var end = index + 1;
      while (code[end] != code[index]) {
        if (!isRaw && code.startsWith(r'${', end)) {
          end = _next(code, end + 1);
        } else {
          end += !isRaw && code[end] == r'\' ? 2 : 1;
        }
      }
      return end + 1;
    default:
      return index + 1;
  }
}
