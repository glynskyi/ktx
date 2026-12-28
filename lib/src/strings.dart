import 'dart:math';
import 'dart:typed_data';

import 'collections/internal.dart';
import 'collections/iterable_aggregate.dart';
import 'meta.dart';

/// Kotlin-style functions of a [String].
///
/// They count characters as [String.length] does. Most emoji have a length of
/// two or more, so [take], [drop], [chunked] and their relatives can cut one in
/// two. `package:characters` counts what a reader sees as one character.
extension KtxString on String {
  /// Returns the part before the first [delimiter].
  ///
  /// Without a [delimiter] in this string the result is
  /// [missingDelimiterValue], which defaults to the string itself.
  ///
  /// ```dart
  /// 'ann@example.com'.substringBefore('@'); // ann
  /// 'ann'.substringBefore('@'); // ann
  /// 'ann'.substringBefore('@', 'nobody'); // nobody
  /// ```
  ///
  /// @law result == extractSide(this, delimiter, side: before,
  ///   occurrence: first, missing: missingDelimiterValue ?? this)
  @useResult
  String substringBefore(String delimiter, [String? missingDelimiterValue]) =>
      switch (indexOf(delimiter)) {
        -1 => missingDelimiterValue ?? this,
        final index => substring(0, index),
      };

  /// Returns the part after the first [delimiter].
  ///
  /// Without a [delimiter] in this string the result is
  /// [missingDelimiterValue], which defaults to the string itself.
  ///
  /// ```dart
  /// 'ann@example.com'.substringAfter('@'); // example.com
  /// 'ann'.substringAfter('@', 'no domain'); // no domain
  /// ```
  ///
  /// @law result == extractSide(this, delimiter, side: after,
  ///   occurrence: first, missing: missingDelimiterValue ?? this)
  @useResult
  String substringAfter(String delimiter, [String? missingDelimiterValue]) =>
      switch (indexOf(delimiter)) {
        -1 => missingDelimiterValue ?? this,
        final index => substring(index + delimiter.length),
      };

  /// Returns the part before the last [delimiter].
  ///
  /// Without a [delimiter] in this string the result is
  /// [missingDelimiterValue], which defaults to the string itself.
  ///
  /// ```dart
  /// 'photos/2026/cat.png'.substringBeforeLast('/'); // photos/2026
  /// ```
  ///
  /// @law result == extractSide(this, delimiter, side: before,
  ///   occurrence: last, missing: missingDelimiterValue ?? this)
  @useResult
  String substringBeforeLast(
    String delimiter, [
    String? missingDelimiterValue,
  ]) => switch (lastIndexOf(delimiter)) {
    -1 => missingDelimiterValue ?? this,
    final index => substring(0, index),
  };

  /// Returns the part after the last [delimiter].
  ///
  /// Without a [delimiter] in this string the result is
  /// [missingDelimiterValue], which defaults to the string itself.
  ///
  /// ```dart
  /// 'photos/2026/cat.png'.substringAfterLast('/'); // cat.png
  /// 'README'.substringAfterLast('.', 'no extension'); // no extension
  /// ```
  ///
  /// @law result == extractSide(this, delimiter, side: after, occurrence: last,
  ///   missing: missingDelimiterValue ?? this)
  @useResult
  String substringAfterLast(
    String delimiter, [
    String? missingDelimiterValue,
  ]) => switch (lastIndexOf(delimiter)) {
    -1 => missingDelimiterValue ?? this,
    final index => substring(index + delimiter.length),
  };

  /// Returns a copy with the part before the first [delimiter] replaced by
  /// [replacement].
  ///
  /// Without a [delimiter] in this string the result is
  /// [missingDelimiterValue], which defaults to the string itself.
  ///
  /// ```dart
  /// 'http://dart.dev'.replaceBefore(':', 'https'); // https://dart.dev
  /// ```
  ///
  /// @law result == replaceSide(this, delimiter, replacement, side: before,
  ///   occurrence: first, missing: missingDelimiterValue ?? this)
  @useResult
  String replaceBefore(
    String delimiter,
    String replacement, [
    String? missingDelimiterValue,
  ]) => switch (indexOf(delimiter)) {
    -1 => missingDelimiterValue ?? this,
    final index => replacement + substring(index),
  };

