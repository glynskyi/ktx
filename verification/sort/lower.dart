import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';

import '../source.dart';
import 'schema.dart';

/// The closed schemas account for every executable token, including the
/// non-local control structure. Lower the instructions below from the AST.
/// The frame decomposition, invariants and ghost code are reviewed by hand.
final class SortProgram {
  final steps = <String, String>{};
  final locations = <String, String>{};
  final commits = <String, String>{};

  SortProgram(Surface src) {
    src.checkHeader(File('surface.lock'));
    Member bind(String id, String pattern) {
      final member = src.members[id] ?? (throw StateError('Missing $id'));
      member.read(pattern);
      locations[id] = '${member.path}:${member.line}';
      return member;
    }

    final run =
        bind('_runLength', runPattern).node as TopLevelVariableDeclaration;
    steps['run'] =
        'const RunLength: nat := ${_expr(run.variables.variables.single.initializer!)}';
    final sort = bind('stableSort', sortPattern);
    final by = bind('stableSortBy', byPattern);
    commits[sort.id] = _checkCommit(sort);
    commits[by.id] = _checkCommit(by);
    // The record path sorts an identity list of integers with the same
    // comparator on projected elements. It therefore enters the ordinary
    // kernel once (int is not Record). The schema fixes the whole branch.
    final body = (sort.node as BlockFunctionBody).block.statements;
    _sort([...body.take(2), ...body.skip(3)]);
    final gather = bind(
      'elementsAt',
      '=>storesRecords<T>()?[for(final index in indices)source[index]]:List.generate(indices.length,(index)=>source[«indices[index]|index»]);',
    );
    final expression =
        (gather.node as ExpressionFunctionBody).expression
            as ConditionalExpression;
    final generated = expression.elseExpression as MethodInvocation;
    final getter =
        generated.argumentList.arguments.last.argumentExpression
            as FunctionExpression;
    final lookup = (getter.body as ExpressionFunctionBody).expression;
    steps['gather'] =
        'items := seq(|indices|, index requires 0 <= index < |indices| => ${_expr(lookup)});';
    _by((by.node as BlockFunctionBody).block.statements);
    for (final entry in _delegates.entries) {
      bind(entry.key, entry.value);
    }
  }

  /// Materialize all instructions. Missing, duplicated or stale tags are errors.
  String render(String template) {
    final pending = {...steps};
    final markers = RegExp(r'^( *)[^\n]*? // dart:(\w+)$', multiLine: true);
    final proof = template.replaceAllMapped(markers, (m) {
      final tag = m[2]!;
      final op = pending.remove(tag);
      if (op == null) throw StateError('Unknown or repeated instruction $tag');
      return '${m[1]}$op // dart:$tag';
    });
    if (pending.isNotEmpty) {
      throw StateError('Unbound instructions: ${pending.keys}');
    }
    return proof;
  }

  void _sort(List<Statement> s) {
    steps['size'] = _decl(s[0]);
    steps['cut'] = 'if ${_expr((s[1] as IfStatement).expression)} { return; }';
    steps['snapshot'] = _decl(s[2]);
    final seed = _loop(s[3]);
    steps['startSeed'] = _init(seed);
    steps['seedLoop'] = 'while ${_expr(seed.condition!)}';
    steps['nextSeed'] = _step(seed.updaters.single);
    final runs = _block((s[3] as ForStatement).body);
    steps['seedEnd'] = _decl(runs[0]);
    final add = _loop(runs[1]);
    // The local insertion run starts at zero and ends at its slice length.
    final initial =
        add.variables.variables.single.initializer! as BinaryExpression;
    steps['first'] = 'var next := ${_expr(initial.rightOperand)};';
    steps['more'] = 'while ${_expr(add.condition!, local: true)}';
    steps['advance'] = _step(add.updaters.single);
    final ins = _block((runs[1] as ForStatement).body);
    steps['element'] = _decl(ins[0]);
    steps['hole'] = _decl(ins[1]);
    final shift = ins[2] as WhileStatement;
    final and = shift.condition as BinaryExpression;
    final movingIf = and.rightOperand as BinaryExpression;
    steps['shiftPolicy'] =
        'c ${movingIf.operator.lexeme} ${_expr(movingIf.rightOperand)}';
    steps['shift'] =
        'while ${_expr(and.leftOperand, local: true)} && Shifts(${_expr(movingIf.leftOperand)})';
    final moving = _block(shift.body);
    steps['move'] = _put(_statement(moving[0]) as AssignmentExpression);
    steps['holeBack'] = _step(_statement(moving[1]));
    steps['fill'] = _put(_statement(ins[3]) as AssignmentExpression);

    final merge = s[4] as IfStatement;
    steps['needsMerge'] = 'if ${_expr(merge.expression)} {';
    final doubleBlock = _block(merge.thenStatement);
    steps['allocate'] = _decl(doubleBlock[0]);
    final widths = _loop(doubleBlock[1]);
    steps['width'] = _init(widths);
    steps['doubler'] = 'while ${_expr(widths.condition!)}';
    steps['grow'] = _step(widths.updaters.single);
    final pass = _block((doubleBlock[1] as ForStatement).body);
    steps['swap1'] = _decl(pass[1]);
    steps['swap2'] = _step(_statement(pass[2]));
    steps['swap3'] = _step(_statement(pass[3]));
    final pairs = _loop(pass[0]);
    steps['startPass'] = _init(pairs);
    steps['passLoop'] = 'while ${_expr(pairs.condition!)}';
    steps['stride'] = _step(pairs.updaters.single);
    _merge(_block((pass[0] as ForStatement).body));
    final commit = _statement(s[5]) as MethodInvocation;
    steps['commit'] = '${_expr(commit.target!)} := ${_expr(_arg(commit, 1))};';
  }

