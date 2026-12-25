import 'dart:io';

import 'source.dart';

/// Print proposed declarations for a manual diff when porting to a new
/// archive. Running this tool never updates the trusted baseline.
Future<void> main(List<String> args) async {
  final surface = Surface(
    args.isEmpty ? await Surface.package() : Directory(args.single),
  );
  stdout.write(surface.header);
}
