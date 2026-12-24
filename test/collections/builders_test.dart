import 'package:ktx/ktx.dart';
import 'package:test/test.dart';

void main() {
  group('buildList', () {
    test('returns what the builder added', () {
      final List<int> fibonacci = buildList((list) {
        list.addAll([1, 1]);
        while (list.length < 6) {
          list.add(list[list.length - 1] + list[list.length - 2]);
        }
      });
      expect(fibonacci, [1, 1, 2, 3, 5, 8]);
    });

    test('returns an unmodifiable list', () {
      final list = buildList<int>((list) => list.add(1));
      expect(() => list.add(2), throwsUnsupportedError);
      expect(() => list[0] = 2, throwsUnsupportedError);
    });

    test('is detached from the builder list', () {
      late List<int> leaked;
      final list = buildList<int>((list) {
        list.add(1);
        leaked = list;
      });
      leaked.add(2);
      expect(list, [1]);
    });

    test('can be empty', () {
      expect(buildList<String>((_) {}), isEmpty);
    });
  });

  group('buildSet', () {
    test('returns distinct elements in insertion order', () {
      final Set<String> tags = buildSet((set) {
        set.add('dart');
        set.addAll(['kotlin', 'dart']);
      });
      expect(tags.toList(), ['dart', 'kotlin']);
    });

    test('returns an unmodifiable set', () {
      final set = buildSet<int>((set) => set.add(1));
      expect(() => set.add(2), throwsUnsupportedError);
    });
  });

  group('buildMap', () {
    test('returns the entries in insertion order', () {
      final Map<String, int> lengths = buildMap((map) {
        for (final word in ['pear', 'fig']) {
          map[word] = word.length;
        }
      });
      expect(lengths, {'pear': 4, 'fig': 3});
      expect(lengths.keys, ['pear', 'fig']);
    });

    test('returns an unmodifiable map', () {
      final map = buildMap<String, int>((map) => map['a'] = 1);
      expect(() => map['b'] = 2, throwsUnsupportedError);
    });

    test('does not change when the callback keeps its map', () {
      late Map<String, int> kept;
      final map = buildMap<String, int>((map) => kept = map..['a'] = 1);
      kept['b'] = 2;
      expect(map, {'a': 1});
    });
  });
}
