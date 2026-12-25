import 'proof.dart';

void values(Book book) {
  final rule = book.rule;
  for (final take in [true, false]) {
    final p = rule(
      'KtxScope.take${take ? "If" : "Unless"}',
      'Keep the receiver iff the predicate is ${take ? "true" : "false"}.',
    );
    final [yes, no] = p
        .read('=> predicate(this) ? «this|null» : «this|null»;')
        .map((s) => s == 'this' ? 'x' : 'nil')
        .toList();
    p.equal(
      'nullable selection',
      'isMatch ? $yes : $no',
      take ? '!isMatch ? nil : x' : '!isMatch ? x : nil',
    );
  }
  for (final let in [true, false]) {
    final p = rule(
      'KtxScope.${let ? "let" : "also"}',
      'Call once with the receiver and return ${let ? "the result" : "the receiver"}.',
    );
    final [arg] = p.read(
      let ? '=> block(«this|null»);' : '{block(«this|null»);return this;}',
    );
    final receiver = arg == 'this' ? 'x' : 'nil';
    p.equal('call trace', 'event($receiver)', 'event(x)');
    p.equal('value', let ? 'block($receiver)' : 'x', let ? 'block(x)' : 'x');
  }
  final repeat = rule('repeat', 'Call exactly on [0, max(0,times)) in order.');
  final [start, op, update] = repeat.read(
    '{for(var index=«0|1»;index «<|<=» times;index«++|--»){action(index);}}',
  );
  final after = update == '++' ? 'i+1' : 'i-1';
  repeat.equal('base', start, '0');
  repeat.prove(
    'one callback then strict progress',
    'i >= 0 && i < times && $after == i+1 && times-($after) < times-i',
    given: 'i>=0 && i $op times',
  );
  repeat.prove(
    'exit',
    'i==(times>0?times:0)',
    given: 'i>=0 && i<=(times>0?times:0) && !(i $op times)',
  );

  for (final n in [2, 3]) {
    final kind = n == 2 ? 'Pair' : 'Triple';
    final positions = [for (var i = 1; i <= n; i++) '\$$i'];
    final slot = '«${positions.join('|')}»';
    final literal = rule(
      'Ktx${kind}ToList.toList',
      'List of $n fields in record order.',
    );
    final fields = literal.read('=> [${List.filled(n, slot).join(',')}];');
    for (final (i, field) in positions.indexed) {
      final label = ['first', 'second', 'third'][i];
      final p = rule(
        'Ktx$kind.$label',
        'Projection of record component ${i + 1}.',
      );
      final [got] = p.read('=> $slot;');
      p.equal(
        'projection',
        'component${got.substring(1)}',
        'component${field.substring(1)}',
      );
      literal.equal(
        'index $i',
        'component${fields[i].substring(1)}',
        'component${i + 1}',
      );
    }
  }
  final pair = rule('KtxTo.to', 'Pair with receiver first, argument second.', [
    'KtxPair.first',
    'KtxPair.second',
  ]);
  final fields = pair.read('=> («this|that»,«this|that»);');
  for (final i in [0, 1]) {
    pair.equal(
      'projection $i',
      fields[i] == 'this' ? 'x' : 'y',
      i == 0 ? 'x' : 'y',
    );
  }

  for (final (kind, empty) in [
    ('List', '<E>[]'),
    ('Map', '<K,V>{}'),
    ('Set', '<E>{}'),
  ]) {
    final name = kind.toLowerCase();
    final p = rule(
      'build$kind',
      'One builder call on an empty $name, followed by an unmodifiable snapshot.',
    );
    final frozen = kind == 'Map'
        ? 'UnmodifiableMapView({...map})'
        : '$kind.unmodifiable($name)';
    final [out] = p.read(
      '{final $name=$empty;builderAction($name);return «$frozen|$name»;}',
    );
    // Abstract constructor semantics: a snapshot records the builder state
    // and rejects subsequent writes even through the escaped builder alias.
    final freeze = out == frozen;
    p.equal('read-only', freeze ? 'false' : 'true', 'false');
    p.equal(
      'later observation',
      freeze ? 'read(built(empty),q)' : 'read(later,q)',
      'read(built(empty),q)',
    );
  }
  for (final (kind, empty) in [
    ('List', '<T>[]'),
    ('Iterable', 'Iterable<T>.empty()'),
    ('Map', '<K,V>{}'),
    ('Set', '<T>{}'),
  ]) {
    final p = rule(
      'KtxNullable$kind.orEmpty',
      'Preserve identity when present, otherwise supply an empty $kind.',
    );
    final [action] = p.read('=> this ?? «$empty|this»;');
    p.equal(
      'identity',
      'x==nil ? ${action == "this" ? "nil" : "empty"} : x',
      'x!=nil ? x : empty',
    );
    if (kind == 'Map' || kind == 'Iterable') {
      final test = rule(
        'KtxNullable$kind.isNullOrEmpty',
        'True exactly for null or cardinality zero.',
      );
      final [fallback] = test.read('=> this?.isEmpty ?? «true|false»;');
      test.equal(
        'nullable test',
        'x==nil ? $fallback : n==0',
        'x==nil || n==0',
        given: 'n>=0',
      );
    }
  }
  for (final kind in ['List', 'Set', 'IterableTransform', 'Map']) {
    final p = rule(
      'Ktx$kind.ifEmpty',
      'Call the fallback exactly when empty and otherwise keep identity.',
    );
    final [guard] = p.read('=> «isEmpty|isNotEmpty» ? defaultValue() : this;');
    final test = guard == 'isEmpty' ? 'n==0' : 'n!=0';
    p.equal(
      'value',
      '$test ? fallback : x',
      'n>0 ? x : fallback',
      given: 'n>=0',
    );
    p.equal('calls', '$test ? 1 : 0', 'n>0?0:1', given: 'n>=0');
  }
  rule('UseResult._', 'Zero-field constant constructor.')
    ..read('const UseResult . _ ( ) ;')
    ..equal('field cardinality', '0', '0');
  rule(
      'useResult',
      'The constant annotation is the canonical zero-field instance.',
      ['UseResult._'],
    )
    ..read('const UseResult useResult = UseResult . _ ( ) ;')
    ..equal('constant identity', 'canonical(tag)', 'canonical(tag)');
  rule(
      'defaultRandom',
      'One shared random source on successful initialization.',
    )
    ..read('final Random defaultRandom = Random ( ) ;')
    ..equal(
      'lazy final getter',
      'isReady ? stored : fresh',
      'isReady ? stored : fresh',
    );
  rule('noElement', 'Construct StateError for the empty-input branch.')
    ..read("=> StateError('No element');")
    ..equal('error kind', 'stateError', 'stateError');
  final list = rule(
    'asList',
    'Preserve iteration order and reuse an existing list.',
    ['copyOf'],
  );
  final [branch] = list.read(
    '=> iterable is List<T> ? «iterable|iterable.toList()» : copyOf(iterable);',
  );
  list.equal('list branch', branch == 'iterable' ? 'source' : 'copy', 'source');
  list.equal(
    'item',
    'isList ? read(source,i) : read(copy,i)',
    'read(source,i)',
    given: 'read(copy,i)==read(source,i)',
  );
}

