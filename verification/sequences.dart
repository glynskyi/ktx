import 'proof.dart';

/// Extensional list induction. For a common output prefix of length m, prove
/// equality of the next length and of the value at *every* valid index j.
/// For destinations m initially includes their existing contents. The same
/// construction works for the trace of calls to a void callback.
extension Prefix on Proof {
  void checkItems(String input, {bool spread = false}) {
    final actual = derive(input, spread: spread);
    emit(
      actual.value,
      goal.value,
      take: actual.guard,
      keep: goal.guard,
      spread: spread,
    );
  }

  void emit(
    String value,
    String spec, {
    String take = 'true',
    String keep = 'true',
    bool destination = false,
    bool spread = false,
    String given = 'true',
    String label = 'output',
  }) {
    final actual = spread ? 'width($value)' : '1';
    final ref = spread ? 'width($spec)' : '1';
    final assumptions =
        '($given) && m>=0 && ${spread ? '$actual>=0 && $ref>=0' : 'true'}';
    final added = '(($take)?$actual:0)';
    final count = '(($keep)?$ref:0)';
    if (destination) {
      prove(
        '$label base',
        'initialLength>=0 && initialLength+0==initialLength',
        given: 'initialLength>=0',
      );
    } else {
      // The literal is empty. Consequently no output index is readable.
      prove('$label base', '!(0<=j && j<0)');
    }
    equal('$label size', 'm+$added', '($keep)?m+$ref:m', given: assumptions);
    final actualAt = spread ? 'at($value,j-m)' : value;
    final expectedAt = spread ? 'at($spec,j-m)' : spec;
    // The branch without emissions has no new positions. The old prefix
    // remains observable, so this obligation is satisfiable even for skips.
    equal(
      '$label item',
      'j<m ? oldItem(j) : $actualAt',
      'j>=m && ($keep) ? $expectedAt : oldItem(j)',
      given: '$assumptions && j>=0 && j<m+$count',
    );
    prove(
      '$label prefix is preserved',
      'j<m+$added && (j<m ? oldItem(j):$actualAt)==oldItem(j)',
      given: '$assumptions && j>=0 && j<m',
    );
  }
}

const iterable = 'final element in this';
const transform = 'KtxIterableTransform';
const indices = 'KtxIterableIndexed';

void _indexed(Book b) {
  // A post-increment yields the current prefix length even if the item is
  // discarded or expanded. Each accepted loop increments exactly once.
  for (final (id, body) in [
    (
      'mapIndexed',
      '''final self=this;if(self is List<T>&&!storesRecords<R>()){
      return List.generate(self.length,(index)=>transform(«index|0»,self[index]),);}
      var index=0;return[for(final element in self)transform(«index++|++index»,element)];''',
    ),
    (
      'mapIndexedTo',
      '''final records=storesRecords<R>();var index=0;
      for($iterable){push(destination,transform(«index++,element|element,index++»),records:records);}return destination;''',
    ),
    (
      'mapIndexedNotNull',
      'var index=0;return[for($iterable)?transform(«index++|++index»,element)];',
    ),
    (
      'flatMapIndexed',
      'var index=0;return[for($iterable)...transform(«index++|++index»,element)];',
    ),
    (
      'filterIndexed',
      'var index=0;return[for($iterable)if(predicate(«index++|++index»,element))element,];',
    ),
  ]) {
    final dest = id.endsWith('To'),
        filter = id == 'filterIndexed',
        nullable = id.endsWith('NotNull'),
        spread = id.startsWith('flat');
    final p = b.rule(
      '$indices.$id',
      'result == ${dest ? "appendTo(destination, " : ""}${filter ? "selectIndexed(this, predicate)" : "transformIndexed(this, transform${nullable
                ? ", skipNull: true"
                : spread
                ? ", flatten: true"
                : ""})"}${dest ? ")" : ""}',
      [if (dest || id == 'mapIndexed') 'storesRecords', if (dest) 'push'],
    );
    final args = p.read('{$body}');
    const pre = 'index==n && n>=0';
    p.equal('next cursor', 'index+1', 'n+1', given: pre);
    if (id == 'mapIndexed') {
      p.emit(
        'fn(${args.first},element)',
        'fn(n,element)',
        given: pre,
        label: 'generated',
      );
    }
    final pos = args.last.startsWith('++') ? 'index+1' : 'index';
    final value = args.last.startsWith('element')
        ? 'fn(element,index)'
        : 'fn($pos,element)';
    p.emit(
      filter ? 'element' : value,
      filter ? 'element' : 'fn(n,element)',
      take: filter
          ? 'isMatch($pos,element)'
          : nullable
          ? '$value!=nil'
          : 'true',
      keep: filter
          ? 'isMatch(n,element)'
          : nullable
          ? 'fn(n,element)!=nil'
          : 'true',
      destination: dest,
      spread: spread,
      given: pre,
    );
  }
}

