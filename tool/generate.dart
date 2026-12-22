/// Writes `doc/operators.md` and the animations in `doc/animations`.
///
/// Run it after changing a doc comment or an animation:
///
/// ```sh
/// dart run tool/generate.dart
/// ```
library;

import 'dart:io';

import 'src/generated.dart';

void main() {
  generatedFiles().forEach((path, content) {
    final file = File(path);
    if (file.existsSync() && file.readAsStringSync() == content) return;
    file
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
    print('Wrote $path');
  });
}
