import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  final words = ['fig', 'apple', 'avocado', 'banana', 'feijoa'];

  test('can be constructed directly', () {
    final grouping = Grouping<String, int>(words, (e) => e.length);
    expect(grouping.eachCount(), {3: 1, 5: 1, 7: 1, 6: 2});
  });

  test('eachCount counts the elements of each group', () {
    expect(words.groupingBy((e) => e[0]).eachCount(), {'f': 2, 'a': 2, 'b': 1});
    expect(<String>[].groupingBy((e) => e[0]).eachCount(), isEmpty);
  });

  test('fold accumulates each group from the initial value', () {
    expect(
      words.groupingBy((e) => e[0]).fold(0, (total, e) => total + e.length),
      {'f': 9, 'a': 12, 'b': 6},
    );
  });

  test('fold can change the type', () {
    expect(
      words.groupingBy((e) => e[0]).fold('', (text, e) => '$text${e.length}'),
      {'f': '36', 'a': '57', 'b': '6'},
    );
  });

  test('reduce starts each group with its first element', () {
    expect(
      words
          .groupingBy((e) => e[0])
          .reduce((_, longest, e) => e.length > longest.length ? e : longest),
      {'f': 'feijoa', 'a': 'avocado', 'b': 'banana'},
    );
  });

  test('reduce passes the key', () {
    expect(
      [1, 2, 3, 4]
          .groupingBy((e) => e.isEven)
          .reduce((even, sum, e) => even ? sum + e : sum * e),
      {false: 3, true: 6},
    );
  });

  test('aggregate marks the first element of each group', () {
    final log = <String>[];
    final result = [1, 2, 3, 4].groupingBy((e) => e.isEven).aggregate<String>((
      key,
      text,
      e,
      first,
    ) {
      log.add('$key:$e:$first:$text');
      return first ? '$e' : '$text+$e';
    });
    expect(result, {false: '1+3', true: '2+4'});
    expect(log, [
      'false:1:true:null',
      'true:2:true:null',
      'false:3:false:1',
      'true:4:false:2',
    ]);
  });

  test('aggregate tells a null accumulator from a first element', () {
    final firsts = <bool>[];
    final result = [1, 2, 3].groupingBy((_) => 'all').aggregate<int?>((
      _,
      _,
      _,
      first,
    ) {
      firsts.add(first);
      return null;
    });
    expect(result, {'all': null});
    expect(firsts, [true, false, false]);
  });

  test('does not iterate the source until an operation runs', () {
    var iterated = false;
    final grouping = [1, 2, 3]
        .map((e) {
          iterated = true;
          return e;
        })
        .groupingBy((e) => e.isOdd);
    expect(iterated, isFalse);
    expect(grouping.eachCount(), {true: 2, false: 1});
    expect(iterated, isTrue);
  });
}