  void _merge(List<Statement> pair) {
    steps['middle'] = _decl(pair[0]);
    steps['passEnd'] = _decl(pair[1]);
    final cursors = pair.sublist(2, 5).map(_variable);
    final names = cursors.map((v) => v.name.lexeme);
    final values = cursors.map((v) => _expr(v.initializer!, local: true));
    steps['cursors'] = 'var ${names.join(', ')} := ${values.join(', ')};';
    final boundary = pair[5] as IfStatement;
    steps['boundary'] = 'if ${_expr(boundary.expression)} {';
    final consume = _block(boundary.thenStatement).single as WhileStatement;
    steps['live'] = 'while ${_expr(consume.condition)}';
    final choice = _block(consume.body).single as IfStatement;
    final choose = choice.expression as BinaryExpression;
    steps['mergePolicy'] =
        'c ${choose.operator.lexeme} ${_expr(choose.rightOperand)}';
    steps['choose'] = 'if LeftFirst(${_expr(choose.leftOperand)}) {';
    // The target and source are distinct buffers. Both subscripts are
    // post-incremented. The destination increment is common to both arms.
    for (final (name, arm) in [
      ('first', choice.thenStatement),
      ('second', choice.elseStatement!),
    ]) {
      final write = _statement(_block(arm).single) as AssignmentExpression;
      final lhs = write.leftHandSide as IndexExpression;
      final rhs = write.rightHandSide as IndexExpression;
      steps['${name}Write'] = _put(write);
      steps['${name}Step'] = _step(rhs.index);
      final next = _step(lhs.index);
      if (steps.putIfAbsent('written', () => next) != next) {
        throw StateError('Different output strides.');
      }
    }
    final left = _statement(pair[6]) as MethodInvocation;
    final right = _statement(pair[7]) as MethodInvocation;
    steps['begin'] = 'var begin := ${_expr(_arg(left, 0))};';
    final update = _arg(left, 1) as AssignmentExpression;
    steps['split'] = _step(update);
    steps['copyLeft'] =
        'target := Copy(target,begin,${_expr(update.leftHandSide)},${_expr(_arg(left, 2))},${_expr(_arg(left, 3))});';
    steps['copyRight'] = 'target := Copy(target,${_args(right)});';
  }

