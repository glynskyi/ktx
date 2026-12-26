import 'package:analyzer/dart/ast/ast.dart';

import 'proof.dart';
import 'sequences.dart';

/// Validate forwarding by beta reduction against the independently selected
/// target (including the receiver). A wrapper inherits its callee's *whole*
/// contract and preconditions. No new assumptions are added about its result.
void adapters(Book b) {
  const family = 'KtxMapAggregate';
  final entry = b.rule(
    '_forEntry',
    'result(entry) == callback(entry.key, entry.value)',
  );
  final [a, d] = entry.read(
    '=>(entry)=>callback(entry.«key|value»,entry.«key|value»);',
  );
  entry.equal('argument order', 'callback($a,$d)', 'callback(key,value)');
  final each = b.rule(
    'KtxMap.onEach',
    'trace(action) == pairs(entries) && identical(result, this)',
  );
  each.read('{forEach(action);return this;}');
  each.emit('pair(key,value)', 'pair(key,value)', label: 'calls');
  final ix = b.rule(
    'KtxMap.onEachIndexed',
    'trace(action) == indexedPairs(entries) && identical(result, this)',
  );
  final [base, advance, args] = ix.read(
    '{var index=«0|1»;forEach((key,value)=>action(«index++|++index»,«key,value|value,key»));return this;}',
  );
  ix.fold(base, '0', 'index+1', 'n+1', given: 'index==n && n>=0');
  ix.emit(
    'event(${advance == "index++" ? "index" : "index+1"},$args)',
    'event(n,key,value)',
    given: 'n==index && n>=0 && m==n',
    label: 'callbacks',
  );
  for (final any in [true, false]) {
    final p = b.rule(
      '$family.${any ? "any" : "all"}',
      'result == entries._quantifier(onEntry(predicate))',
      ['_forEntry'],
    );
    final [which] = p.read('=>entries.«any|every»(_forEntry(predicate));');
    final some = p.operand('_quantifier') == 'any';
    p.fold(
      '${which == "every"}',
      '${!some}',
      which == 'any' ? 'isOk||isMatch' : 'isOk&&isMatch',
      some ? 'hits+(isMatch?1:0)>0' : 'hits+(isMatch?1:0)==n+1',
      given: 'hits>=0 && hits<=n && isOk==(${some ? "hits>0" : "hits==n"})',
    );
  }
  final none = b.rule(
    '$family.none',
    'result == (matchingEntries(this, predicate) == 0)',
    ['$family.any'],
  );
  final [guard] = none.read(
    '=>predicate==null?isEmpty:«!any(predicate)|any(predicate)»;',
  );
  none.equal(
    'no entries',
    'hasPredicate?${guard.startsWith("!") ? "!" : ""}isAny:n==0',
    'hits==0',
    given: 'n>=0 && hits>=0 && hits<=n && (isAny==(hits>0)) && (hasPredicate || hits==n)',
  );
  final count = b.rule(
    '$family.count',
    'result == matchingEntries(this, predicate)',
  );
  final [test, seed, op] = count.read(
    '{if(predicate«==|!=»null)return length;var count=«0|1»;forEach((key,value){if(predicate(key,value))count«++|--»;});return count;}',
  );
  count.fold(
    seed,
    '0',
    'isHit?prior${op == "++" ? "+" : "-"}1:prior',
    'prior+(isHit?1:0)',
  );
  count.equal(
    'matches',
    'predicate$test nil?n:yes',
    'n-no',
    given: 'yes+no==n && 0<=yes && 0<=no && (predicate!=nil || no==0)',
  );
  for (final name in [
    'firstNotNullOf',
    for (final prefix in ['max', 'min'])
      for (final kind in ['By', 'Of', 'With', 'OfWith']) '$prefix$kind',
  ]) {
    for (final nullable in [true, false]) {
      final method = '$name${nullable ? "OrNull" : ""}';
      final target = 'KtxIterableAggregate.$method';
      final withCmp = name.endsWith('With');
      final bare = withCmp && !name.endsWith('OfWith');
      final p = b.rule(
        '$family.$method',
        b.all[target]!.law
            .replaceAll('this', 'entries')
            .replaceAll('selector', 'onEntry(selector)')
            .replaceAll('transform', 'onEntry(transform)'),
        [target, if (!bare) '_forEntry'],
      );
      final mapper = name.startsWith('first') ? 'transform' : 'selector';
      final args = [if (withCmp) 'comparator', if (!bare) '_forEntry($mapper)'];
      p.read('=>entries.$method(${args.join(",")});');
      // _forEntry is a pointwise theorem, so extensionally equal
      // selectors instantiate the iterable law on any entry sequence.
      if (!bare) {
        p.equal(
          'callback instantiation',
          'f(keyOf(e),valueOf(e))',
          'f(k,v)',
          given: 'k==keyOf(e) && v==valueOf(e)',
        );
      } else {
        p.equal(
          'comparator on entries',
          'cmp(at(entries,i),at(entries,j))',
          'cmp(x,y)',
          given: 'x==at(entries,i) && y==at(entries,j)',
        );
      }
    }
  }

  const delegates = {
    'KtxIterableCount': ['count'],
    'KtxIterableIndexed': [
      'mapIndexedTo',
      'mapIndexedNotNull',
      'flatMapIndexed',
      'filterIndexed',
      'onEachIndexed',
      'reduceIndexedOrNull',
      'runningFoldIndexed',
      'scanIndexed',
      'runningReduceIndexed',
    ],
    'KtxIterableRandom': ['random', 'randomOrNull'],
    'KtxIterableSort': [
      'sortedWith',
      'sortedByDescending',
      'isSortedWith',
      'isSortedByDescending',
    ],
    'KtxListSort': ['sortByDescending'],
  };
  for (final MapEntry(key: target, value: names) in delegates.entries) {
    for (final name in names) {
      final id =
          '${target == "KtxListSort" ? "KtxList" : "KtxIterable"}WithCollection.$name';
      final callee = '$target.$name';
      final p = b.rule(id, b.all[callee]!.law, [callee]);
      final m = p.member.node.parent! as MethodDeclaration;
      final params = m.parameters!.parameters
          .map((e) => e.name!.lexeme)
          .toList();
      final operands = ['this', ...params];
      final choices = '«${operands.join("|")}»';
      final got = p.read(
        '=>$target($choices).$name(${List.filled(params.length, choices).join(",")});',
      );
      String variable(String arg) => 'arg_$arg';
      p.call(
        callee,
        got.map(variable).toList(),
        operands.map(variable).toList(),
      );
    }
  }
}
