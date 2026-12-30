import 'proof.dart';
import 'sequences.dart';

const _a = 'KtxIterableAggregate';
const _comp = 'KtxComparableIterable';
const _sign = '((cmp<0)==(oldRank<rank)) && ((cmp>0)==(oldRank>rank))';

void aggregate(Book b) {
  final rule = b.rule;
  final count = rule(
    'KtxIterableCount.count',
    'result == matches(this, predicate)',
  );
  final [base, op] = count.read(
    '{if(predicate==null)return length;var count=«0|1»;for($iterable){if(predicate(element))count«++|--»;}return count;}',
  );
  final delta = op == '++' ? '1' : '-1';
  count.fold(base, '0', 'isMatch?prior+($delta):prior', 'prior+(isMatch?1:0)');
  count.prove(
    'bounded increment',
    'next>=0 && next<=n+1',
    given: 'prior>=0 && prior<=n && next==(isMatch?prior+($delta):prior)',
  );
  count.equal('without predicate', 'n', 'allHits', given: 'allHits==n && n>=0');
  final none = rule(
    'KtxIterableCount.none',
    'result == (matches(this, predicate) == 0)',
  );
  final [any] = none.read(
    '=>predicate==null?isEmpty:«!any(predicate)|any(predicate)»;',
  );
  none.equal(
    'absence',
    'hasPredicate?${any.startsWith('!') ? '!' : ''}hasMatch:n==0',
    'hits==0',
    given: 'n>=0 && 0<=hits && hits<=n && (hasMatch==(hits>0)) && (hasPredicate || hits==n)',
  );
  for (final last in [true, false]) {
    for (final index in [true, false]) {
      final id = index
          ? (last ? 'indexOfLast' : 'indexOfFirst')
          : (last ? 'findLast' : 'find');
      final p = rule(
        '$_a.$id',
        'result == ${last ? "last" : "first"}${index ? "Index" : "Match"}(this, predicate, missing: ${index ? "-1" : "null"})',
      );
      final init = index ? 'var index=0;' : '';
      final advance = index ? 'index++;' : '';
      final value = index ? 'index' : 'element';
      final none = index ? '-1' : 'nil';
      const test = '«predicate(element)|!predicate(element)»';
      final captures = p.read(
        !last
            ? '{$init for($iterable){if($test)return $value;$advance}return ${index ? "-1" : "null"};}'
            : index
            ? '''{final self=this;if(self is List<T>){for(var index=self.length-«1|0»;index«>=|>»0;index--){
          if(«predicate(self[index])|!predicate(self[index])»)return index;}return -1;}
          var last=-1;var index=0;for(final element in self){if($test)last=index;index++;}return last;}'''
            : '''{final self=this;if(self is List<T>){for(var index=self.length-«1|0»;index«>=|>»0;index--){
          final element=self[index];if($test)return element;}return null;}
          T? last;for(final element in self){if($test)last=element;}return last;}''',
      );
      if (index) {
        p.equal(
          'zero-based cursor',
          'index+1',
          'n+1',
          given: 'index==n && n>=0',
        );
      }
      final hit = captures.last.startsWith('!') ? '!isMatch' : 'isMatch';
      if (last) {
        final [offset, guard, pred, _] = captures;
        p.prove(
          'reverse cursor starts at the last item',
          'n-$offset==n-1',
          given: 'n>=0',
        );
        p.equal('reverse guard', 'i$guard 0', 'i>=0', given: 'i<n');
        p.prove(
          'reverse step shrinks prefix',
          'i-1>=-1 && i-1<i && i>=0',
          given: 'i$guard 0 && i<n',
        );
        p.equal(
          'first reverse hit',
          '${pred.startsWith('!') ? '!' : ''}isMatch?element:tail',
          '!isMatch?tail:element',
        );
      }
      // First-match loops have a separate terminal flag: a matching null
      // must not be mistaken for an unfinished traversal.
      p.fold(
        none,
        none,
        last ? '$hit?$value:prior' : 'hasHit?prior:($hit?$value:$none)',
        last ? '!isMatch?prior:$value' : '!hasHit && isMatch?$value:prior',
        given: 'hasHit || prior==$none',
      );
      p.equal(
        'match flag',
        'hasHit || $hit',
        'hits+(isMatch?1:0)>0',
        given: 'hits>=0 && (hasHit==(hits>0))',
      );
    }
  }
  final nullable = rule(
    '$_a.firstNotNullOfOrNull',
    'result == firstNonNull(this, transform, missing: null)',
  );
  final [value] = nullable.read(
    '{for($iterable){if(transform(element)case final result?)return «result|null»;}return null;}',
  );
  nullable.fold(
    'nil',
    'nil',
    'prior!=nil?prior:(result!=nil?$value:nil)',
    'prior==nil?result:prior',
  );
  final throwing = rule(
    '$_a.firstNotNullOf',
    'result == firstNonNull(this, transform, missing: StateError)',
    ['$_a.firstNotNullOfOrNull'],
  );
  throwing.read(
    "=>firstNotNullOfOrNull(transform)??(throw StateError('No element was transformed to a non-null value'));",
  );
  throwing.equal(
    'empty case',
    'found==nil?error:found',
    'hasHit?found:error',
    given: 'hasHit==(found!=nil)',
  );

  final contains = rule(
    '$_a.containsAll',
    'result == elements._quantifier(this.contains)',
  );
  final [missing, done, test] = contains.read(
    '''{final self=this;
    if(self is List<T>&&(elements is List<T>||elements is Set<T>)&&elements.length<=self.length~/2){
      final missing=«<Object?>{...elements}|elements.toSet()»;if(missing.isEmpty)return true;
      for(final element in self){if(missing.remove(element)&&missing.«isEmpty|isNotEmpty»)return true;}
      return false;}
    final lookup=self is Set<T>?self:self.toSet();return elements.«every|any»(lookup.contains);}''',
  );
  // A Set.toSet() may keep its own equality. The temporary set must
  // match the list's ==, even if the request uses a different relation.
  contains.equal(
    'list equality',
    missing == 'elements.toSet()' ? 'isCustom ? hasCustomMatch : x==q' : 'x==q',
    'hasListMatch',
    given: 'hasListMatch==(x==q)',
  );
  contains.equal(
    'remaining keys',
    'isMissing && q!=x',
    'isRequested && !(hasSeen || q==x)',
    given: 'isMissing==(isRequested && !hasSeen)',
  );
  contains.equal(
    'last missing key',
    'isRemoved && (left-(isRemoved?1:0))${done == "isEmpty" ? "==" : "!="}0',
    'isRemoved && left==1',
    given: 'left>0',
  );
  final every = contains.operand('_quantifier') == 'every';
  contains.fold(
    '${test == "every"}',
    '$every',
    test == 'every' ? 'isOk && isMember' : 'isOk || isMember',
    every ? 'misses+(isMember?0:1)==0' : 'hits+(isMember?1:0)>0',
    given: every
        ? 'misses>=0 && (isOk==(misses==0))'
        : 'hits>=0 && (isOk==(hits>0))',
  );
  for (final distinct in [true, false]) {
    final name = distinct ? 'allDistinct' : 'allEqual';
    final p = rule(
      '$_a.$name',
      'result == ${distinct ? "pairwiseDistinct" : "equalToFirst"}(this)',
    );
    final [test] = p.read(
      distinct
          ? '{final seen=<Object?>{};for($iterable){if(«!seen.add(element)|seen.add(element)»)return false;}return true;}'
          : '{final iterator=this.iterator;if(!iterator.moveNext())return true;final first=iterator.current;while(iterator.moveNext()){if(first «!=|==» iterator.current)return false;}return true;}',
    );
    final ok = distinct
        ? (test.startsWith('!') ? '!isSeen' : 'isSeen')
        : (test == '!=' ? 'x==first' : 'x!=first');
    final bad = distinct ? 'occurs>0' : 'x!=first';
    p.fold(
      'true',
      'true',
      'isOk && ($ok)',
      'priorBad+(($bad)?1:0)==0',
      given: 'priorBad>=0 && isOk==(priorBad==0) && occurs>=0 && (isSeen==(occurs>0))',
    );
    final by = rule(
      '$_a.${name}By',
      'result == ${distinct ? "pairwiseDistinct" : "equalToFirst"}(map(selector))',
      ['$_a.$name'],
    );
    final [fn] = by.read('=>map(«selector|itself»).$name();');
    by.emit('$fn(x)', 'selector(x)');
  }
  _numbers(b);
  _extrema(b);
}

