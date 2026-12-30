// Compile with `dart compile exe tool/benchmark_windows.dart -o /tmp/windows`.
// Run each case in a fresh process so peak RSS belongs to just that case.
// For example, run `/tmp/windows list 60000 256` several times per version.
import 'dart:io';

import 'package:ktx/ktx.dart';

/// Measures the same sliding average with direct, buffered and copied windows.
void main(List<String> args) {
  if (args.length != 3 || !const ['list', 'lazy', 'copies'].contains(args[0])) {
    stderr.writeln('Usage: windows list|lazy|copies <length> <width>');
    exitCode = 64;
    return;
  }
  final values = List.generate(int.parse(args[1]), (i) => i % 23);
  final width = int.parse(args[2]);
  final lazy = values.map((value) => value);
  final timer = Stopwatch()..start();
  final results = switch (args[0]) {
    'list' => values.windowedTransform(width, (w) => w.average),
    'lazy' => lazy.windowedTransform(width, (w) => w.average),
    _ => values.windowed(width).map((w) => w.average).toList(),
  };
  timer.stop();
  final peak = ProcessInfo.maxRss;
  stdout.writeln(
    '${args[0]} ${results.length} results, checksum ${results.sum}, '
    '${timer.elapsedMicroseconds} us, '
    '${(peak / (1024 * 1024)).toStringAsFixed(2)} MiB peak RSS',
  );
}
