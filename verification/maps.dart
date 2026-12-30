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
  _byKey(b, transformed: false);
  _byKey(b, transformed: true);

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

/// Both families index the original item. Only the stored value changes
/// when a transform is present. Bind the actual write independently.
void _byKey(Book b, {required bool transformed}) {
  const owner = 'KtxIterableAssociate';
  final suffix = transformed ? 'Transform' : '';
  final type = transformed ? 'V' : 'T';
  final selectors = transformed ? 'keySelector, valueTransform' : 'keySelector';
  final expected = transformed ? 'valueTransform(element)' : 'element';
  final stored = transformed
      ? '«valueTransform(element)|keySelector(element)|element»'
      : '«element|null»';

  b.collection('$owner.associateBy$suffix').checkWrites('self');
  final index = b.rule(
    '$owner.associateBy${suffix}To',
    'writeLastByKey(destination, this, $selectors) && identical(result, destination)',
    ['storesRecords', 'put'],
  );
  final comma = transformed ? ',' : '';
  final [key, value] = index.read('''{
    final records=storesRecords<K>()||storesRecords<$type>();
    for($iterable){
      put(destination,keySelector(«element|null»),$stored,records:records$comma);
    }
    return destination;
  }''');
  index.put(
    'keySelector($key)',
    value,
    'keySelector(element)',
    expected,
    dest: true,
  );

  final name = 'groupBy$suffix';
  final append = b.rule(
    '$owner.${name}To',
    'appendGroups(destination, this, $selectors) && identical(result, destination)',
    ['storesRecords', 'push'],
  );
  final [input, item] = append.read('''{
    final records=storesRecords<$type>();
    for($iterable){
      final group=destination[keySelector(«element|null»)]??=[];
      push(group,$stored,records:records);
    }
    return destination;
  }''');
  final bucket = 'hasOld?snoc(old,$expected):snoc(empty,$expected)';
  append.put(
    'keySelector($input)',
    'snoc(hasOld?old:empty,$item)',
    'keySelector(element)',
    bucket,
    dest: true,
  );
  append.emit(
    item,
    expected,
    take: 'keySelector($input)==q',
    keep: 'keySelector(element)==q',
    destination: true,
    label: 'bucket',
  );

  final fresh = b.rule(
    '$owner.$name',
    'result == orderedGroups(this, $selectors)',
    ['$owner.${name}To'],
  );
  final [base] = fresh.read('=>${name}To(«{}|destination», $selectors);');
  fresh.equal(
    'initial membership',
    base == '{}' ? 'false' : 'isPresent',
    'false',
  );
  fresh.put('keySelector(element)', bucket, 'keySelector(element)', bucket);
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

  // Each operation that returns a fresh map starts its destination variant
  // with no keys. The callback and any initial value pass through unchanged.
  for (final (name, law, params) in [
    ('eachCount', 'frequencies(_source, keyOf)', <String>[]),
    (
      'aggregate',
      'aggregateBy(_source, keyOf, operation, first: absentKey)',
      ['operation'],
    ),
    (
      'fold',
      'foldBy(_source, keyOf, initialValue, operation)',
      ['initialValue', 'operation'],
    ),
    (
      'foldWithKey',
      'foldByKey(_source, keyOf, initialValueSelector, operation)',
      ['initialValueSelector', 'operation'],
    ),
    ('reduce', 'reduceBy(_source, keyOf, operation)', ['operation']),
  ]) {
    final target = 'Grouping.${name}To';
    final fresh = rule('Grouping.$name', 'result == $law', [target]);
    final tail = params.isEmpty ? '' : ',${params.join(",")}';
    final [base] = fresh.read('=>${name}To(«{}|destination»$tail);');
    fresh.call(
      target,
      [base == '{}' ? 'empty' : 'destination', ...params],
      ['empty', ...params],
    );
  }

  const identity = ' && identical(result, destination)';
  final aggregate = rule(
    'Grouping.aggregateTo',
    'aggregateInto(destination, _source, keyOf, operation, first: absentKey)$identity',
    ['Grouping._source', 'Grouping.keyOf', 'storesRecords', 'put'],
  );
  final [missing] = aggregate.read(
    '''{final records=storesRecords<K>()||storesRecords<R>();for(final element in _source){
    final key=keyOf(element); final accumulator=destination[key];
    final first=accumulator==null && «!destination.containsKey(key)|destination.containsKey(key)»;
    final value=operation(key,accumulator,element,first);put(destination,key,value,records:records);}return destination;}''',
  );
  final first = 'old==nil && ${missing.startsWith("!") ? "!" : ""}hasOld';
  const pre = 'hasOld || old==nil';
  aggregate.equal('first flag', first, '!hasOld', given: pre);
  aggregate.put(
    'key',
    'op(key,old,x,($first)?1:0)',
    'key',
    'op(key,old,x,hasOld?0:1)',
    dest: true,
    given: pre,
  );

  for (final fold in [true, false]) {
    final p = rule(
      'Grouping.${fold ? "foldTo" : "reduceTo"}',
      fold
          ? 'foldInto(destination, _source, keyOf, initialValue, operation)$identity'
          : 'reduceInto(destination, _source, keyOf, operation)$identity',
      ['Grouping.aggregateTo'],
    );
    final [guard] = p.read(
      fold
          ? '=>aggregateTo(destination,(_,accumulator,element,first)=>operation(«first|!first»?initialValue:accumulator as R,element),);'
          : '=>aggregateTo(destination,(key,accumulator,element,first)=>«first|!first»?element:operation(key,accumulator as T,element),);',
    );
    final condition = guard == 'first' ? '!hasOld' : 'hasOld';
    p.put(
      'key',
      fold ? 'op($condition?seed:old,x)' : '$condition?x:op(key,old,x)',
      'key',
      fold ? 'hasOld?op(old,x):op(seed,x)' : 'hasOld?op(key,old,x):x',
      dest: true,
    );
  }

  final keyed = rule(
    'Grouping.foldWithKeyTo',
    'foldByKeyInto(destination, _source, keyOf, initialValueSelector, operation)$identity',
    ['Grouping.aggregateTo'],
  );
  final [guard] = keyed.read(
    '''=>aggregateTo(destination,(key,accumulator,element,first){
    final value=«first|accumulator==null»?initialValueSelector(key,element):accumulator as R;
    return operation(key,value,element);});''',
  );
  // A null left by an earlier page is a valid starting value.
  final initialize = guard == 'first' ? '!hasOld' : 'old==nil';
  keyed.equal('initialize once', initialize, 'hasOld==false', given: pre);
  keyed.put(
    'key',
    'op(key,$initialize?seed(key,x):old,x)',
    'key',
    'hasOld?op(key,old,x):op(key,seed(key,x),x)',
    dest: true,
    given: pre,
  );

  final count = rule(
    'Grouping.eachCountTo',
    'addFrequencies(destination, _source, keyOf)$identity',
    ['Grouping._source', 'Grouping.keyOf', 'storesRecords', 'put'],
  );
  final [zero, delta] = count.read(
    '''{final records=storesRecords<K>();
     for(final element in _source){final key=keyOf(element);
     put(destination,key,(destination[key]??«0|1»)+«1|2»,records:records);}return destination;}''',
  );
  count.put(
    'key',
    '(hasOld?old:$zero)+$delta',
    'key',
    'hasOld?old+1:1',
    dest: true,
  );
  count.fold(
    'hasOld?initial:$zero',
    'hasOld?initial:0',
    'key==q?old+$delta:old',
    'base+hits+(key==q?1:0)',
    given: 'old==base+hits && hits>=0',
  );
}