void comparisons(Book book) {
  final rule = book.rule;
  for (final id in ['naturalOrder', 'reverseOrder', 'KtxComparator.reversed']) {
    final reverse = id == 'reverseOrder' || id.endsWith('.reversed');
    final p = rule(
      id,
      '${reverse ? "Exchange" : "Preserve"} arguments of the underlying comparison.',
    );
    final [l, r] = p.read(
      id.endsWith('.reversed')
          ? '=> (a,b)=>this(«a|b»,«a|b»);'
          : '=> (a,b)=>«a|b».compareTo(«a|b»);',
    );
    p.equal('order', 'cmp($l,$r)', reverse ? 'cmp(b,a)' : 'cmp(a,b)');
  }
  for (final id in ['compareValues', 'nullsFirst', 'nullsLast']) {
    final direct = id == 'compareValues';
    final last = id == 'nullsLast';
    final p = rule(
      id,
      'Nulls ${last ? "last" : "first"}, otherwise delegate to the comparison.',
    );
    const branch =
        'if(a==null)return b==null?«0|1» : «-1|1»; if(b==null)return «1|-1»;';
    final [same, left, right, l, r] = p.read(
      direct
          ? '{$branch return «a|b».compareTo(«a|b»);}'
          : '{final compare=comparator??(T a,T b)=>(a as Comparable<Object?>).compareTo(b);return(a,b){$branch return compare(«a|b»,«a|b»);};}',
    );
    final result =
        'a==nil ? (b==nil?$same:$left) : b==nil ? $right : cmp($l,$r)';
    p.equal(
      'extended order',
      result,
      'a!=nil && b!=nil ? cmp(a,b) : a==b ? 0 : a==nil ? ${last ? 1 : -1} : ${last ? -1 : 1}',
    );
    p.prove(
      'sign agrees with extended ranks',
      '(($result)<0)==(ra<rb) && (($result)>0)==(ra>rb)',
      given:
          '(a==nil ? ra==0 : ra${last ? "<" : ">"}0) && (b==nil ? rb==0 : rb${last ? "<" : ">"}0) && '
          '((cmp(a,b)<0)==(ra<rb)) && ((cmp(a,b)>0)==(ra>rb))',
    );
  }
  final chain = rule(
    'compareValuesBy',
    'First non-zero comparison among the present selectors, in priority order.',
    ['compareValues'],
  );
  const names = ['selector', 'second', 'third', 'fourth', 'fifth'];
  String compare(String key) => 'compareValues($key(«a|b»),$key(«a|b»))';
  final slots = chain.read(
    '{var result=${compare(names.first)};'
    '${names.skip(1).map((s) => "if(result «==|!=» 0 && $s!=null){result=${compare(s)};}").join()}return result;}',
  );
  chain.equal('primary selector', 'k0(${slots[0]},${slots[1]})', 'k0(a,b)');
  const prev = 'prior';
  for (var i = 1; i < 5; i++) {
    final k = i * 3;
    final step =
        '($prev) ${slots[k - 1]} 0 && isPresent$i ? k$i(${slots[k]},${slots[k + 1]}) : ($prev)';
    chain.equal(
      'selector ${i + 1}',
      step,
      'prior!=0 || !isPresent$i ? prior : k$i(a,b)',
    );
  }
  final factory = rule(
    'compareBy',
    'Lift the five-selector lexicographic order.',
    ['compareValuesBy', 'compareValues'],
  );
  final params = ['a', 'b', ...names];
  final order = factory.read(
    '=>(second??third??fourth??fifth)==null?(a,b)=>compareValues(selector(«a|b»),selector(«a|b»)):(a,b)=>compareValuesBy(«a|b»,«a|b»,${List.filled(5, "«${names.join('|')}»").join(',')});',
  );
  factory.equal(
    'single selector',
    'cmp(key(${order[0]}),key(${order[1]}))',
    'cmp(key(a),key(b))',
  );
  factory.call('compareValuesBy', order.sublist(2), params);
  for (final id in [
    'compareByWith',
    'compareByDescending',
    'thenBy',
    'thenByDescending',
    'thenComparator',
    'thenDescending',
  ]) {
    final by = id.contains('By');
    final desc = id.endsWith('Descending');
    final then = id.startsWith('then');
    final natural = by && id != 'compareByWith';
    final p = rule(
      then ? 'KtxComparator.$id' : id,
      '${then ? "On ties use" : "Use"} ${desc ? "reverse" : "forward"} ${by ? "key" : "element"} comparison.',
      natural ? ['compareValues'] : [],
    );
    final key = by ? 'selector(«a|b»)' : '«a|b»';
    final call = '${natural ? 'compareValues' : 'comparator'}($key,$key)';
    final parts = p.read(
      then
          ? '=> (a,b)=>switch(this(a,b)){«0|1» => $call,final result=>result,};'
          : '=> (a,b)=>$call;',
    );
    final actual = 'cmp(${parts[parts.length - 2]},${parts.last})';
    final spec = desc ? 'cmp(b,a)' : 'cmp(a,b)';
    p.equal(
      'tie break',
      then ? 'primary==${parts.first}?$actual:primary' : actual,
      then ? 'primary!=0?primary:$spec' : spec,
    );
  }
}