void sequences(Book b) {
  final rule = b.rule;
  _indexed(b);
  final map = b.collection('$transform.mapNotNull');
  map.checkItems('self');
  final dest = rule(
    '$transform.mapNotNullTo',
    'result == appendTo(destination, nonNull(map(transform)))',
    ['storesRecords'],
  );
  dest.read(
    '''{if(storesRecords<R>()){return destination..addAll([for($iterable)?transform(element)]);}
    for($iterable){if(transform(element) case final result?)destination.add(result);}return destination;}''',
  );
  dest.emit(
    'result',
    'f(x)',
    destination: true,
    take: 'result!=nil',
    keep: 'f(x)!=nil',
    given: 'result==f(x)',
  );
  final filter = b.collection('$transform.filterNot');
  filter.checkItems('self');
  final toList = rule(
    'KtxMap.mapToListTo',
    'result == appendTo(destination, entries.map(onEntry(transform)))',
    ['push', 'storesRecords'],
  );
  final [args] = toList.read(
    '{final records=storesRecords<R>();forEach((key,value)=>push(destination,transform(«key,value|value,key»),records:records),);return destination;}',
  );
  toList.emit('f($args)', 'f(key,value)', destination: true);
  final fresh = rule(
    'KtxMap.mapToList',
    'result == entries.map(onEntry(transform))',
    ['KtxMap.mapToListTo', 'storesRecords'],
  );
  final [keys] = fresh.read(
    '=>storesRecords<R>()?[for(final MapEntry(:key,:value) in entries)transform(«key,value|value,key»)]:mapToListTo([],transform);',
  );
  fresh.emit('f($keys)', 'f(key,value)');
  for (final spread in [true, false]) {
    final p = b.collection(spread ? 'KtxMap.flatMap' : 'KtxMap.mapNotNull');
    p.checkItems('self.entries', spread: spread);
  }
  final held = rule('asHeld', 'result == holdOrCopy(iterable)', ['copyOf']);
  held.read(
    '=>iterable is List<T> || iterable is Set<T> || iterable is Queue<T>?iterable:copyOf(iterable);',
  );
  held.equal(
    'identity',
    'isList||isSet||isQueue?source:copy',
    'isHeld?source:copy',
    given: 'isHeld==(isList||isSet||isQueue)',
  );
  held.equal(
    'contents',
    'isHeld ? at(source,j):at(copy,j)',
    'at(source,j)',
    given: 'at(copy,j)==at(source,j)',
  );
  for (final owner in [transform, 'KtxSet', 'KtxList']) {
    for (final mode in [
      'onEach',
      'onEachIndexed',
      if (owner == transform) 'forEachIndexed',
    ]) {
      final byIndex = mode.endsWith('Indexed');
      final hold = owner == transform && mode != 'forEachIndexed';
      final init = hold ? 'final elements=asHeld(this);' : '';
      final name = hold ? 'elements' : 'this';
      final p = rule(
        '${byIndex && owner == transform ? indices : owner}.$mode',
        'trace(action) == ${byIndex ? "indexed" : "items"}(this)${mode == "forEachIndexed"
            ? ""
            : hold
            ? " && result == holdOrCopy(this)"
            : " && identical(result, this)"}',
        [if (hold) 'asHeld'],
      );
      if (!byIndex) {
        p.read(
          '{ $init ${hold ? "elements." : ""}forEach(action); return $name; }',
        );
        p.emit('element', 'element', label: 'callback');
      } else {
        final [call] = p.read(
          '{$init var index=0;for(final element in $name){action(«index++|++index»,element);}${mode == "forEachIndexed" ? "" : "return $name;"}}',
        );
        final args = call == 'index++' ? 'index,element' : 'index+1,element';
        p.emit(
          'event($args)',
          'event(n,element)',
          given: 'n>=0 && index==n && m==n',
          label: 'callback',
        );
      }
    }
  }
  final flat = b.collection('KtxIterableOfIterables.flatten');
  flat.checkItems('self', spread: true);
  final slice = rule(
    'KtxListSlice.slice',
    'result == gather(this, indices, invalid: RangeError)',
    ['elementsAt', 'asList'],
  );
  slice.read('=>elementsAt(this,asList(indices));');
  slice.call('elementsAt', ['source', 'indices'], ['source', 'indices']);

  final unzip = rule(
    'KtxIterableOfPairs.unzip',
    'result == (firsts(this), seconds(this))',
    ['asList', 'storesRecords'],
  );
  final [left, right] = unzip.read(r'''{final pairs=asList(this);
    if(storesRecords<A>()||storesRecords<B>()){
      return([for(final(first,_)in pairs)first],[for(final(_,second)in pairs)second],);}
    return(List.generate(pairs.length,(index)=>pairs[index].$«1|2»),
       List.generate(pairs.length,(index)=>pairs[index].$«1|2»),);}''');
  unzip.emit('isRecord?slot1:slot$left', 'slot1', label: 'left');
  unzip.emit('isRecord?slot2:slot$right', 'slot2', label: 'right');
  final part = rule(
    '$transform.partition',
    'result == (matching(this, predicate), rejected(this, predicate))',
    ['storesRecords', 'push'],
  );
  final [yes, no] = part.read(
    '{final records=storesRecords<T>();final matching=<T>[];final rest=<T>[];for($iterable){push(predicate(element)?«matching|rest»:«matching|rest»,element,records:records);}return(matching,rest);}',
  );
  final lhs = '(isMatch ? ${yes == "matching"} : ${no == "matching"})';
  part.emit('element', 'element', take: lhs, keep: 'isMatch', label: 'matches');
  part.emit(
    'element',
    'element',
    take: '!$lhs',
    keep: '!isMatch',
    label: 'others',
  );
  part.prove('conservation', 'a+($lhs?1:0)+b+($lhs?0:1)==n+1', given: 'a+b==n');
  final distinct = rule(
    '$transform.distinctBy',
    'result == firstByKey(this, selector)',
  );
  final [guard] = distinct.read(
    '{final seen=<Object?>{};return[for($iterable)if(«seen.add(selector(element))|!seen.add(selector(element))»)element,];}',
  );
  distinct.emit(
    'element',
    'element',
    take: guard.startsWith('!') ? 'isSeen' : '!isSeen',
    keep: 'hits==0',
    given: 'hits>=0 && (isSeen==(hits>0))',
  );
  distinct.equal(
    'seen after insertion',
    'isSeen || key==q',
    'hits+(key==q?1:0)>0',
    given: 'hits>=0 && (isSeen==(hits>0))',
  );
  _zip(b);
  _fold(b);
}

