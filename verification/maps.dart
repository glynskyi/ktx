import 'proof.dart';
import 'sequences.dart';

/// Observe a map at an arbitrary key q. The state includes presence (a
/// stored null is not absence), value, and insertion ordinal. Updating a
/// present key must not move it to the back.
extension Dictionaries on Proof {
  void checkWrites(String domain) {
    final actual = derive(domain, map: true);
    put(
      actual.key!,
      actual.value,
      goal.key!,
      goal.value,
      guard: actual.guard,
      keep: goal.guard,
    );
  }

  void put(
    String actualKey,
    String actualValue,
    String key,
    String value, {
    String guard = 'true',
    String keep = 'true',
    bool dest = false,
    String given = 'true',
  }) {
    final writes = '(($guard) && ($actualKey)==q)';
    final hits = '(($keep) && ($key)==q)';
    const inv = 'size>=0 && (hasOld ? 0<=rank && rank<size : rank == -1)';
    final pre = '$inv && ($given)';
    if (!dest) {
      prove('empty map', '!hasOld && rank == -1', given: '$inv && size==0');
    } else {
      prove(
        'existing key has valid rank',
        'rank<size',
        given: '$inv && hasOld',
      );
    }
    equal('membership', '$writes || hasOld', 'hasOld || $hits', given: pre);
    equal(
      'lookup',
      '$writes ? $actualValue : old',
      '!$hits ? old : $value',
      given: pre,
    );
    equal(
      'insertion order',
      '$writes && !hasOld ? size : rank',
      'hasOld?rank:($hits?size:-1)',
      given: pre,
    );
    prove(
      'new key goes last',
      'rank< size && size<size+1',
      given: '$pre && !hasOld && $writes',
    );
  }
}

void dictionaries(Book b) {
  final rule = b.rule;
  const a = 'KtxIterableAssociate';
  final pairs = b.collection('KtxIterableOfPairs.toMap');
  pairs.checkWrites('self');
  final fromEntries = rule(
    'KtxIterableOfEntries.toMap',
    'result == lastByKey(this)',
  );
  fromEntries.read('=>Map.fromEntries(this);');
  fromEntries.put('key', 'value', 'key', 'value');
  final assoc = rule('$a.associate', 'result == lastByKey(map(transform))');
  final [k, v] = assoc.read(
    '=>{for(final(key,value)in map(transform))«key|value»:«key|value»,};',
  );
  assoc.put(k, v, 'key', 'value');
  final withValue = b.collection('$a.associateWith');
  withValue.checkWrites('self');
  for (final group in [true, false]) {
    final name = group ? 'groupBy' : 'associateBy';
    final to = rule(
      '$a.${name}To',
      '${group ? "appendGroups" : "writeLastByKey"}(destination, this, keySelector) && identical(result, destination)',
      ['storesRecords', group ? 'push' : 'put'],
    );
    final [input] = to.read(
      group
          ? '{final records=storesRecords<T>();for($iterable){final group=destination[keySelector(«element|null»)]??=[];push(group,element,records:records);}return destination;}'
          : '{final records=storesRecords<K>()||storesRecords<T>();for($iterable){put(destination,keySelector(«element|null»),element,records:records);}return destination;}',
    );
    final rhs = group ? 'snoc(hasOld?old:empty,element)' : 'element';
    to.put(
      'selector($input)',
      rhs,
      'selector(element)',
      group ? 'hasOld?snoc(old,element):snoc(empty,element)' : 'element',
      dest: true,
    );
    if (group) {
      to.emit(
        'element',
        'element',
        take: 'selector($input)==q',
        keep: 'selector(element)==q',
        destination: true,
        label: 'bucket',
      );
    }
    if (!group) {
      final assoc = b.collection('$a.$name');
      assoc.checkWrites('self');
      continue;
    }
    final fresh = rule(
      '$a.$name',
      'result == orderedGroups(this, keySelector)',
      ['$a.${name}To'],
    );
    final [base] = fresh.read('=>${name}To(«{}|destination»,keySelector);');
    fresh.equal(
      'initial membership',
      base == '{}' ? 'false' : 'isPresent',
      'false',
    );
    fresh.put('selector(element)', rhs, 'selector(element)', rhs);
  }

  for (final id in [
    'mapKeys',
    'mapValues',
    'filter',
    'filterNot',
    'filterKeys',
    'filterValues',
  ]) {
    b.collection('KtxMap.$id').checkWrites('self.entries');
  }
  final list = b.collection('KtxMap.toList');
  final parts = list.derive('self.entries');
  list.emit(
    parts.value,
    list.goal.value,
    take: parts.guard,
    keep: list.goal.guard,
  );
  for (final throws in [true, false]) {
    final p = rule(
      'KtxMap.${throws ? "getValue" : "getOrElseIfMissing"}',
      'result == lookup(this, key, missing: ${throws ? "StateError" : "defaultValue()"})',
    );
    const guard = 'value==null && «!containsKey(key)|containsKey(key)»';
    final [member] = p.read(
      '''{final value=this[key];${throws ? "if($guard){throw StateError('Key \$key is missing in the map');}return value as V;" : "return $guard?defaultValue():value as V;"}}''',
    );
    final missing = 'value==nil && ${member.startsWith("!") ? "!" : ""}hasKey';
    const pre = 'hasKey || value==nil';
    p.equal('absence', missing, '!hasKey', given: pre);
    p.equal(
      'outcome',
      '$missing?onMissing:value',
      'hasKey?value:onMissing',
      given: pre,
    );
  }
  _grouping(b);
}

