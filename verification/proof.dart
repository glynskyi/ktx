import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

import 'package:pur/pur.dart';
import 'package:pur/translation.dart';

import 'source.dart';

/// Small verification conditions in quantifier-free integer arithmetic with
/// uninterpreted functions. Non-numeric values are opaque labels. A law
/// must hold under *every* assignment and interpretation of its callbacks.
/// No injectivity, purity beyond functional consistency or non-aliasing is
/// inferred by the SMT encoder.
class _Formula {
  final symbols = <String, String>{};
  String symbol(String id, [List<String> args = const []]) {
    final name = 'v_$id';
    if (!RegExp(r'^[a-zA-Z_]\w*$').hasMatch(id)) throw FormatException(id);
    final sort = RegExp('^(is|has|can)[A-Z]').hasMatch(id) ? 'Bool' : 'Int';
    final signature =
        '(declare-fun $name (${List.filled(args.length, 'Int').join(' ')}) $sort)';
    if (symbols.putIfAbsent(name, () => signature) != signature) {
      throw FormatException('arity $name');
    }
    return args.isEmpty ? name : '($name ${args.join(' ')})';
  }

  String term(Expression e) => switch (e) {
    IntegerLiteral(:final literal) => BigInt.parse(literal.lexeme).toString(),
    BooleanLiteral(:final value) => value.toString(),
    NullLiteral() => symbol('nil'),
    SimpleIdentifier() => symbol(e.name),
    ParenthesizedExpression() => term(e.expression),
    PrefixExpression()
        when e.operator.lexeme == '!' || e.operator.lexeme == '-' =>
      '(${e.operator.lexeme == '!' ? 'not' : '-'} ${term(e.operand)})',
    BinaryExpression() => binary(e),
    ConditionalExpression() =>
      '(ite ${term(e.condition)} ${term(e.thenExpression)} ${term(e.elseExpression)})',
    MethodInvocation(target: null, typeArguments: null) => symbol(
      e.methodName.name,
      e.argumentList.arguments.cast<Expression>().map(term).toList(),
    ),
    _ => throw FormatException('Unsupported term: $e'),
  };

  String binary(BinaryExpression e) {
    final op = switch (e.operator.lexeme) {
      '==' => '=',
      '!=' => 'distinct',
      '&&' => 'and',
      '||' => 'or',
      '~/' => 'div',
      '%' => 'mod',
      final o when ['<', '<=', '>', '>=', '+', '-', '*'].contains(o) => o,
      _ => throw FormatException('Unsupported operator: $e'),
    };
    return '($op ${term(e.leftOperand)} ${term(e.rightOperand)})';
  }

  String parse(String s) {
    final unit = parseString(content: 'bool property()=> $s;').unit;
    final body =
        (unit.declarations.single as FunctionDeclaration)
                .functionExpression
                .body
            as ExpressionFunctionBody;
    return term(body.expression);
  }
}

class Condition(final String title, final String when, final String goal);

extension type const _Check((String, String) pair) {
  String get label => pair.$1;
  String get expected => pair.$2;
}

class Proof(this.member, this.pattern, this.uses) {
  final Member member;

  /// A fixed theorem conclusion, optionally with operands chosen in @law.
  /// A null pattern means Pur translates the whole comment independently.
  final String? pattern;
  late final LawBinding binding = _bind();
  String get law => binding.text;
  int get lawLine => member.lineAt(binding.offset);
  final _used = <String>{};
  final _loops = <LoopLaw>[];

  void whileLoop(List<String> invariants, {required String decreases}) {
    final body = member.node as BlockFunctionBody;
    final loop = body.block.statements.whereType<WhileStatement>().single;
    _loops.add(LoopLaw(loop, invariants: invariants, decreases: decreases));
  }