void _zip(Book b) {
  final zip = b.rule(
    '$transform.zipWith',
    'result == pairwise(this, other, transform, length: shorter)',
    ['storesRecords'],
  );
  final [bound, left, right] = zip.read(
    '''{ final self=this;if(self is List<T>&&other is List<R>&&!storesRecords<V>()){
    return List.generate(«min|max»(self.length,other.length),(index)=>transform(self[index],other[index]),);}
    final first=self.iterator;final second=other.iterator;
    return[for(;first.moveNext()&&second.moveNext();)transform(«first|second».current,«first|second».current),];}''',
  );
  zip.equal(
    'generated size',
    'n${bound == "min" ? "<" : ">"}k?n:k',
    'k<n?k:n',
    given: 'n>=0 && k>=0',
  );
  const bounds = 'n>=0 && k>=0 && m>=0 && m<=n && m<=k';
  zip.prove('exit', 'm==(n<k?n:k)', given: '$bounds && !(m<n && m<k)');
  zip.prove(
    'progress',
    'm+1<=n && m+1<=k && n-(m+1)<n-m',
    given: '$bounds && m<n && m<k',
  );
  zip.emit(
    'f($left(m),$right(m))',
    'f(first(m),second(m))',
    given: '$bounds && m<n && m<k',
  );
  final pair = b.rule(
    '$transform.zip',
    'result == pairwise(this, other, pair, length: shorter)',
    ['$transform.zipWith'],
  );
  final [a, d] = pair.read('=>zipWith(other,(a,b)=>(«a|b»,«a|b»));');
  pair.equal('pair order', 'pair($a,$d)', 'pair(a,b)');
  final next = b.rule(
    '$transform.zipWithNext',
    'result == adjacentPairs(this)',
    ['asList'],
  );
  final [start, delta] = next.read(
    '{final source=asList(this);return[for(var index=«1|0»;index<source.length;index++)(source[index-«1|0»],source[index]),];}',
  );
  next.equal(
    'adjacent count',
    'n>$start?n-$start:0',
    'n==0?0:n-1',
    given: 'n>=0',
  );
  next.emit(
    'pair(item(index-$delta),item(index))',
    'pair(item(m),item(m+1))',
    given: 'm==index-$start && 0<index && index<n',
  );

  final adjacent = b.rule(
    '$transform.zipWithNextTransform',
    'result == adjacentPairs(this).mapPairs(transform)',
    ['storesRecords', 'push'],
  );
  final [first, second, saved] = adjacent.read('''{
    final iterator=this.iterator;if(!iterator.moveNext())return[];
    var previous=iterator.current;final result=<R>[];final records=storesRecords<R>();
    while(iterator.moveNext()){final current=iterator.current;
      push(result,transform(«previous|current»,«current|previous»),records:records);
      previous=«current|previous»;}
    return result;}''');
  // After reading the first item, m pairs have consumed exactly m+1 items.
  const state = 'm>=0 && m+1<n && previous==item(m) && current==item(m+1)';
  adjacent.emit('f($first,$second)', 'f(item(m),item(m+1))', given: state);
  adjacent.equal('next left item', saved, 'item(m+1)', given: state);
  adjacent.equal(
    'pair count at exit',
    'n==0?0:m',
    'n>1?n-1:0',
    given: 'n>=0 && (n==0 || m+1==n)',
  );
}

