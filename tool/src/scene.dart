/// Draws what an operator does to a collection as an animated SVG.
///
/// The picture needs no script, so it also moves in an `<img>` of a README or
/// of an API page. Where it cannot move, or when the reader prefers reduced
/// motion, it shows the finished result.
library;

import 'dart:math';

import 'package:ktx/ktx.dart';

/// The colors of the KTX logo.
enum Tint {
  red('#FF7BA8', '#FF2D6B'),
  gold('#FFE066', '#FF9A1F'),
  teal('#5CFFAE', '#0FCFCB'),
  blue('#7AD0FF', '#2F86FF'),
  violet('#EA92FF', '#9A6BFF'),
  plain('#FFFFFF', '#D8CBFF');

  const Tint(this.light, this.dark);

  final String light;
  final String dark;
}

/// An element of an animated collection.
///
/// A tile is followed by its identity: one that an operator returns is the one
/// that went in. A tile that an operator computed names its source in [from].
final class Tile {
  Tile(this.label, this.tint, {this.from});

  final Object label;
  final Tint tint;
  final Tile? from;

  int get number => label as int;
  String get color => tint.name;

  @override
  String toString() => '$label';
}

/// What sets the rhythm of an animation.
enum Pace {
  /// The elements are taken one at a time, and each result follows at once.
  element(.6),

  /// The elements of one result move together.
  group(.85),

  /// The results are picked one after another; other elements do not move.
  result(.6),

  /// The elements are taken one at a time, and the result appears at the end.
  total(.6),

  /// Every element is only looked at, and then the result drops.
  search(.45);

  const Pace(this.gap);

  /// The seconds between two steps.
  final double gap;
}

/// Some tiles in a box, with an optional text below it.
typedef Box = ({String? label, List<Tile> tiles});

/// Turns what an operator returned into the boxes that show it.
List<Box> boxesOf(Object? output, [List<String>? labels]) {
  final boxes = switch (output) {
    final Tile tile => [
      (label: null, tiles: [tile]),
    ],
    final List<Tile> tiles => [(label: null, tiles: tiles)],
    final List<List<Tile>> lists => [
      for (final tiles in lists) (label: null, tiles: tiles),
    ],
    final List<(Tile, Tile)> pairs => [
      for (final pair in pairs) (label: null, tiles: pair.toList()),
    ],
    (final List<Tile> first, final List<Tile> second) => [
      (label: null, tiles: first),
      (label: null, tiles: second),
    ],
    final Map<String, List<Tile>> map => map.mapToList(
      (key, tiles) => (label: key, tiles: tiles),
    ),
    final Map<String, Tile> map => map.mapToList(
      (key, tile) => (label: key, tiles: [tile]),
    ),
    _ => throw ArgumentError.value(output, 'output', 'Cannot be drawn'),
  };
  return [
    for (final (index, (:label, :tiles)) in boxes.indexed)
      (label: labels?[index] ?? label, tiles: tiles),
  ];
}

/// An operator, its input and its result.
final class Scene {
  Scene({
    required this.code,
    required this.input,
    required this.output,
    required this.pace,
    this.best,
  });

  /// The call to show.
  final String code;

  /// One row of boxes for each collection that goes in.
  final List<List<Box>> input;

  final List<Box> output;
  final Pace pace;

  /// The best element among the first ones, for a [Pace.search].
  final Tile Function(int seen)? best;

  static const _width = 640.0;
  static const _barHeight = 54.0;
  static const _space = 34.0;
  static const _padding = 8.0;
  static const _betweenTiles = 7.0;
  static const _betweenBoxes = 16.0;

  /// The seconds before the first step, of a tile on its way, of the finished
  /// result, and of its disappearance.
  static const _start = .8;
  static const _travel = 1.05;
  static const _hold = 2.3;
  static const _fade = .35;

  late final double _size = _tileSize();
  late final double _boxHeight = _size + 2 * _padding;
  late final double _total;

  final _css = StringBuffer();
  final _still = StringBuffer();
  final _moving = StringBuffer();
  var _animations = 0;