  LawBinding _bind() {
    try {
      final node = member.declaration;
      final template = pattern;
      if (template == null) return LawBinding.collection(node);
      final choices = <String, Set<String>>{
        '_left': {'0', '1'},
        '_right': {'0', '1'},
        '_bias': {'0', '1'},
        '_quantifier': {'any', 'every'},
        '_direction': {'true', 'false'},
        '_largest': {'true', 'false'},
        '_empty': {'null', 'StateError'},
        '_then': {'this', 'null'},
        '_else': {'this', 'null'},
        '_width': {'size', 'step'},
        '_stride': {'size', 'step'},
        '_partial': {'partialWindows', 'true', 'false'},
        '_calls': {
          member.id == 'stableSortBy' ? 'list.length' : 'length',
          '0',
          '1',
        },
        '_occurrence': {'first', 'last'},
        '_projection': {
          r'$1',
          r'$2',
          if (member.id.startsWith('KtxTriple.')) r'$3',
        },
      };
      final patterns = [
        template,
        for (final loop in _loops) ...[...loop.invariants, loop.decreases],
      ];
      return LawBinding.bind(
        node,
        template,
        loops: _loops,
        parameters: {
          for (final name in RegExp(
            r'\b_\w+\b',
          ).allMatches(patterns.join(' ')).map((m) => m[0]!).toSet())
            name: ?choices[name],
        },
      );
    } on FormatException catch (e) {
      throw StateError('${member.location}: ${e.message}');
    }
  }

  /// Terms substituted into the *specification* side of the proof.
  String operand(String name) {
    _used.add(name);
    return binding.values[name]!;
  }

  void validateParameters() {
    final unused = binding.values.keys.toSet().difference(_used);
    if (unused.isNotEmpty) {
      throw StateError('${member.id}: unused operands $unused');
    }
  }

  late final CollectionEquation goal = collectionGoal(
    binding,
    member.node as FunctionBody,
  );
  final List<String> uses;
  final conditions = <Condition>[];
  final reductions = <String>[];
  final models = <String>[];
  void model(String source) => models.add(source);

  String? schema;
  CollectionEquation? equation;

  /// Translate the implementation and its law independently. Validate their
  /// shape before passing each side of the recurrence to the model.
  CollectionEquation derive(
    String input, {
    bool map = false,
    bool spread = false,
    String? destination,
  }) {
    if (member.consumed) throw StateError('Duplicate proof of ${member.id}');
    try {
      final result = translateCollection(member.node as FunctionBody);
      if (goal.source != input ||
          (goal.key != null) != map ||
          goal.spread != spread ||
          goal.destination != destination ||
          result.source != input ||
          (result.key != null) != map ||
          result.spread != spread ||
          result.destination != destination) {
        throw StateError(
          '${member.location}: unexpected iteration or output. ${result.toJson()}',
        );
      }
      member.consumed = true;
      return equation = result;
    } on UnsupportedTranslation catch (error) {
      throw StateError('${member.location}: $error');
    }
  }

  List<String> read(String template) {
    final operands = member.read(template);
    schema = template;
    return operands;
  }

  void prove(String title, String goal, {String given = 'true'}) {
    conditions.add(Condition(title, given, goal));
  }

  void equal(
    String title,
    String actual,
    String expected, {
    String given = 'true',
  }) {
    // Beta reduction and projection often leave identical terms. Keep
    // definitional equalities separate from solver obligations.
    if (actual == expected) {
      reductions.add('$title = $expected');
      return;
    }
    prove(title, '($actual) == ($expected)', given: given);
  }

  /// Simultaneous induction on the consumed prefix. State can include the
  /// output trace, a destination, pending accumulator and any ghost fields.
  /// Both sides start independently. The step uses *one* variable per
  /// corresponding state component (the induction hypothesis).
  void fold(
    String seed,
    String specSeed,
    String step,
    String specStep, {
    String given = 'true',
    String baseGiven = 'true',
  }) {
    equal('empty prefix', seed, specSeed, given: baseGiven);
    equal('append one arbitrary item', step, specStep, given: given);
  }

  /// Instantiate a proved theorem at a call. Equality of the actual
  /// argument vector implies equality of the outcomes, including errors.
  void call(String target, List<String> actual, List<String> expected) {
    if (!uses.contains(target) ||
        actual.length != expected.length ||
        actual.isEmpty) {
      throw StateError(target);
    }
    for (final (i, value) in actual.indexed) {
      equal('$target argument $i', value, expected[i]);
    }
  }
}

