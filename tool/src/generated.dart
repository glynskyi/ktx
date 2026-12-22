/// The files that are generated from the source.
library;

import 'animations.dart';
import 'reference.dart';

/// The content of every generated file by its path.
Map<String, String> generatedFiles() => {
  'doc/operators.md': operatorsPage(readMembers()),
  for (final MapEntry(key: name, value: scene) in animations().entries)
    'doc/animations/$name.svg': scene.toSvg(),
};
