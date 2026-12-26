import 'dart:io';
import 'dart:isolate';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// The entire published library, including the compatibility entry point.
/// Signatures, imports, defaults, typedefs and ownership are locked separately
/// from executable tokens. Bodies must go through a rule, even for helpers.
class Surface {
  final String version;
  final sources = <String, String>{};
  final members = <String, Member>{};
  final _headers = <String>[];
  String get header => '${_headers.join('\n')}\n'.replaceAll('… ', '…\n');

  static Future<Directory> package() async {
    final uri = await Isolate.resolvePackageUri(
      Uri.parse('package:ktx/ktx.dart'),
    );
    return File.fromUri(uri!).parent.parent;
  }

  static String _version(Directory root) {
    final manifest = File(p.join(root.path, 'pubspec.yaml'));
    return switch (loadYaml(manifest.readAsStringSync())) {
      {'name': 'ktx', 'version': final String version} => version,
      _ => throw StateError(
        'Expected a versioned ktx package at ${root.path}.',
      ),
    };
  }

  Surface(Directory root, {Map<String, String> edits = const {}})
    : version = _version(root) {
    final base = Directory(p.join(root.path, 'lib'));
    final files =
        base
            .listSync(recursive: true, followLinks: false)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      final path = p.relative(file.path, from: root.path);
      final unit = parseString(
        content: sources[path] = edits[path] ?? file.readAsStringSync(),
        path: path,
      ).unit;
      final excluded = <int, int>{};
      void add(String id, AstNode code, {bool internal = false}) {
        if (members.containsKey(id)) throw StateError('Duplicate $id');
        final private =
            internal ||
            id.split('.').any((s) => s.startsWith('_')) ||
            path.endsWith('/internal.dart') ||
            path.endsWith('/meta.dart');
        members[id] = Member(
          id,
          path,
          unit.lineInfo.getLocation(code.offset).lineNumber,
          code,
          private,
        );
        excluded[(code is AnnotatedNode
                    ? code.firstTokenAfterCommentAndMetadata
                    : code.beginToken)
                .offset] =
            code.endToken.end;
      }

      void visit(String owner, NodeList<ClassMember> nodes) {
        for (final node in nodes) {
          switch (node) {
            case MethodDeclaration(:final name, :final body):
              add('$owner.${name.lexeme}', body);
            case ConstructorDeclaration(:final name):
              add('$owner.${name?.lexeme ?? 'new'}', node);
            case FieldDeclaration(:final fields):
              if (!fields.isFinal ||
                  fields.isLate ||
                  fields.variables.length != 1) {
                throw StateError('Unexpected field');
              }
              add('$owner.${fields.variables.single.name.lexeme}', node);
            default:
              throw StateError('Unsupported member in $owner: $node');
          }
        }
      }

      for (final d in unit.declarations) {
        switch (d) {
          case ClassDeclaration():
            visit(d.namePart.typeName.lexeme, d.body.members);
          case ExtensionDeclaration():
            visit(d.name!.lexeme, d.body.members);
          case FunctionDeclaration():
            add(d.name.lexeme, d.functionExpression.body);
          case TopLevelVariableDeclaration():
            add(d.variables.variables.single.name.lexeme, d, internal: true);
          case GenericTypeAlias():
            break;
          default:
            throw StateError('Unsupported declaration $d');
        }
      }
      final words = <String>[];
      for (var t = unit.beginToken; !t.isEof; t = t.next!) {
        final end = excluded[t.offset];
        if (end != null) {
          words.add('…');
          while (t.end < end) {
            t = t.next!;
          }
        } else {
          words.add(t.lexeme);
        }
      }
      _headers.add('$path\n${words.join(" ")}');
    }
  }

  void checkHeader(File lock) {
    if (header != lock.readAsStringSync()) {
      throw StateError(
        'The ktx surface changed. Review declarations, imports and defaults.',
      );
    }
  }
}

List<String> tokens(AstNode node) {
  final output = <String>[];
  for (
    var t = (node is AnnotatedNode
        ? node.firstTokenAfterCommentAndMetadata
        : node.beginToken);
    ;
    t = t.next!
  ) {
    output.add(t.lexeme);
    if (t == node.endToken) return output;
  }
}

class Member(this.id, this.path, this.line, this.node, this.internal) {
  final String id, path;
  final int line;
  final AstNode node;
  final bool internal;
  AnnotatedNode get declaration => node.thisOrAncestorOfType<AnnotatedNode>()!;
  int lineAt(int offset) =>
      (node.root as CompilationUnit).lineInfo.getLocation(offset).lineNumber;
  String get location => '$path:$line ($id)';
  late final body = tokens(node).join(' ');
  late final compact = body.replaceAll(RegExp(r'\s+'), '');
  bool consumed = false;

  /// A closed instruction schema. «a|b» is a finite operand choice, never
  /// arbitrary text. Check the reconstructed *token sequence* too. This
  /// prevents unexpected statements and accidental identifier concatenation.
  List<String> read(String template) {
    if (consumed) throw StateError('Duplicate proof of $location');
    final slots = RegExp('«([^»]*)»');
    final stripped = template.replaceAll(RegExp(r'\s+'), '');
    final pattern = StringBuffer('^');
    var pos = 0;
    for (final slot in slots.allMatches(stripped)) {
      pattern.write(RegExp.escape(stripped.substring(pos, slot.start)));
      pattern.write('(${slot[1]!.split('|').map(RegExp.escape).join('|')})');
      pos = slot.end;
    }
    pattern.write(RegExp.escape(stripped.substring(pos)));
    pattern.write(r'$');
    final match = RegExp(pattern.toString()).firstMatch(compact);
    Never reject() => throw StateError(
      '$location: unsupported implementation.\n  $body\n  Expected $template',
    );
    if (match == null) reject();
    final args = <String>[];
    final program = template.replaceAllMapped(slots, (slot) {
      final choice = slot[1]!
          .split('|')
          .firstWhere(
            (s) => s.replaceAll(RegExp(r'\s+'), '') == match[args.length + 1],
          );
      args.add(choice);
      return choice;
    });
    final String reconstructed;
    if (node is FunctionBody) {
      final ast = parseString(content: 'dynamic f() $program').unit;
      reconstructed = tokens(
        (ast.declarations.single as FunctionDeclaration)
            .functionExpression
            .body,
      ).join(' ');
    } else {
      reconstructed = program.trim();
    }
    if (reconstructed != body) reject();
    consumed = true;
    return args;
  }
}
