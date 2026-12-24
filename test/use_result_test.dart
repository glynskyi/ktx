import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

/// Ignoring a changed copy is a mistake, and the analyzer reports it.
///
/// The `ignore` comments below are the check: they are needed only as long as
/// it does, and the lint `unnecessary_ignore` fails the analysis otherwise.
void main() {
  test('a function that returns a changed copy leaves a list as it was', () {
    final list = [3, 1, 2];
    // ignore: unused_result
    list.sortedBy((e) => e);
    // ignore: unused_result
    list.dropLast(1);
    // ignore: unused_result
    list.filterNot((e) => e == 1);
    expect(list, [3, 1, 2]);
  });

  test('a function that returns a changed copy leaves a map as it was', () {
    final map = {'a': 1, 'b': 2};
    // ignore: unused_result
    map.filterKeys((key) => key == 'a');
    // ignore: unused_result
    map.mapValues((_, value) => value * 10);
    expect(map, {'a': 1, 'b': 2});
  });

  test('a function that returns a changed copy leaves a string as it was', () {
    const text = 'a-b';
    // ignore: unused_result
    text.substringBefore('-');
    // ignore: unused_result
    text.drop(1);
    expect(text, 'a-b');
  });
}