class Book(this.surface) {
  final Surface surface;
  final all = <String, Proof>{};
  Proof rule(String id, String? law, [List<String> uses = const []]) {
    final member = surface.members[id];
    if (member == null || all.containsKey(id)) {
      throw StateError('Missing or duplicated declaration $id');
    }
    return all[id] = Proof(member, law, uses);
  }

  Proof collection(String id) => rule(id, null);

  void close() {
    final missing = surface.members.keys.toSet().difference(all.keys.toSet());
    if (missing.isNotEmpty) throw StateError('No theorem for $missing');
    final done = <String>{}, active = <String>{};
    void visit(String id) {
      if (done.contains(id)) return;
      if (!active.add(id)) throw StateError('Circular proof at $id');
      final p = all[id];
      if (p == null ||
          !p.member.consumed ||
          (p.conditions.isEmpty && p.reductions.isEmpty) ||
          p.law.isEmpty) {
        throw StateError('Incomplete proof: $id');
      }
      p.validateParameters();
      p.uses.forEach(visit);
      active.remove(id);
      done.add(id);
    }

    all.keys.forEach(visit);
  }
}

class Batch {
  final _commands = StringBuffer('(set-logic QF_UFLIA)\n');
  final _checks = <_Check>[];
  int get count => _checks.length ~/ 2;
  String get smt => '$_commands(exit)\n';
  void add(Proof p, {String? refute}) {
    if (refute != null &&
        p.conditions.where((c) => c.title == refute).length != 1) {
      throw StateError(
        'Unknown or ambiguous challenge ${p.member.id}: $refute',
      );
    }
    for (final c in p.conditions.where(
      (c) => refute == null || c.title == refute,
    )) {
      final label =
          '${p.member.path}:${p.lawLine} (${p.member.id}) / ${c.title}';
      final f = _Formula();
      try {
        final given = f.parse(c.when), goal = f.parse(c.goal);
        _commands
          ..writeln('; $label')
          ..writeln('(push 1)');
        f.symbols.values.forEach(_commands.writeln);
        _commands
          ..writeln('(assert $given)')
          ..writeln('(check-sat)')
          ..writeln('(assert (not $goal))')
          ..writeln('(check-sat)')
          ..writeln('(pop 1)');
        _checks.add(_Check(('$label (assumptions)', 'sat')));
        _checks.add(
          _Check(('$label\n  @law ${p.law}', refute == null ? 'unsat' : 'sat')),
        );
      } catch (e) {
        throw StateError('$label\n${c.when} |- ${c.goal}\n$e');
      }
    }
  }

  void validate(String output) {
    final lines = const LineSplitter().convert(output);
    if (lines.length != _checks.length || lines.isEmpty) {
      throw StateError(
        'Invalid solver transcript (${lines.length}/${_checks.length})',
      );
    }
    final errors = <String>[];
    for (final (i, check) in _checks.indexed) {
      if (lines[i].trim() != check.expected) {
        final explanation = switch ((check.expected, lines[i].trim())) {
          ('unsat', 'sat') => 'Counterexample found in the model.',
          ('sat', 'unsat') => 'The expected witness does not exist.',
          _ => 'Expected ${check.expected}, received ${lines[i]}.',
        };
        errors.add('${check.label}\n  $explanation');
      }
    }
    if (errors.isNotEmpty) throw StateError(errors.join('\n'));
  }

  Future<void> run(String solver) async {
    final scratch = Directory.systemTemp.createTempSync('pur_proof_');
    try {
      final file = File('${scratch.path}/goals.smt2')..writeAsStringSync(smt);
      final args = switch (solver) {
        'z3' => ['-T:60', file.path],
        'cvc5' => ['--incremental', '--tlimit=60000', file.path],
        _ => throw ArgumentError(solver),
      };
      final process = await Process.run(solver, args);
      if (process.exitCode != 0) {
        final log = '${process.stderr}\n${process.stdout}'
            .split('\n')
            .where((s) => s != 'sat' && s != 'unsat');
        throw StateError('$solver: ${log.take(10).join("\n")}');
      }
      validate(process.stdout as String);
    } finally {
      scratch.deleteSync(recursive: true);
    }
  }
}