  /// Returns a copy with the part after the first [delimiter] replaced by
  /// [replacement].
  ///
  /// Without a [delimiter] in this string the result is
  /// [missingDelimiterValue], which defaults to the string itself.
  ///
  /// ```dart
  /// 'token=a1b2'.replaceAfter('=', '***'); // token=***
  /// ```
  ///
  /// @law result == replaceSide(this, delimiter, replacement, side: after,
  ///   occurrence: first, missing: missingDelimiterValue ?? this)
  @useResult
  String replaceAfter(
    String delimiter,
    String replacement, [
    String? missingDelimiterValue,
  ]) => switch (indexOf(delimiter)) {
    -1 => missingDelimiterValue ?? this,
    final index => substring(0, index + delimiter.length) + replacement,
  };

  /// Returns a copy with the part before the last [delimiter] replaced by
  /// [replacement].
  ///
  /// Without a [delimiter] in this string the result is
  /// [missingDelimiterValue], which defaults to the string itself.
  ///
  /// ```dart
  /// 'photos/2026/cat.png'.replaceBeforeLast('/', 'pets'); // pets/cat.png
  /// ```
  ///
  /// @law result == replaceSide(this, delimiter, replacement, side: before,
  ///   occurrence: last, missing: missingDelimiterValue ?? this)
  @useResult
  String replaceBeforeLast(
    String delimiter,
    String replacement, [
    String? missingDelimiterValue,
  ]) => switch (lastIndexOf(delimiter)) {
    -1 => missingDelimiterValue ?? this,
    final index => replacement + substring(index),
  };

  /// Returns a copy with the part after the last [delimiter] replaced by
  /// [replacement].
  ///
  /// Without a [delimiter] in this string the result is
  /// [missingDelimiterValue], which defaults to the string itself.
  ///
  /// ```dart
  /// 'cat.small.png'.replaceAfterLast('.', 'webp'); // cat.small.webp
  /// ```
  ///
  /// @law result == replaceSide(this, delimiter, replacement, side: after,
  ///   occurrence: last, missing: missingDelimiterValue ?? this)
  @useResult
  String replaceAfterLast(
    String delimiter,
    String replacement, [
    String? missingDelimiterValue,
  ]) => switch (lastIndexOf(delimiter)) {
    -1 => missingDelimiterValue ?? this,
    final index => substring(0, index + delimiter.length) + replacement,
  };

  /// Returns a copy without [prefix], or this string when it does not start
  /// with [prefix].
  ///
  /// ```dart
  /// 'www.dart.dev'.removePrefix('www.'); // dart.dev
  /// ```
  ///
  /// @law result == stripOne(this, prefix: prefix)
  @useResult
  String removePrefix(String prefix) =>
      startsWith(prefix) ? substring(prefix.length) : this;

  /// Returns a copy without [suffix], or this string when it does not end with
  /// [suffix].
  ///
  /// ```dart
  /// 'cat.png'.removeSuffix('.png'); // cat
  /// ```
  ///
  /// @law result == stripOne(this, suffix: suffix)
  @useResult
  String removeSuffix(String suffix) =>
      endsWith(suffix) ? substring(0, length - suffix.length) : this;

  /// Returns a copy without [prefix] and [suffix], or this string when it does
  /// not have both.
  ///
  /// [suffix] defaults to [prefix].
  ///
  /// ```dart
  /// '"quoted"'.removeSurrounding('"'); // quoted
  /// '[1, 2]'.removeSurrounding('[', ']'); // 1, 2
  /// '[1, 2'.removeSurrounding('[', ']'); // [1, 2
  /// ```
  ///
  /// @law result == stripDisjoint(this, prefix, suffix ?? prefix)
  @useResult
  String removeSurrounding(String prefix, [String? suffix]) {
    final ending = suffix ?? prefix;
    final end = length - ending.length;
    return prefix.length <= end && startsWith(prefix) && endsWith(ending)
        ? substring(prefix.length, end)
        : this;
  }

  /// Returns the first [n] characters, or this string when it is shorter.
  ///
  /// They are counted as [String.length] counts them, so an emoji can be cut in
  /// two. `text.characters.take(n)` of `package:characters` keeps it whole.
  /// Throws an [ArgumentError] when [n] is negative.
  ///
  /// ```dart
  /// '2026-12-24'.take(4); // 2026
  /// 'fig'.take(9); // fig
  /// ```
  ///
  /// @law result == keepUnits(this, n, fromEnd: false)
  @useResult
  String take(int n) => substring(0, countWithin(length, n));

  /// Returns a copy without the first [n] characters.
  ///
  /// They are counted as [String.length] counts them. Throws an
  /// [ArgumentError] when [n] is negative.
  ///
  /// ```dart
  /// '2026-12-24'.drop(5); // 12-24
  /// ```
  ///
  /// @law result == dropUnits(this, n, fromEnd: false)
  @useResult
  String drop(int n) => substring(countWithin(length, n));