void _numbers(Book b) {
  for (final id in [
    '$_a.sumOf',
    'KtxNumIterable.sum',
    'KtxNumIterable.average',
  ]) {
    final avg = id.endsWith('average');
    final selector = id.endsWith('sumOf');
    final type = selector ? 'R' : 'T';
    final p = b.rule(
      id,
      avg
          ? 'result == meanLeft(this, empty: double.nan)'
          : 'result == sumLeft(${selector ? "map(selector)" : "this"}, zero: typedZero)',
      ['ListWindow.fold'],
    );
    const window = 'final self=this;if(self is ListWindow<T>)';
    final operand = selector ? 'selector(b)' : 'b';
    final values = p.read(
      avg
          ? '''{$window{
      final sum=self.fold<double>(0.0,(a,b)=>a«+|-»b);
      return self.«isEmpty|isNotEmpty»?double.nan:sum/self.length;}
      var sum=0.0;var count=0;for($iterable){sum«+=|-=»element;count«++|--»;}
      return count«==|!=»0?double.nan:sum/count;}'''
          : '''{num sum=$type==double?«0.0|1.0»:«0|1»;
      $window{return self.fold<num>(sum,(a,b)=>a«+|-»$operand)as $type;}
      for($iterable){sum«+=|-=»${selector ? "selector(element)" : "element"};}return sum as $type;}''',
    );
    final plus = values[avg ? 2 : 3] == '+=';
    final add = plus ? 'plus' : 'minus';
    final item = selector ? 'f(x)' : 'x';
    // Float arithmetic is abstract: preserve every operation and its
    // order, including rounding, infinities and NaNs, without reassociation.
    // Both paths start with the same zero. ListWindow.fold supplies the
    // same input sequence, so check the callback at each prefix as well.
    final windowAdd = values[avg ? 0 : 2] == '+' ? 'plus' : 'minus';
    p.equal(
      'window accumulation',
      '$windowAdd(acc,$item)',
      'plus(prior,$item)',
      given: 'prior==acc',
    );
    p.fold(
      avg
          ? 'fpZero'
          : 'isDouble?${values.first == "0.0" ? "fpZero" : "fpOne"}:${values[1]}',
      avg ? 'fpZero' : 'isDouble?fpZero:0',
      '$add(acc,$item)',
      'plus(prior,$item)',
      given: 'prior==acc',
    );
    if (avg) {
      p.equal(
        'window division',
        'n${values[1] == "isEmpty" ? "==" : "!="}0?nan:divide(sum,n)',
        'n>0?divide(sum,n):nan',
        given: 'n>=0',
      );
      p.equal('denominator', 'n${values[3] == "++" ? "+" : "-"}1', 'n+1');
      p.equal(
        'division',
        'n${values[4]}0?nan:divide(sum,n)',
        'n>0?divide(sum,n):nan',
        given: 'n>=0',
      );
    } else {
      final expr = 'acc${plus ? "+" : "-"}$item';
      const low = '-9223372036854775808', high = '9223372036854775807';
      final wrapped =
          '($expr<$low?$expr+18446744073709551616:($expr>$high?$expr-18446744073709551616:$expr))';
      const pre = '$low<=acc && acc<=$high';
      final range = '$pre && $low<=$item && $item<=$high';
      p.equal(
        'no-overflow induction',
        wrapped,
        'prior+$item',
        given: '$range && prior==acc && $low<=acc+$item && acc+$item<=$high',
      );
      p.prove(
        'VM range after wrapping',
        '$low<=$wrapped && $wrapped<=$high',
        given: range,
      );
      p.equal(
        'VM overflow witness',
        wrapped,
        low,
        given: 'acc==$high && $item==1',
      );
    }
  }
}