  void _by(List<Statement> s) {
    final short = s[0] as IfStatement;
    steps['keyCut'] = 'if ${_expr(short.expression)} {';
    steps['singleton'] = short.thenStatement is ReturnStatement
        ? 'trace := [];'
        : 'if |list| > 0 { trace := trace+[initial[0]]; }';
    steps['elements'] = _decl(s[1]);
    // The selector comprehension is exactly one call on each element.
    // The identity generator and helper are both checked by the schemas.
    final generator = _variable(s[3]).initializer! as MethodInvocation;
    steps['identity'] = 'order := Ids(0,|${_expr(_arg(generator, 0))}|);';
    final invoked = _statement(s[4]) as MethodInvocation;
    final branch = _arg(invoked, 1) as ConditionalExpression;
    String compare(Expression f) {
      final b = (f as FunctionExpression).body as ExpressionFunctionBody;
      return _expr(b.expression);
    }

    steps['comparator'] =
        'if ${_expr(branch.condition)} then ${compare(branch.thenExpression)} else ${compare(branch.elseExpression)}';
    final scatter = _loop(s[6]);
    steps['scatterStart'] = _init(scatter);
    steps['scatterLoop'] = 'while ${_expr(scatter.condition!)}';
    steps['scatterStep'] = _step(scatter.updaters.single);
    final write = _statement(
      _block((s[6] as ForStatement).body).single,
    ) as AssignmentExpression;
    final slot = write.leftHandSide as IndexExpression;
    final list = _expr(slot.target!);
    steps['scatter'] =
        '$list := $list[${_expr(slot.index)} := ${_expr(write.rightHandSide)}];';
  }
}

/// The total-correctness theorem assumes normally returning callbacks. For an
/// abrupt exit, independently check the write boundary on the concrete AST.
/// Each closed schema has two mutually exclusive commits. The record path
/// sets the gathered values and immediately returns. Other inputs reach
/// the last statement. The sortTo wrapper has already appended at entry.
String _checkCommit(Member method) {
  final block = (method.node as BlockFunctionBody).block;
  final last = block.statements.last;
  final branch =
      block.statements[method.id == 'stableSort' ? 2 : 5] as IfStatement;
  final record = _block(branch.thenStatement);
  final assignment = record[record.length - 2];
  if (record.last is! ReturnStatement) {
    throw StateError('Record commit must return');
  }
  final writes = <String>[];
  Never reject(AstNode n) =>
      throw StateError('${method.id}: unexpected receiver access or call: $n');
  void check(AstNode n) {
    final committing =
        n.offset >= last.offset ||
        (n.offset >= assignment.offset && n.end <= assignment.end);
    if (n is MethodInvocation &&
        committing &&
        n.methodName.name == 'elementsAt') {
      // Only a read from the snapshot is permitted, as bound above.
      if (_args(n) != 'elements,order') reject(n);
      return;
    }
    if (n is MethodInvocation && committing) {
      if (n.target?.toSource() != 'list' || n.methodName.name != 'setAll') {
        reject(n);
      }
      writes.add('setAll');
    }
    if (n is SimpleIdentifier && n.name == 'list') {
      final parent = n.parent;
      if (parent is ArgumentList &&
          parent.parent is MethodInvocation &&
          (parent.parent! as MethodInvocation).methodName.name == 'copyOf' &&
          !committing) {
        return;
      }
      if (parent is PrefixedIdentifier &&
          parent.prefix == n &&
          const {
            'length',
            'first',
            'isNotEmpty',
          }.contains(parent.identifier.name) &&
          !parent.identifier.inSetterContext()) {
        return;
      }
      if (parent is MethodInvocation &&
          parent.target == n &&
          parent.methodName.name == (committing ? 'setAll' : 'toList')) {
        return;
      }
      if (parent is IndexExpression &&
          committing &&
          parent.target == n &&
          parent.parent is AssignmentExpression &&
          (parent.parent! as AssignmentExpression).leftHandSide == parent) {
        writes.add('scatter');
        return;
      }
      reject(n);
    }
    for (final child in n.childEntities.whereType<AstNode>()) {
      check(child);
    }
  }

  check(block);
  if (writes.length != 2 || writes.first != 'setAll') reject(last);
  return 'records: setAll, otherwise: ${writes.last}';
}

VariableDeclaration _variable(Statement s) =>
    (s as VariableDeclarationStatement).variables.variables.single;
ForPartsWithDeclarations _loop(Statement s) =>
    (s as ForStatement).forLoopParts as ForPartsWithDeclarations;
List<Statement> _block(Statement s) => (s as Block).statements;
Expression _statement(Statement s) => (s as ExpressionStatement).expression;
Expression _arg(MethodInvocation e, int i) =>
    e.argumentList.arguments[i].argumentExpression;
String _args(MethodInvocation e) =>
    e.argumentList.arguments.map((a) => _expr(a.argumentExpression)).join(',');
String _declare(VariableDeclaration v) =>
    'var ${v.name.lexeme} := ${_expr(v.initializer!)};';