  /// Draws the scene.
  String toSvg() {
    // Lay out the input, the bar with the call, and the output below it.
    final at = <Tile, Point<double>>{};
    final left = (_width - input.maxOf(_rowWidth)) / 2;
    var y = 28.0;
    for (final row in input) {
      for (final (box, x) in _placed(row, left)) {
        _still.write(_box(x, y, box.tiles.length));
        for (final (index, tile) in box.tiles.indexed) {
          at[tile] = _slot(x, y, index);
          _still.write(_tile(tile, at[tile]!));
        }
      }
      y += _boxHeight + 10;
    }
    final barY = y - 10 + _space;
    final outputY = barY + _barHeight + _space;
    final hasLabels = output.any((box) => box.label != null);
    final height = outputY + _boxHeight + (hasLabels ? 26 : 0) + 28;

    // Decide on which step each tile moves.
    final row = input.first;
    final stepOf = {
      for (final (index, tile) in row.expand((box) => box.tiles).indexed)
        tile: index,
      if (row.length > 1)
        for (final (index, box) in row.indexed)
          for (final tile in box.tiles) tile: index,
    };
    final results = <_Result>[];
    final boxes = _placed(output, (_width - _rowWidth(output)) / 2).toList();
    for (final (group, (box, x)) in boxes.indexed) {
      for (final (index, tile) in box.tiles.indexed) {
        final source = at.containsKey(tile) ? tile : tile.from;
        results.add((
          tile: tile,
          source: source,
          group: group,
          to: _slot(x, outputY, index),
          step: switch (pace) {
            Pace.element => stepOf[source] ?? 0,
            Pace.group => group,
            Pace.result => results.length,
            Pace.total || Pace.search => stepOf.length,
          },
        ));
      }
    }
    final used = results.map((result) => result.source).toSet();
    final dropped = switch (pace) {
      Pace.result || Pace.search => <Tile>[],
      _ => at.keys.filterNot(used.contains),
    };
    final lastStep = [
      ...results.map((result) => result.step),
      ...dropped.map((tile) => stepOf[tile] ?? 0),
    ].max;
    _total = _time(lastStep) + _travel + _hold + _fade;

    // Everything passes behind the middle of the bar.
    final behindBar = barY + _barHeight / 2 - _size / 2;
    _drawFrames(at, stepOf, results, dropped);
    _drawOutputBoxes(boxes, outputY, results);
    for (final result in results) {
      _drawResult(result, at, behindBar);
    }
    for (final tile in dropped) {
      _drawFall(tile, at[tile]!, behindBar, stepOf[tile] ?? 0, 0);
    }
    if (best != null) _drawBest(at, lastStep);

    var fontSize = 23.0;
    while (code.length * fontSize * .61 > _width - 96) {
      fontSize -= .5;
    }
    final tints = {
      for (final tile in [...at.keys, ...results.map((r) => r.tile)]) tile.tint,
    };
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${_n(_width)} '
        '${_n(height)}" width="${_n(_width)}" height="${_n(height)}" '
        'font-family="ui-monospace,SFMono-Regular,Menlo,Consolas,monospace" '
        'font-weight="700" text-anchor="middle">\n'
        '<style>.a{animation:${_total.toStringAsFixed(2)}s linear infinite}\n'
        '$_css@media(prefers-reduced-motion:reduce){.a{animation:none}}'
        '</style>\n'
        '<defs>${_gradient('bg', ['#5B21C9', '#32128A', '#170A4D'])}'
        '${tints.map((t) => _gradient(t.name, [t.light, t.dark])).join()}'
        '</defs>\n'
        '<rect width="${_n(_width)}" height="${_n(height)}" rx="24" '
        'fill="url(#bg)"/>\n'
        '$_still\n$_moving'
        '<rect x="28" y="${_n(barY)}" width="${_n(_width - 56)}" '
        'height="${_n(_barHeight)}" rx="16" fill="#F6F1FF"/>\n'
        '<text x="${_n(_width / 2)}" '
        'y="${_n(barY + _barHeight / 2 + fontSize * .34)}" '
        'font-size="${_n(fontSize)}" fill="#2A1070">${_escape(code)}</text>\n'
        '</svg>\n';
  }

