/// The operators that have an animation in `doc/animations`.
library;

import 'package:ktx/ktx.dart';

import 'scene.dart';

/// The animations by the name of their operator.
///
/// Each result comes from the operator itself, so an animation cannot show
/// something else than the library does.
Map<String, Scene> animations() {
  List<Tile> tiles(Map<int, Tint> of) => of.mapToList(Tile.new);
  Tile letter(String label) => Tile(label, Tint.plain);

  final rainbow = tiles({
    1: Tint.red,
    2: Tint.gold,
    3: Tint.teal,
    4: Tint.blue,
    5: Tint.violet,
  });
  final repeated = tiles({
    1: Tint.red,
    2: Tint.teal,
    3: Tint.gold,
    4: Tint.red,
    5: Tint.teal,
    6: Tint.red,
  });
  final unsorted = tiles({
    4: Tint.blue,
    1: Tint.red,
    5: Tint.violet,
    3: Tint.teal,
    2: Tint.gold,
  });
  final letters = ['a', 'b', 'c', 'd'].map(letter).toList();
  final nested = [
    rainbow.sublist(0, 2),
    rainbow.sublist(2, 3),
    rainbow.sublist(3),
  ];
  final pairs = rainbow.take(3).zip(letters);

  Scene scene(
    List<Tile> input,
    String code,
    Pace pace,
    Object? output, [
    List<String>? labels,
  ]) => Scene(
    code: code,
    input: [boxesOf(input)],
    output: boxesOf(output, labels),
    pace: pace,
  );

  return {
    'mapNotNull': scene(
      rainbow,
      '.mapNotNull((n) => n.isEven ? n * 10 : null)',
      Pace.element,
      rainbow.mapNotNull(
        (n) => n.number.isEven ? Tile(n.number * 10, n.tint, from: n) : null,
      ),
    ),
    'mapIndexed': scene(
      rainbow,
      '.mapIndexed((index, n) => index * n)',
      Pace.element,
      rainbow.mapIndexed((index, n) => Tile(index * n.number, n.tint, from: n)),
    ),
    'filterNot': scene(
      rainbow,
      '.filterNot((n) => n.isEven)',
      Pace.element,
      rainbow.filterNot((n) => n.number.isEven),
    ),
    'distinctBy': scene(
      repeated,
      '.distinctBy((tile) => tile.color)',
      Pace.element,
      repeated.distinctBy((tile) => tile.color),
    ),
    'partition': scene(
      rainbow,
      '.partition((n) => n.isEven)',
      Pace.element,
      rainbow.partition((n) => n.number.isEven),
      ['true', 'false'],
    ),
    'chunked': scene(rainbow, '.chunked(2)', Pace.group, rainbow.chunked(2)),
    'windowed': scene(rainbow, '.windowed(3)', Pace.group, rainbow.windowed(3)),
    'zip': Scene(
      code: '.zip(letters)',
      input: [boxesOf(rainbow), boxesOf(letters)],
      output: boxesOf(rainbow.zip(letters)),
      pace: Pace.group,
    ),
    'zipWithNext': scene(
      rainbow,
      '.zipWithNext()',
      Pace.group,
      rainbow.zipWithNext(),
    ),
    'unzip': Scene(
      code: '.unzip()',
      input: [boxesOf(pairs)],
      output: boxesOf(pairs.unzip()),
      pace: Pace.element,
    ),
    'flatten': Scene(
      code: '.flatten()',
      input: [boxesOf(nested)],
      output: boxesOf(nested.flatten()),
      pace: Pace.element,
    ),
    'runningFold': scene(
      rainbow,
      '.runningFold(0, (sum, n) => sum + n)',
      Pace.element,
      rainbow.runningFold(
        Tile(0, Tint.plain),
        (sum, n) => Tile(sum.number + n.number, n.tint, from: n),
      ),
    ),
    'sumOf': scene(
      rainbow,
      '.sumOf((n) => n * n)',
      Pace.total,
      Tile(rainbow.sumOf((n) => n.number * n.number), Tint.plain),
    ),
    'maxBy': Scene(
      code: '.maxBy((tile) => tile.number)',
      input: [boxesOf(unsorted)],
      output: boxesOf(unsorted.maxBy((tile) => tile.number)),
      pace: Pace.search,
      best: (seen) => unsorted.take(seen).maxBy((tile) => tile.number),
    ),
    'sortedBy': scene(
      unsorted,
      '.sortedBy((tile) => tile.number)',
      Pace.result,
      unsorted.sortedBy((tile) => tile.number),
    ),
    'groupBy': scene(
      repeated,
      '.groupBy((tile) => tile.color)',
      Pace.element,
      repeated.groupBy((tile) => tile.color),
    ),
    'associateBy': scene(
      repeated,
      '.associateBy((tile) => tile.color)',
      Pace.element,
      repeated.associateBy((tile) => tile.color),
    ),
    'eachCount': scene(
      repeated,
      '.groupingBy((tile) => tile.color).eachCount()',
      Pace.total,
      repeated
          .groupingBy((tile) => tile.tint)
          .eachCount()
          .toList()
          .associate((entry) => (entry.$1.name, Tile(entry.$2, entry.$1))),
    ),
    'takeLast': scene(
      rainbow,
      '.takeLast(2)',
      Pace.element,
      rainbow.takeLast(2),
    ),
    'dropLast': scene(
      rainbow,
      '.dropLast(2)',
      Pace.element,
      rainbow.dropLast(2),
    ),
    'slice': scene(
      rainbow,
      '.slice([3, 0, 2])',
      Pace.result,
      rainbow.slice([3, 0, 2]),
    ),
  };
}