void _fold(Book b) {
  for (final ix in [false, true]) {
    final prefix = ix ? indices : transform;
    final suffix = ix ? 'Indexed' : '';
    final initCursor = ix ? 'var index=0;' : '';
    final index = ix ? '«index|index+1»,' : '';
    final step = 'operation($index«accumulator|element»,«element|accumulator»)';
    for (final running in [true, if (ix) false]) {
      final id = '${running ? 'runningFold' : 'fold'}$suffix';
      final p = b.rule(
        '$prefix.$id',
        'result == ${running ? "prefixFolds" : "foldLeft"}$suffix(this, initial, operation)',
      );
      final update = step.replaceFirst('«index|index+1»', 'index++');
      final args = p.read(
        running
            ? '{var accumulator=initial;${initCursor}return[accumulator,for($iterable)accumulator=$update,];}'
            : '{var accumulator=initial;${initCursor}for($iterable){accumulator=$update;}return accumulator;}',
      );
      if (ix) args.insert(0, 'index');
      final actual = 'op(${args.join(",")})',
          spec = 'op(${ix ? "n," : ""}prior,element)';
      const given = 'index==n && n>=0 && prior==accumulator';
      p.fold(
        'initial',
        'seed',
        actual,
        spec,
        given: given,
        baseGiven: 'seed==initial',
      );
      if (running) {
        p.emit(actual, spec, given: '$given && m==n+1');
        p.prove('prefix count', 'm+1==n+2', given: 'm==n+1');
      }
    }
    final scan = b.rule(
      '$prefix.scan$suffix',
      'result == prefixFolds$suffix(this, initial, operation)',
      ['$prefix.runningFold$suffix'],
    );
    final args = scan.read('=>runningFold$suffix(«initial|null»,operation);');
    scan.call('$prefix.runningFold$suffix', [...args, 'op'], ['initial', 'op']);

    for (final running in [false, true]) {
      final id = running
          ? 'runningReduce$suffix'
          : ix
          ? 'reduceIndexed'
          : 'reduceOrNull';
      final helper = ix && !running;
      final p = b.rule(
        helper ? '_reduceIndexed' : '$prefix.$id',
        'result == ${running ? "prefixReductions" : "reduceLeft"}$suffix(${helper ? "remaining(iterator)" : "this"}, operation${helper
            ? ""
            : running
            ? ", empty: []"
            : ", empty: null"})',
      );
      final init = helper
          ? ''
          : 'final iterator=this.iterator;if(!iterator.moveNext())return ${running ? "[]" : "null"};';
      final advance = ix
          ? 'for(var index=«1|0»;iterator.moveNext();index++)'
          : running
          ? 'for(;iterator.moveNext();)'
          : 'while(iterator.moveNext())';
      final apply = step.replaceAll('element', 'iterator.current');
      final args = p.read(
        '{$init var accumulator=iterator.current;'
        '${running ? "return[accumulator,$advance accumulator=$apply,];" : "$advance{accumulator=$apply;}return accumulator;"}'
        '}',
      );
      if (ix) p.equal('first callback index', args.removeAt(0), '1');
      final actual =
          'op(${args.join(",").replaceAll("iterator.current", "item(n)")})';
      final spec = 'op(${ix ? "n," : ""}prior,item(n))';
      const given = 'index==n && n>=1 && accumulator==prior';
      p.fold(
        'current',
        'item(0)',
        actual,
        spec,
        given: given,
        baseGiven: 'current==item(0)',
      );
      p.equal('number of callbacks', 'n>0?n-1:0', 'n<=1?0:n-1', given: 'n>=0');
      if (running) p.emit(actual, spec, given: '$given && m==n');
    }
  }
  for (final nullable in [true, false]) {
    final p = b.rule(
      '$indices.reduceIndexed${nullable ? "OrNull" : ""}',
      'result == reduceLeftIndexed(this, operation, empty: ${nullable ? "null" : "StateError"})',
      ['_reduceIndexed', if (!nullable) 'noElement'],
    );
    final [test] = p.read(
      nullable
          ? '{final iterator=this.iterator; return «iterator.moveNext()|!iterator.moveNext()»?_reduceIndexed<T>(iterator,operation):null;}'
          : '{final iterator=this.iterator;if(!«iterator.moveNext()|!iterator.moveNext()»)throw noElement();return _reduceIndexed(iterator,operation);}',
    );
    final empty = nullable ? 'nil' : 'error';
    p.equal(
      'result',
      '${test.startsWith("!") ? "n==0" : "n!=0"}?reduced:$empty',
      'n>0?reduced:$empty',
      given: 'n>=0',
    );
  }
}