  /// Returns the last [n] characters, or this string when it is shorter.
  ///
  /// They are counted as [String.length] counts them. Throws an
  /// [ArgumentError] when [n] is negative.
  ///
  /// ```dart
  /// '4000 1234 5678 9010'.takeLast(4); // 9010
  /// ```
  ///
  /// @law result == keepUnits(this, n, fromEnd: true)
  @useResult
  String takeLast(int n) => substring(length - countWithin(length, n));

  /// Returns a copy without the last [n] characters.
  ///
  /// They are counted as [String.length] counts them. Throws an
  /// [ArgumentError] when [n] is negative.
  ///
  /// ```dart
  /// '2026-12-24'.dropLast(3); // 2026-12
  /// ```
  ///
  /// @law result == dropUnits(this, n, fromEnd: true)
  @useResult
  String dropLast(int n) => substring(0, length - countWithin(length, n));

  /// Splits this string into pieces of the given [size]; the last one can be
  /// shorter.
  ///
  /// Characters are counted as [String.length] counts them. Throws an
  /// [ArgumentError] when [size] is not positive.
  ///
  /// ```dart
  /// '4000123456789010'.chunked(4).join(' '); // 4000 1234 5678 9010
  /// ```
  ///
  /// @law result == windows(this, width: size, stride: size, partial: true)
  List<String> chunked(int size) =>
      windowed(size, step: size, partialWindows: true);

  /// Applies [transform] to successive pieces of [size] UTF-16 code units.
  ///
  /// Includes the last piece even if it is shorter. Throws an [ArgumentError]
  /// for a non-positive [size].
  ///
  /// ```dart
  /// '12345'.chunkedTransform(2, int.parse); // [12, 34, 5]
  /// ```
  ///
  /// @law result == windows(this, width: size, stride: size,
  ///   partial: true).map(transform)
  List<R> chunkedTransform<R>(int size, R Function(String piece) transform) =>
      windowedTransform(size, transform, step: size, partialWindows: true);

  /// Returns a list of the pieces of the given [size] that start at every
  /// [step]th character.
  ///
  /// Pieces at the end with fewer than [size] characters are dropped unless
  /// [partialWindows] is `true`. Characters are counted as [String.length]
  /// counts them. Throws an [ArgumentError] when [size] or [step] is not
  /// positive.
  ///
  /// ```dart
  /// 'abcd'.windowed(2); // [ab, bc, cd]
  /// 'abcd'.windowed(3, step: 2, partialWindows: true); // [abc, cd]
  /// ```
  ///
  /// @law result == windows(this, width: size, stride: step,
  ///   partial: partialWindows)
  List<String> windowed(
    int size, {
    int step = 1,
    bool partialWindows = false,
  }) => windowsOf(
    length,
    substring,
    size: size,
    step: step,
    partial: partialWindows,
  );

  /// Applies [transform] once to each substring of [size] UTF-16 code units
  /// starting at offsets zero, [step], twice [step] and so on.
  ///
  /// Shorter substrings at the end are included only when [partialWindows]
  /// is `true`. Throws an [ArgumentError] if [size] or [step] is not positive.
  ///
  /// ```dart
  /// '0123'.windowedTransform(2, int.parse); // [1, 12, 23]
  /// ```
  ///
  /// @law result == windows(this, width: size, stride: step,
  ///   partial: partialWindows).map(transform)
  List<R> windowedTransform<R>(
    int size,
    R Function(String piece) transform, {
    int step = 1,
    bool partialWindows = false,
  }) => windowsOf(
    length,
    (start, end) => transform(substring(start, end)),
    size: size,
    step: step,
    partial: partialWindows,
  );

  /// Splits this string into its lines.
  ///
  /// A line ends with `\n`, `\r\n` or `\r`. Text that ends with one of these
  /// has an empty last line, unlike with the `LineSplitter` of `dart:convert`.
  ///
  /// ```dart
  /// 'one\ntwo\r\nthree'.lines(); // [one, two, three]
  /// 'one\n'.lines().length; // 2
  /// ```
  ///
  /// @law result == splitLines(this, keepEmpty: true)
  List<String> lines() => split(contains('\r') ? _lineEnd : '\n');