void _grouping(Book b) {
  final rule = b.rule;
  final ctor = rule(
    'Grouping.new',
    'captures(_source, keyOf) && lazySource(_source)',
  );
  final [fst, snd] = ctor.read(
    'Grouping ( this . «_source|keyOf» , this . «_source|keyOf» ) ;',
  );
  ctor.equal('stored pair', 'pair($fst,$snd)', 'pair(_source,keyOf)');
  for (final field in ['_source', 'keyOf']) {
    final p = rule('Grouping.$field', 'identical(result, initial($field))', [
      'Grouping.new',
    ]);
    p.read(
      field == '_source'
          ? 'final Iterable < T > _source ;'
          : 'final K Function ( T element ) keyOf ;',
    );
    p.equal('immutable field', field, 'original', given: 'original==$field');
  }
  final grouping = rule(
    'KtxIterableAssociate.groupingBy',
    'result == lazyGroups(this, keySelector)',
    ['Grouping.new'],
  );
  final args = grouping.read(
    '=>Grouping(«this|keySelector»,«keySelector|this»);',
  );
  grouping.call(
    'Grouping.new',
    args.map((s) => s == 'this' ? 'source' : s).toList(),
    ['source', 'keySelector'],
  );
  final aggregate = rule(
    'Grouping.aggregate',
    'result == aggregateBy(_source, keyOf, operation, first: absentKey)',
    ['Grouping._source', 'Grouping.keyOf', 'storesRecords', 'put'],
  );
  final [missing] = aggregate.read(
    '''{final records=storesRecords<K>()||storesRecords<R>();final result=<K,R>{};for(final element in _source){
    final key=keyOf(element); final accumulator=result[key];
    final first=accumulator==null && «!result.containsKey(key)|result.containsKey(key)»;
    final value=operation(key,accumulator,element,first);put(result,key,value,records:records);}return result;}''',
  );
  final first = 'old==nil && ${missing.startsWith("!") ? "!" : ""}hasOld';
  const pre = 'hasOld || old==nil';
  aggregate.equal('first flag', first, '!hasOld', given: pre);
  aggregate.put(
    'key',
    'op(key,old,x,($first)?1:0)',
    'key',
    'op(key,old,x,hasOld?0:1)',
    given: pre,
  );

  for (final fold in [true, false]) {
    final p = rule(
      'Grouping.${fold ? "fold" : "reduce"}',
      'result == ${fold ? "foldBy(_source, keyOf, initialValue, operation)" : "reduceBy(_source, keyOf, operation)"}',
      ['Grouping.aggregate'],
    );
    final [guard] = p.read(
      fold
          ? '=>aggregate((_,accumulator,element,first)=>operation(«first|!first»?initialValue:accumulator as R,element),);'
          : '=>aggregate((key,accumulator,element,first)=>«first|!first»?element:operation(key,accumulator as T,element),);',
    );
    final condition = guard == 'first' ? '!hasOld' : 'hasOld';
    p.put(
      'key',
      fold ? 'op($condition?seed:old,x)' : '$condition?x:op(key,old,x)',
      'key',
      fold ? 'hasOld?op(old,x):op(seed,x)' : 'hasOld?op(key,old,x):x',
    );
  }
  final count = rule(
    'Grouping.eachCount',
    'result == frequencies(_source, keyOf)',
    ['Grouping._source', 'Grouping.keyOf', 'storesRecords', 'put'],
  );
  final [zero, delta] = count.read(
    '''{final records=storesRecords<K>();final result=<K,int>{};
     for(final element in _source){final key=keyOf(element);put(result,key,(result[key]??«0|1»)+«1|2»,records:records);}return result;}''',
  );
  count.put('key', '(hasOld?old:$zero)+$delta', 'key', 'hasOld?old+1:1');
  count.fold(
    zero,
    '0',
    'key==q?old+$delta:old',
    'hits+(key==q?1:0)',
    given: 'old==hits && hits>=0',
  );
}
