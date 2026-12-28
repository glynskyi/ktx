import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

/// Most values here come from the samples and tests of Kotlin's own library.
void main() {
  // Two domino tiles whose surrogate pairs start with the same half, and a
  // kimono whose pair ends like that of the first tile.
  const tile54 = '\uD83C\uDC58';
  const tile55 = '\uD83C\uDC59';
  const kimono = '\uD83D\uDC58';

  group('substringBefore and its relatives', () {
    const text = '-1,22,3+';

    test('cut at the first or the last delimiter', () {
      expect(text.substringBefore(','), '-1');
      expect(text.substringAfter(','), '22,3+');
      expect(text.substringBeforeLast(','), '-1,22');
      expect(text.substringAfterLast(','), '3+');
    });

    test('give an empty string next to an edge', () {
      expect(text.substringBefore('-'), '');
      expect(text.substringAfter('+'), '');
      expect(text.substringBeforeLast('-'), '');
      expect(text.substringAfterLast('+'), '');
    });

    test('leave out all of a longer delimiter', () {
      expect('a => b => c'.substringBefore(' => '), 'a');
      expect('a => b => c'.substringAfter(' => '), 'b => c');
      expect('a => b => c'.substringBeforeLast(' => '), 'a => b');
      expect('a => b => c'.substringAfterLast(' => '), 'c');
    });

    test('return the string when the delimiter is missing', () {
      expect(text.substringBefore('='), text);
      expect(text.substringAfter('='), text);
      expect(text.substringBeforeLast('='), text);
      expect(text.substringAfterLast('='), text);
      expect(''.substringAfter('='), '');
    });

    test('return the given value when the delimiter is missing', () {
      expect(text.substringBefore('=', 'xxx'), 'xxx');
      expect(text.substringAfter('=', 'xxx'), 'xxx');
      expect(text.substringBeforeLast('=', 'xxx'), 'xxx');
      expect(text.substringAfterLast('=', 'xxx'), 'xxx');
      expect(text.substringBefore(',', 'xxx'), '-1');
    });
  });

  group('replaceBefore and its relatives', () {
    const path = '/user/folder/file.extension';

    test('replace up to the first or the last delimiter', () {
      expect(path.replaceBefore('.', 'new name'), 'new name.extension');
      expect(path.replaceAfter('.', 'doc'), '/user/folder/file.doc');
      expect(
        path.replaceBeforeLast('/', '/new/path'),
        '/new/path/file.extension',
      );
      expect(
        path.replaceAfterLast('/', 'another.doc'),
        '/user/folder/another.doc',
      );
    });

    test('keep all of a longer delimiter', () {
      expect('a => b => c'.replaceBefore(' => ', 'x'), 'x => b => c');
      expect('a => b => c'.replaceAfter(' => ', 'x'), 'a => x');
      expect('a => b => c'.replaceBeforeLast(' => ', 'x'), 'x => c');
      expect('a => b => c'.replaceAfterLast(' => ', 'x'), 'a => b => x');
    });

    test('return the string when the delimiter is missing', () {
      expect(path.replaceBefore('=', 'x'), path);
      expect(path.replaceAfter('=', 'x'), path);
      expect(path.replaceBeforeLast('=', 'x'), path);
      expect(path.replaceAfterLast('=', 'x'), path);
    });

    test('return the given value when the delimiter is missing', () {
      expect(path.replaceBefore('=', 'x', 'xxx'), 'xxx');
      expect(path.replaceAfter('=', 'x', 'xxx'), 'xxx');
      expect(path.replaceBeforeLast('=', 'x', 'xxx'), 'xxx');
      expect(path.replaceAfterLast('=', 'x', 'xxx'), 'xxx');
    });
  });

  group('removePrefix, removeSuffix and removeSurrounding', () {
    test('removePrefix removes the prefix once', () {
      expect('prefix'.removePrefix('pre'), 'fix');
      expect('preprefix'.removePrefix('pre'), 'prefix');
      expect('sample'.removePrefix('pre'), 'sample');
      expect('sample'.removePrefix(''), 'sample');
      expect('pre'.removePrefix('pre'), '');
    });

    test('removeSuffix removes the suffix once', () {
      expect('suffix'.removeSuffix('fix'), 'suf');
      expect('suffixfix'.removeSuffix('fix'), 'suffix');
      expect('sample'.removeSuffix('fix'), 'sample');
      expect('sample'.removeSuffix(''), 'sample');
      expect('fix'.removeSuffix('fix'), '');
    });

    test('removeSurrounding needs both ends', () {
      expect('<value>'.removeSurrounding('<', '>'), 'value');
      expect('<<value>>'.removeSurrounding('<', '>'), '<value>');
      expect('<value'.removeSurrounding('<', '>'), '<value');
      expect('value>'.removeSurrounding('<', '>'), 'value>');
      expect('value'.removeSurrounding('<', '>'), 'value');
    });

    test('removeSurrounding does not let the two ends overlap', () {
      expect('<->'.removeSurrounding('<-', '->'), '<->');
      expect('"'.removeSurrounding('"'), '"');
      expect('""'.removeSurrounding('"'), '');
      expect(''.removeSurrounding('"'), '');
    });
  });

  group('take, drop, takeLast and dropLast', () {
    const text = '<<<First Grade>>>';

    test('cut at a position', () {
      expect(text.take(8), '<<<First');
      expect(text.takeLast(8), 'Grade>>>');
      expect(text.drop(6), 'st Grade>>>');
      expect(text.dropLast(6), '<<<First Gr');
    });

    test('accept zero and more than the length', () {
      expect([text.take(0), text.take(99)], ['', text]);
      expect([text.takeLast(0), text.takeLast(99)], ['', text]);
      expect([text.drop(0), text.drop(99)], [text, '']);
      expect([text.dropLast(0), text.dropLast(99)], [text, '']);
    });

    test('reject a negative count', () {
      expect(() => text.take(-1), throwsArgumentError);
      expect(() => text.takeLast(-1), throwsArgumentError);
      expect(() => text.drop(-1), throwsArgumentError);
      expect(() => text.dropLast(-1), throwsArgumentError);
    });
  });

  group('chunked and windowed', () {
    test('chunked splits into pieces', () {
      expect('ATTCGCGGCCGCCAA'.chunked(3), ['ATT', 'CGC', 'GGC', 'CGC', 'CAA']);
      expect('abcdefg'.chunked(4), ['abcd', 'efg']);
      expect('ab'.chunked(9), ['ab']);
      expect(''.chunked(3), isEmpty);
    });

    test('windowed slides over the string', () {
      expect('abcdefg'.windowed(4, step: 2), ['abcd', 'cdef']);
      expect('abcdefg'.windowed(4, step: 2, partialWindows: true), [
        'abcd',
        'cdef',
        'efg',
        'g',
      ]);
      expect('abcdefg'.windowed(2, step: 3), ['ab', 'de']);
      expect('abcdefg'.windowed(8), isEmpty);
      expect(''.windowed(3), isEmpty);
    });

    test('transforms each piece in order, keeping null results', () {
      expect('12xx3'.chunkedTransform(2, int.tryParse), [12, null, 3]);
      expect('0123'.windowedTransform(2, int.parse), [1, 12, 23]);
      expect(''.chunkedTransform(1, (_) => fail('called')), isEmpty);
      expect(''.windowedTransform(1, (_) => fail('called')), isEmpty);
      expect('ab'.windowedTransform(3, (_) => fail('called')), isEmpty);
      expect(
        () => '12xx3'.chunkedTransform(2, int.parse),
        throwsFormatException,
      );
    });

    test('transforms UTF-16 ranges, including gaps and partial windows', () {
      const text = 'a😀bcd';
      expect(text.chunkedTransform(1, (s) => s.codeUnitAt(0)), text.codeUnits);
      expect(text.windowedTransform(2, (s) => s, step: 3), [
        text.substring(0, 2),
        'bc',
      ]);
      final calls = <String>[];
      expect(
        text.windowedTransform(
          5,
          (s) {
            calls.add(s);
            return s.length;
          },
          step: 2,
          partialWindows: true,
        ),
        [5, 4, 2],
      );
      expect(calls, [text.substring(0, 5), text.substring(2), 'cd']);
    });

    test('give the same windows as a list', () {
      const text = 'abcdefg';
      for (var size = 1; size < 9; size++) {
        for (var step = 1; step < 9; step++) {
          for (final partial in [true, false]) {
            expect(
              text.windowed(size, step: step, partialWindows: partial),
              text
                  .split('')
                  .windowed(size, step: step, partialWindows: partial)
                  .map((window) => window.join()),
            );
          }
        }
      }
    });

    test('accept the largest size', () {
      // Not a literal, because it has no exact value in JavaScript.
      const largest = -1 >>> 1;
      expect('ab'.chunked(largest), ['ab']);
      expect('ab'.windowed(largest), isEmpty);
      expect('ab'.chunkedTransform(largest, (s) => s.length), [2]);
      expect(
        'ab'.windowedTransform(largest, (s) => s.length, partialWindows: true),
        [2, 1],
      );
    });

    test('reject a size or a step that is not positive', () {
      for (final wrong in [0, -1]) {
        expect(() => 'ab'.chunked(wrong), throwsArgumentError);
        expect(() => 'ab'.windowed(wrong), throwsArgumentError);
        expect(() => 'ab'.windowed(1, step: wrong), throwsArgumentError);
        expect(
          () => ''.chunkedTransform(wrong, int.parse),
          throwsArgumentError,
        );
        expect(
          () => ''.windowedTransform(wrong, int.parse),
          throwsArgumentError,
        );
        expect(
          () => ''.windowedTransform(1, int.parse, step: wrong),
          throwsArgumentError,
        );
      }
    });
  });

  test('lines splits at every kind of line end', () {
    expect('first line\rsecond line\nthird line\r\nlast line'.lines(), [
      'first line',
      'second line',
      'third line',
      'last line',
    ]);
    expect('single line'.lines(), ['single line']);
    expect(''.lines(), ['']);
    expect('\n'.lines(), ['', '']);
    expect('\r\rfirst\r\n\rsecond\n\n\nthird\n\r\n\r'.lines(), [
      '',
      '',
      'first',
      '',
      'second',
      '',
      '',
      'third',
      '',
      '',
      '',
    ]);
  });

  group('commonPrefixWith and commonSuffixWith', () {
    test('commonPrefixWith returns the shared start', () {
      expect('Hot_Coffee'.commonPrefixWith('Hot_cocoa'), 'Hot_');
      expect('Hot_Coffee'.commonPrefixWith('Iced_Coffee'), '');
      expect('annual'.commonPrefixWith('any'), 'an');
      expect('an'.commonPrefixWith('annual'), 'an');
      expect('annual'.commonPrefixWith('an'), 'an');
    });

    test('commonSuffixWith returns the shared end', () {
      expect('Hot_Tea'.commonSuffixWith('iced_tea'), 'ea');
      expect('Hot_Tea'.commonSuffixWith('Hot_Coffee'), '');
      expect('yearly'.commonSuffixWith('monthly'), 'ly');
      expect('ly'.commonSuffixWith('yearly'), 'ly');
      expect('yearly'.commonSuffixWith('ly'), 'ly');
    });

    test('accept empty and equal strings', () {
      for (final common in [
        (String a, String b) => a.commonPrefixWith(b),
        (String a, String b) => a.commonSuffixWith(b),
      ]) {
        expect(common('', ''), '');
        expect(common('any', ''), '');
        expect(common('', 'any'), '');
        expect(common('any', 'any'), 'any');
      }
    });

    test('do not cut a surrogate pair in two', () {
      expect(tile54.commonPrefixWith(tile55), '');
      expect('$tile54$tile54'.commonPrefixWith('$tile54$tile55'), tile54);
      expect(tile54.commonSuffixWith(kimono), '');
      expect('d$tile54'.commonSuffixWith('s$tile54'), tile54);
    });
  });

  group('replaceFirstChar', () {
    test('changes only the first character', () {
      expect('kotlin'.replaceFirstChar((c) => c.toUpperCase()), 'Kotlin');
      expect('Welcome'.replaceFirstChar((c) => c.toLowerCase()), 'welcome');
      expect('a'.replaceFirstChar((c) => c * 3), 'aaa');
    });

    test('leaves an empty string alone', () {
      expect(''.replaceFirstChar((_) => fail('not called')), '');
    });

    test('passes both halves of a surrogate pair', () {
      expect('${tile54}a'.replaceFirstChar((c) => '[$c]'), '[$tile54]a');
    });
  });

  test('reversed reverses the characters', () {
    expect('abcd'.reversed(), 'dcba');
    expect(''.reversed(), '');
    expect('a${tile54}b'.reversed(), 'b${tile54}a');
    // Half of an emoji on its own stays what it is.
    expect('a\uD83Db'.reversed().codeUnits, 'b\uD83Da'.codeUnits);
  });

  group('blank and empty strings', () {
    test('isBlank is true for whitespace only', () {
      expect(['', '  \r\n\t\u00A0', ' Some '].map((e) => e.isBlank()), [
        true,
        true,
        false,
      ]);
      expect(['', '  \r\n\t\u00A0', ' Some '].map((e) => e.isNotBlank()), [
        false,
        false,
        true,
      ]);
    });

    test('ifBlank and ifEmpty replace the string only when needed', () {
      expect('    '.ifBlank(() => 'default'), 'default');
      expect(''.ifBlank(() => 'default'), 'default');
      expect('abc'.ifBlank(() => fail('not called')), 'abc');
      expect(''.ifEmpty(() => 'default'), 'default');
      expect(' '.ifEmpty(() => fail('not called')), ' ');
    });

    test('a string that may be null', () {
      const values = [null, '', ' ', 'hey'];
      expect(values.map((e) => e.orEmpty()), ['', '', ' ', 'hey']);
      expect(values.map((e) => e.isNullOrEmpty()), [true, true, false, false]);
      expect(values.map((e) => e.isNullOrBlank()), [true, true, true, false]);
    });
  });

  group('trimIndent', () {
    test('removes the shared indent and the blank edges', () {
      expect('\n    ABC\n    123\n    456\n    '.trimIndent(), 'ABC\n123\n456');
      expect('\n  123\n     456\n     '.trimIndent(), '123\n   456');
      expect('\n     123\n  456\n  '.trimIndent(), '   123\n456');
      expect('\n     123\n  456'.trimIndent(), '   123\n456');
    });

    test('ignores blank lines when it looks for the indent', () {
      expect('    a\n\n  \n    b'.trimIndent(), 'a\n\n\nb');
      expect('\n    \n        '.trimIndent(), '    ');
    });

    test('accepts text without an indent', () {
      expect('a\n  b'.trimIndent(), 'a\n  b');
      expect('  a'.trimIndent(), 'a');
      expect(''.trimIndent(), '');
    });
  });

  group('trimMargin', () {
    test('removes everything up to the prefix', () {
      expect('ABC\n    |123\n  |456'.trimMargin(), 'ABC\n123\n456');
      expect('ABC \n  |123'.trimMargin(), 'ABC \n123');
      expect('\n  #XYZ\n  #foo\n  #bar\n '.trimMargin('#'), 'XYZ\nfoo\nbar');
      expect(' ABC\n  >>123\n  \t>>456'.trimMargin('>>'), ' ABC\n123\n456');
    });

    test('keeps the spaces after the prefix', () {
      expect('\n   |    a\n '.trimMargin(), '    a');
      expect(' |    a'.trimMargin(), '    a');
    });

    test('removes the blank edges', () {
      expect(''.trimMargin(), '');
      expect('\n    '.trimMargin(), '');
      expect('\n    |'.trimMargin(), '');
      expect('\n    |\n    '.trimMargin(), '');
    });

    test('keeps a line that has something else before the prefix', () {
      expect('\u0000|ABC'.trimMargin(), '\u0000|ABC');
    });

    test('rejects a blank prefix', () {
      expect(() => 'a'.trimMargin(''), throwsArgumentError);
      expect(() => 'a'.trimMargin(' '), throwsArgumentError);
    });
  });

  test('prependIndent indents each line', () {
    expect('ABC\n123'.prependIndent('  '), '  ABC\n  123');
    expect('ABC\n\n123'.prependIndent('  '), '  ABC\n  \n  123');
    expect('ABC\n \n123'.prependIndent('  '), '  ABC\n  \n  123');
    expect('ABC\n   \n123'.prependIndent('  '), '  ABC\n   \n  123');
    expect(''.prependIndent('  '), '  ');
    expect('a'.prependIndent(), '    a');
  });

  test('buildString returns what was written', () {
    final text = buildString((buffer) {
      buffer.writeAll([1, 2], ', ');
      buffer.write('!');
    });
    expect(text, '1, 2!');
    expect(buildString((_) {}), '');
  });
}