  /// Marks the elements that are read on each step.
  void _drawFrames(
    Map<Tile, Point<double>> at,
    Map<Tile, int> stepOf,
    List<_Result> results,
    List<Tile> dropped,
  ) {
    final read = <int, List<Tile>>{};
    if (pace == Pace.search) {
      stepOf.forEach((tile, step) => read[step] = [tile]);
    } else {
      for (final (:source, :step, tile: _, group: _, to: _) in results) {
        if (source != null) (read[step] ??= []).add(source);
      }
      for (final tile in dropped) {
        (read[stepOf[tile] ?? 0] ??= []).add(tile);
      }
    }
    for (final MapEntry(key: step, value: tiles) in read.entries) {
      final x = tiles.map((tile) => at[tile]!.x);
      final y = tiles.map((tile) => at[tile]!.y);
      final from = _time(step) - .3;
      final to = from + min(pace.gap, .85);
      _animate(
        '<rect x="${_n(x.min - 4)}" y="${_n(y.min - 4)}" '
        'width="${_n(x.max - x.min + _size + 8)}" '
        'height="${_n(y.max - y.min + _size + 8)}" rx="${_n(_size * .3)}" '
        'fill="none" stroke="#fff" stroke-width="3.5"/>',
        [
          (from, 'opacity:0'),
          (from + .12, 'opacity:1'),
          (to, 'opacity:1'),
          (to + .12, 'opacity:0'),
        ],
        isPartOfResult: false,
      );
    }
  }