  /// Returns the longest text that both this string and [other] start with.
  ///
  /// ```dart
  /// 'photos/cat.png'.commonPrefixWith('photos/dog.png'); // photos/
  /// ```
  ///
  /// @law result == commonPrefix(this, other, boundary: codePoint)
  String commonPrefixWith(String other) {
    final shortest = min(length, other.length);
    var end = 0;
    while (end < shortest && codeUnitAt(end) == other.codeUnitAt(end)) {
      end++;
    }
    if (_splitsPair(end) || other._splitsPair(end)) end--;
    return substring(0, end);
  }

  /// Returns the longest text that both this string and [other] end with.
  ///
  /// ```dart
  /// 'photos/cat.png'.commonSuffixWith('icons/dog.png'); // .png
  /// ```
  ///
  /// @law result == commonSuffix(this, other, boundary: codePoint)
  String commonSuffixWith(String other) {
    // An index in this string plus `shift` is the matching index in `other`.
    final shift = other.length - length;
    final first = max(0, -shift);
    var start = length;
    while (start > first &&
        codeUnitAt(start - 1) == other.codeUnitAt(start - 1 + shift)) {
      start--;
    }
    if (_splitsPair(start) || other._splitsPair(start + shift)) start++;
    return substring(start);
  }

  /// Returns a copy with the first character replaced by the result of
  /// [transform].
  ///
  /// An empty string stays empty. This is how Kotlin capitalizes a word.
  ///
  /// ```dart
  /// 'kotlin'.replaceFirstChar((c) => c.toUpperCase()); // Kotlin
  /// ```
  ///
  /// @law result == mapFirstCodePoint(this, transform)
  @useResult
  String replaceFirstChar(String Function(String char) transform) {
    if (isEmpty) return this;
    final end = _splitsPair(1) ? 2 : 1;
    return transform(substring(0, end)) + substring(end);
  }

  /// Returns a copy with the characters in reverse order.
  ///
  /// It reverses code points, so most emoji stay whole. One that is made of
  /// several code points, such as a flag, does not.
  ///
  /// ```dart
  /// 'stressed'.reversed(); // desserts
  /// ```
  ///
  /// @law result == reverseCodePoints(this)
  @useResult
  String reversed() {
    final units = Uint16List(length);
    for (var start = 0, end = length; start < length; start++) {
      if (_splitsPair(start + 1)) {
        units[--end] = codeUnitAt(start + 1);
        units[--end] = codeUnitAt(start++);
      } else {
        units[--end] = codeUnitAt(start);
      }
    }
    return String.fromCharCodes(units);
  }

  /// Whether this string is empty or has only whitespace, which is what
  /// [String.trim] removes.
  ///
  /// ```dart
  /// '  \n'.isBlank(); // true
  /// ' a '.isBlank(); // false
  /// ```
  ///
  /// @law result == trim().isEmpty
  bool isBlank() {
    // Stop at the first letter; `trim` would copy a long text.
    for (var index = 0; index < length; index++) {
      final unit = codeUnitAt(index);
      if (unit == 0x20 || unit >= 0x09 && unit <= 0x0D) continue;
      // `trim` knows the whitespace outside ASCII.
      return unit >= 0x80 && substring(index).trim().isEmpty;
    }
    return true;
  }

  /// Whether this string has something other than whitespace.
  ///
  /// ```dart
  /// ' a '.isNotBlank(); // true
  /// ```
  ///
  /// @law result == !isBlank()
  bool isNotBlank() => !isBlank();

  /// Returns this string, or the result of [defaultValue] when it is empty or
  /// has only whitespace.
  ///
  /// ```dart
  /// '  '.ifBlank(() => 'untitled'); // untitled
  /// ```
  ///
  /// @law result == (isBlank() ? defaultValue() : this)
  String ifBlank(String Function() defaultValue) =>
      isBlank() ? defaultValue() : this;

  /// Returns this string, or the result of [defaultValue] when it is empty.
  ///
  /// ```dart
  /// ''.ifEmpty(() => 'untitled'); // untitled
  /// ```
  ///
  /// @law result == (isEmpty ? defaultValue() : this)
  String ifEmpty(String Function() defaultValue) =>
      isEmpty ? defaultValue() : this;

  /// Returns a copy without the indent that all its lines share.
  ///
  /// Blank lines do not count for the indent. The first and the last line are
  /// removed when they are blank, so the text of a `'''` string can be indented
  /// like the code around it. The result joins the lines with `\n`.
  ///
  /// ```dart
  /// const query = '''
  ///     select name
  ///       from fruits
  ///     ''';
  /// query.trimIndent().lines(); // [select name,   from fruits]
  /// ```
  ///
  /// @law result == dedent(this, by: minimumNonBlankIndent)
  @useResult
  String trimIndent() {
    final lines = this.lines();
    final indent = lines
        .where((line) => line.isNotBlank())
        .minOfOrNull((line) => line.length - line.trimLeft().length);
    return _joinLines(lines, (line) => line.drop(indent ?? 0));
  }