String _decl(Statement s) => _declare(_variable(s));
String _init(ForPartsWithDeclarations loop) =>
    _declare(loop.variables.variables.single);

String _put(AssignmentExpression e) {
  final lhs = e.leftHandSide as IndexExpression;
  final list = _expr(lhs.target!);
  return '$list := Put($list,${_expr(lhs.index)},${_expr(e.rightHandSide)});';
}

String _step(Expression e) {
  if (e is PostfixExpression) {
    final id = _expr(e.operand);
    return '$id := $id${e.operator.lexeme[0]}1;';
  }
  if (e is AssignmentExpression) {
    final id = _expr(e.leftHandSide);
    final op = e.operator.lexeme;
    final rhs = _expr(e.rightHandSide);
    if (op == '=') return '$id := $rhs;';
    final term = e.rightHandSide is BinaryExpression && rhs.contains('-')
        ? '($rhs)'
        : rhs;
    return '$id := $id${op[0]}$term;';
  }
  throw StateError('Unexpected update $e');
}

String _expr(Expression e, {bool local = false}) {
  switch (e) {
    case SimpleIdentifier():
      return switch (e.name) {
        '_runLength' => 'RunLength',
        'start' when local => '0',
        'end' when local => '|source|',
        _ => e.name,
      };
    case PrefixedIdentifier() when e.identifier.name == 'length':
      return '|${e.prefix.name}|';
    case IntegerLiteral():
      return e.literal.lexeme;
    case PostfixExpression():
      return _expr(e.operand);
    case BinaryExpression():
      final op = e.operator.lexeme;
      final join = const {'+', '-', '*'}.contains(op) ? op : ' $op ';
      return '${_expr(e.leftOperand, local: local)}$join${_expr(e.rightOperand, local: local)}';
    case IndexExpression():
      return '${_expr(e.target!)}[${_expr(e.index)}]';
    case MethodInvocation():
      return switch (e.methodName.name) {
        'toList' => _expr(e.target!),
        'copyOf' => _expr(_arg(e, 0)),
        'min' => 'Min(${_args(e)})',
        'comparator' => 'Compare(r,${_args(e)})',
        'compareValues' => 'CompareValues(${_args(e)})',
        _ => throw StateError('Unexpected method $e'),
      };
    default:
      throw StateError('Unexpected expression $e');
  }
}

// Static composition of the two kernels and the public API. The header lock
// additionally fixes receiver types, imports and the default direction.
const _delegates = <String, String>{
  'storesRecords': ' => !identical(0,0.0) && <T>[] is List<Record?>;',
  'copyOf': '=>iterable is List<T> || iterable is Set<T> || !storesRecords<T>()?iterable.toList():[for(final element in iterable)element];',
  '_indicesOf': '=>List.generate(list.length,(index)=>index,growable:false);',
  'compareValues': '{ if(a==null)return b==null?0:-1; if(b==null)return 1; return a.compareTo(b); }',
  'naturalOrder': '=>(a,b)=>a.compareTo(b);',
  'reverseOrder': '=>(a,b)=>b.compareTo(a);',
  'KtxList.sortWith': '=>stableSort(this,comparator);',
  'KtxListSort.sortBy': '=>stableSortBy(this,selector);',
  'KtxListSort.sortByDescending':
      '=>stableSortBy(this,selector,descending:true);',
  'KtxComparableList.sortDescending': '=>stableSort(this,reverseOrder());',
  'KtxIterableSort.sortedWith': '{final result=copyOf(this);stableSort(result,comparator);return result;}',
  'KtxIterableSort.sortedBy': '{final result=copyOf(this);stableSortBy(result,selector);return result;}',
  'KtxIterableSort.sortedByDescending': '{final result=copyOf(this);stableSortBy(result,selector,descending:true);return result;}',
  'KtxIterableSort.sortTo': '{destination.addAll(this); stableSort(destination,comparator); return destination;}',
  'KtxComparableIterable.sorted': '=>sortedWith(comparator??naturalOrder());',
  'KtxComparableIterable.sortedDescending': '=>sortedWith(reverseOrder());',
  'KtxIterableWithCollection.sortedWith':
      '=>KtxIterableSort(this).sortedWith(comparator);',
  'KtxIterableWithCollection.sortedByDescending':
      '=>KtxIterableSort(this).sortedByDescending(selector);',
  'KtxListWithCollection.sortByDescending':
      '=>KtxListSort(this).sortByDescending(selector);',
};