  /// Draws the boxes of the result, which appear with their first element.
  void _drawOutputBoxes(
    List<(Box, double)> boxes,
    double y,
    List<_Result> results,
  ) {
    for (final (group, (box, x)) in boxes.indexed) {
      final steps = results.where((r) => r.group == group).map((r) => r.step);
      final appears = _time(steps.minOrNull ?? 0) + _travel * .55;
      final center = x + _boxWidth(box.tiles.length) / 2;
      final label = box.label;
      _animate(
        '${_box(x, y, box.tiles.length)}'
        '${label == null ? '' : '<text x="${_n(center)}" '
                  'y="${_n(y + _boxHeight + 21)}" font-size="16" '
                  'fill="#fff">${_escape(label)}</text>'}',
        [(appears, 'opacity:0'), (appears + .25, 'opacity:1')],
        isPartOfResult: true,
      );
    }
  }

  /// Moves a result from its source, or out of the bar, to its place.
  void _drawResult(
    _Result result,
    Map<Tile, Point<double>> at,
    double behindBar,
  ) {
    final (:tile, :source, :to, :step, group: _) = result;
    final from = source == null ? Point(to.x, behindBar) : at[source]!;
    final start = _time(step);
    final middle = start + _travel * .48;
    // The straight way from the source crosses the bar here.
    final crossing = Point(
      from.x + (to.x - from.x) * (behindBar - from.y) / max(1, to.y - from.y),
      behindBar,
    );
    final isComputed = !identical(tile, source);
    if (isComputed && source != null) {
      _drawFall(source, from, behindBar, step, crossing.x - from.x);
    }
    _animate(_tile(tile, to), [
      if (isComputed)
        (middle, 'opacity:0;${_shift(crossing - to)}')
      else ...[
        (start, 'opacity:0;${_shift(from - to)}'),
        (start + .01, 'opacity:1;${_shift(from - to)};$_speedUp'),
      ],
      (middle + .02, 'opacity:1;${_shift(crossing - to)};$_slowDown'),
      (start + _travel, 'opacity:1;transform:none'),
    ], isPartOfResult: true);
  }

  /// Lets [tile] disappear behind the bar.
  void _drawFall(
    Tile tile,
    Point<double> from,
    double behindBar,
    int step,
    double dx,
  ) {
    final start = _time(step);
    final middle = start + _travel * .48;
    _animate(_tile(tile, from), [
      (start, 'opacity:0'),
      (start + .01, 'opacity:1;transform:none;$_speedUp'),
      (middle, 'opacity:1;${_shift(Point(dx, behindBar - from.y))}'),
      (middle + .01, 'opacity:0'),
    ], isPartOfResult: false);
  }

  /// Points at the best element so far.
  void _drawBest(Map<Tile, Point<double>> at, int lastStep) {
    final count = input.first.sumOf((box) => box.tiles.length);
    for (var seen = 1; seen <= count; seen++) {
      final Point(:x, :y) = at[best!(seen)]!;
      final from = _time(seen - 1) - .1;
      final to = _time(seen == count ? lastStep : seen) - .1;
      _animate(
        '<path d="M${_n(x + _size / 2)} ${_n(y + _size + 13)}l8 12h-16z" '
        'fill="#FFE066"/>',
        [
          (from, 'opacity:0'),
          (from + .1, 'opacity:1'),
          (to, 'opacity:1'),
          (to + .1, 'opacity:0'),
        ],
        isPartOfResult: false,
      );
    }
  }

  /// Draws [svg] with an animation of its own through [stops], each a time in
  /// seconds and a style.
  ///
  /// It is visible without animation when it [isPartOfResult], and then it
  /// also stays until the picture fades out.
  void _animate(
    String svg,
    List<(double, String)> stops, {
    required bool isPartOfResult,
  }) {
    final name = 'k${_animations++}';
    final all = [
      (0.0, stops.first.$2),
      ...stops,
      if (isPartOfResult) (_total - _fade, stops.last.$2),
      (_total, 'opacity:0'),
    ];
    _css.write('@keyframes $name{');
    for (final (index, (time, style)) in all.indexed) {
      final percent = (time / _total * 100).toStringAsFixed(2);
      final isShared = index < all.lastIndex && all[index + 1].$2 == style;
      _css.write(isShared ? '$percent%,' : '$percent%{$style}');
    }
    _css.write('}\n');
    _moving.write(
      '<g class="a" style="animation-name:$name"'
      '${isPartOfResult ? '' : ' opacity="0"'}>$svg</g>\n',
    );
  }

  static const _speedUp =
      'animation-timing-function:cubic-bezier(.45,0,.85,.55)';
  static const _slowDown =
      'animation-timing-function:cubic-bezier(.15,.45,.4,1)';

  static String _shift(Point<double> by) =>
      'transform:translate(${_n(by.x)}px,${_n(by.y)}px)';

  double _time(int step) => _start + step * pace.gap;

  /// The largest size at which every row fits.
  double _tileSize() {
    final rows = [...input, output];
    var size = 48.0;
    while (rows.any((row) => _rowWidth(row, size) > _width - 40)) {
      size--;
    }
    return size;
  }

  double _boxWidth(int count, [double? size]) =>
      max(1, count) * (size ?? _size) +
      max(0, count - 1) * _betweenTiles +
      2 * _padding;

  double _rowWidth(List<Box> row, [double? size]) =>
      row.sumOf((box) => _boxWidth(box.tiles.length, size)) +
      _betweenBoxes * (row.length - 1);

  /// The boxes of [row] with their horizontal positions, starting at [x].
  Iterable<(Box, double)> _placed(List<Box> row, double x) sync* {
    var next = x;
    for (final box in row) {
      yield (box, next);
      next += _boxWidth(box.tiles.length) + _betweenBoxes;
    }
  }

  /// The place of the tile with [index] in the box at [x], [y].
  Point<double> _slot(double x, double y, int index) =>
      Point(x + _padding + index * (_size + _betweenTiles), y + _padding);

  String _box(double x, double y, int count) =>
      '<rect x="${_n(x)}" y="${_n(y)}" width="${_n(_boxWidth(count))}" '
      'height="${_n(_boxHeight)}" rx="${_n(_boxHeight * .28)}" fill="#fff" '
      'fill-opacity=".14"/>';

  String _tile(Tile tile, Point<double> at) {
    final text = '${tile.label}';
    final fontSize = _size * (text.length > 2 ? .36 : .46);
    return '<rect x="${_n(at.x)}" y="${_n(at.y)}" width="${_n(_size)}" '
        'height="${_n(_size)}" rx="${_n(_size * .24)}" '
        'fill="url(#${tile.tint.name})"/>'
        '<text x="${_n(at.x + _size / 2)}" '
        'y="${_n(at.y + _size / 2 + fontSize * .35)}" '
        'font-size="${_n(fontSize)}" fill="#1D0C5E">${_escape(text)}</text>';
  }

  static String _gradient(String id, List<String> colors) =>
      '<linearGradient id="$id" x2="1" y2="1">'
      '${[for (final (index, color) in colors.indexed) //
      '<stop offset="${index / (colors.length - 1)}" stop-color="$color"/>'].join()}'
      '</linearGradient>';
}

/// A tile of the result: where it comes from, where it goes, and when.
typedef _Result = ({
  Tile tile,
  Tile? source,
  int group,
  Point<double> to,
  int step,
});

String _n(double value) =>
    value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');

String _escape(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');