  /// Returns a copy in which each line starts after its [marginPrefix].
  ///
  /// Only whitespace can come before [marginPrefix]; a line without it stays as
  /// it is. The first and the last line are removed when they are blank. The
  /// result joins the lines with `\n`. Throws an [ArgumentError] when
  /// [marginPrefix] is blank.
  ///
  /// ```dart
  /// const list = '''
  ///     |fruits
  ///     |  fig
  ///     ''';
  /// list.trimMargin().lines(); // [fruits,   fig]
  /// ```
  ///
  /// @law result == stripMargins(this, marginPrefix, rejectBlank: true)
  @useResult
  String trimMargin([String marginPrefix = '|']) {
    if (marginPrefix.isBlank()) {
      throw ArgumentError.value(
        marginPrefix,
        'marginPrefix',
        'Must not be blank',
      );
    }
    return _joinLines(lines(), (line) {
      final text = line.trimLeft();
      return text.startsWith(marginPrefix)
          ? text.drop(marginPrefix.length)
          : line;
    });
  }

  /// Returns a copy with [indent] added in front of each line.
  ///
  /// A blank line that is shorter than [indent] becomes [indent], and a longer
  /// one stays as it is. The result joins the lines with `\n`.
  ///
  /// ```dart
  /// 'one\ntwo'.prependIndent('- ').lines(); // [- one, - two]
  /// ```
  ///
  /// @law result == indentLines(this, indent, padBlank: true)
  @useResult
  String prependIndent([String indent = '    ']) => [
    for (final line in lines())
      if (line.isNotBlank())
        indent + line
      else if (line.length < indent.length)
        indent
      else
        line,
  ].join('\n');

  /// Whether [index] is between the two halves of a surrogate pair, the two
  /// code units that make up a character such as an emoji.
  ///
  /// @law result == splitsSurrogatePair(this, index)
  bool _splitsPair(int index) =>
      index > 0 &&
      index < length &&
      codeUnitAt(index - 1) & 0xFC00 == 0xD800 &&
      codeUnitAt(index) & 0xFC00 == 0xDC00;
}

/// Functions for a [String] that may be `null`.
extension KtxNullableString on String? {
  /// Returns this string, or an empty one when it is `null`.
  ///
  /// ```dart
  /// String? name;
  /// name.orEmpty().length; // 0
  /// ```
  ///
  /// @law result == (this ?? "")
  String orEmpty() => this ?? '';

  /// Whether this string is `null` or empty.
  ///
  /// ```dart
  /// String? name;
  /// name.isNullOrEmpty(); // true
  /// ' '.isNullOrEmpty(); // false
  /// ```
  ///
  /// @law result == (this == null || isEmpty)
  bool isNullOrEmpty() => this?.isEmpty ?? true;

  /// Whether this string is `null`, empty or has only whitespace.
  ///
  /// ```dart
  /// String? name;
  /// name.isNullOrBlank(); // true
  /// ' '.isNullOrBlank(); // true
  /// ```
  ///
  /// @law result == (this == null || isBlank())
  bool isNullOrBlank() => this?.isBlank() ?? true;
}

/// Builds a string by writing to a [StringBuffer] inside [builderAction].
///
/// ```dart
/// final countdown = buildString((buffer) {
///   for (var second = 3; second > 0; second--) {
///     buffer.write('$second, ');
///   }
///   buffer.write('go');
/// }); // 3, 2, 1, go
/// ```
///
/// @ensures calls(builderAction) == 1
///
/// @law result == bufferSnapshot(builderAction) && calls(builderAction) == 1
String buildString(void Function(StringBuffer buffer) builderAction) {
  final buffer = StringBuffer();
  builderAction(buffer);
  return '$buffer';
}

/// @law delimiters(_lineEnd, crlf, cr, lf)
final _lineEnd = RegExp(r'\r\n|[\r\n]');

/// Joins the results of [change] for each of [lines], and leaves out the first
/// and the last line when they are blank.
///
/// @law result == joinLF(trimBlankEdges(lines).map(change))
String _joinLines(List<String> lines, String Function(String line) change) => [
  for (final (index, line) in lines.indexed)
    if (index > 0 && index < lines.length - 1 || line.isNotBlank())
      change(line),
].join('\n');