void _extrema(Book b) {
  for (final (name, comparison) in [
    ('bestOf', 'best.compareTo(candidate)'),
    ('bestWith', 'comparator(best,candidate)'),
    ('bestBy', 'bestKey.compareTo(candidateKey)'),
  ]) {
    final keyed = name == 'bestBy';
    final best = b.rule(
      name,
      'result == firstBest(remaining(iterator), largest: largest${keyed
          ? ", withKey: selector"
          : name == "bestWith"
          ? ", order: comparator"
          : ""})',
    );
    final slots = best.read(
      '''{var best=iterator.current;${keyed ? "var bestKey=selector(best);" : ""}
      while(iterator.moveNext()){
        final candidate=iterator.current;${keyed ? "final candidateKey=selector(candidate);" : ""}
        final order=$comparison;
        if(largest?order«<|<=|>»0:order«>|>=|<»0)
        ${keyed ? "{best=candidate;bestKey=«candidateKey|bestKey»;}" : "best=candidate;"}
      }return ${keyed ? "(best,bestKey)" : "best"};}''',
    );
    final take = '(isMax?cmp${slots[0]}0:cmp${slots[1]}0)';
    best.equal(
      'strict improvement',
      take,
      'isMax?rank>oldRank:rank<oldRank',
      given: _sign,
    );
    const inv =
        '0<=i && i<n && 0<=t && t<n && (isMax?prior<=oldRank:prior>=oldRank) && (prior!=oldRank || i<=t)';
    final next = '($take?rank:oldRank)', pos = '($take?n:i)';
    best.prove(
      'dominates every old occurrence',
      '(isMax?$next>=prior:$next<=prior) && ($next!=prior || $pos<=t)',
      given: '$inv && $_sign',
    );
    best.prove(
      'dominates new occurrence and breaks ties',
      '(isMax?$next>=rank:$next<=rank) && $pos<=n && (rank!=oldRank || $pos==i)',
      given: '$inv && $_sign',
    );
    if (keyed) {
      best.equal(
        'cached key',
        '$take?${slots.last}:bestKey',
        'project($take?candidate:best)',
        given: 'bestKey==project(best) && candidateKey==project(candidate)',
      );
    }
  }
  for (final max in [true, false]) {
    for (final suffix in ['', 'By', 'Of', 'With', 'OfWith']) {
      for (final nullable in [true, false]) {
        final id =
            '${suffix.isEmpty ? _comp : _a}.${max ? "max" : "min"}$suffix${nullable ? "OrNull" : ""}';
        final keyResult = suffix.startsWith('Of'),
            withCmp = suffix.endsWith('With');
        final helper = withCmp
            ? 'bestWith'
            : suffix.isEmpty
            ? 'bestOf'
            : 'bestBy';
        final mapped = suffix == 'OfWith';
        final p = b.rule(
          id,
          'result == firstBest(this, largest: _largest${suffix.isEmpty || suffix == "With"
              ? ""
              : keyResult
              ? ", project: selector"
              : ", by: selector"}${withCmp ? ", order: comparator" : ""}, empty: _empty)',
          [helper, if (!nullable) 'noElement'],
        );
        final type = withCmp && nullable ? (mapped ? '<R>' : '<T>') : '';
        final arg = withCmp
            ? 'comparator,'
            : suffix.isEmpty
            ? ''
            : 'selector,';
        final field = helper == 'bestBy' ? r'.$«1|2»' : '';
        final call = '$helper$type(iterator,${arg}largest:«true|false»)$field';
        final slots = p.read(
          '{final iterator=${mapped ? "map(selector)" : "this"}.iterator;${nullable ? "return iterator.moveNext()?$call:null;" : "if(!iterator.moveNext())throw noElement();return $call;"}}',
        );
        final projection = mapped || slots.last == '2' ? '2' : '1';
        p.equal(
          'preferred direction',
          slots.first == 'true' ? 'rank>oldRank' : 'rank<oldRank',
          p.operand('_largest') == 'true' ? 'rank>oldRank' : 'rank<oldRank',
        );
        final empty = nullable ? 'nil' : 'error';
        final expectedEmpty = p.operand('_empty') == 'null' ? 'nil' : 'error';
        p.equal(
          'empty and projection',
          'n>0?${projection == "1" ? "winner" : "project(winner)"}:$empty',
          'n==0?$expectedEmpty:${keyResult ? "project(winner)" : "winner"}',
          given: 'n>=0',
        );
      }
    }
  }
}
