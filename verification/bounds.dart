import 'proof.dart';
import 'sequences.dart';

void bounds(Book b) {
  final rule = b.rule;
  final last = rule('KtxList.lastIndex', 'result == length - 1');
  final [offset] = last.read('=>length-«1|0»;');
  last.model("""
 /// @requires length >= 0
 /// @ensures result == length - 1
 int lastIndex(int length) => length - $offset;
 """);
  last.prove(
    'last',
    'n-$offset<n && n-$offset+1>=n && (n==0 || n-$offset>=0)',
    given: 'n>=0',
  );

  final limit = rule('countWithin', 'result == checkedCount(n, upper: length)');
  final [op, test] = limit.read(
    """{if(n«<|<=»0)throw ArgumentError.value(n,'n','Must not be negative');return «min|max»(n,length);}""",
  );
  limit.model("""
 /// @requires length >= 0 && n >= 0
 /// @ensures result >= 0 && result <= length && result <= n
 /// @ensures result == n || result == length
 int countWithin(int length, int n) => n ${test == "min" ? "<" : ">"} length ? n : length;
 """);
  limit.equal('reject', 'k$op 0', 'k<0');
  limit.equal(
    'clamp',
    'k${test == "min" ? "<" : ">"}n?k:n',
    'k>=n?n:k',
    given: 'k>=0 && n>=0',
  );

  final boundary = rule(
    'KtxList._endOfPrefix',
    'result == length - matchingSuffix(this, predicate).length',
  );
  final [guard, at, move] = boundary.read(
    '{var end=length;while(end«>|>=»0&&predicate(this[end-«1|0»])){end«--|++»;}return end;}',
  );
  final after = move == '--' ? 'i-1' : 'i+1';
  const inv = '0<=i && i<=n';
  boundary.prove('start', 'n>=0 && !(n<=j && j<n)', given: 'n>=0');
  boundary.prove(
    'safe access and decrease',
    'i-$at>=0 && i-$at<n && $after>=0 && $after<i',
    given: '$inv && i$guard 0',
  );
  boundary.prove(
    'suffix extends by the inspected item',
    'j==i-$at || j>=i',
    given: '$inv && i$guard 0 && $after<=j && j<n',
  );
  boundary.prove(
    'maximal at exit',
    'i==0 || !isMatch',
    given: '$inv && !(i$guard 0 && isMatch)',
  );
  for (final take in [true, false]) {
    for (final trailing in [true, false]) {
      final id =
          'KtxList.${take ? "take" : "drop"}Last${trailing ? "While" : ""}';
      final p = rule(
        id,
        'result == ${take ? "suffix" : "withoutSuffix"}(this, ${trailing ? "whileTrue: predicate" : "count: n"})',
        [trailing ? 'KtxList._endOfPrefix' : 'countWithin'],
      );
      final bound = trailing
          ? '_endOfPrefix(predicate)'
          : 'length-countWithin(length,n)';
      final [choice] = p.read(
        '=>sublist(${take ? "" : "0,"}«$bound|0|length»);',
      );
      final split = switch (choice) {
        'length' => 'n',
        '0' => '0',
        _ => trailing ? 'i' : 'n-(k<n?k:n)',
      };
      final pre = trailing
          ? 'n>=0 && 0<=i && i<=n && tail==n-i'
          : 'n>=0 && k>=0 && tail==(n<=k?n:k)';
      p.prove('valid split', '0<=$split && $split<=n', given: pre);
      final size = take ? 'n-($split)' : split;
      p.equal('length', size, take ? 'tail' : 'n-tail', given: pre);
      p.equal(
        'arbitrary index',
        take ? 'item(($split)+j)' : 'item(j)',
        take ? 'item(n-tail+j)' : 'item(j)',
        given: '$pre && j>=0 && j<$size',
      );
    }
    final remove = rule(
      'KtxList.remove${take ? "First" : "Last"}OrNull',
      'pop${take ? "Front" : "Back"}(old(this), this, result, empty: null)',
    );
    final [branch] = remove.read('=>isEmpty?null:«removeAt(0)|removeLast()»;');
    final first = branch == 'removeAt(0)';
    remove.equal(
      'popped item',
      'n==0?nil:item(${first ? "0" : "n-1"})',
      'n>0?item(${take ? "0" : "n-1"}):nil',
      given: 'n>=0',
    );
    remove.equal(
      'survivor',
      'item(i+(${first ? "0" : "n-1"}<=i?1:0))',
      'item(i+${take ? 1 : 0})',
      given: 'i>=0 && i<n-1',
    );
    final keep = rule(
      'KtxList.${take ? "retain" : "remove"}All',
      'this == ${take ? "members" : "nonMembers"}(old(this), elements) && result == (length != old(length))',
    );
    final [which, op] = keep.read(
      '''{final lookup=elements is Set<T>?elements:elements.toSet();
      final before=length;«removeWhere|retainWhere»(lookup.contains);return length«!=|==»before;}''',
    );
    keep.emit(
      'x',
      'x',
      take: which == 'removeWhere' ? '!isMember' : 'isMember',
      keep: take ? 'isMember' : '!isMember',
    );
    keep.equal(
      'mutation flag',
      'remaining$op n',
      'removed>0',
      given: 'n==remaining+removed && removed>=0',
    );
  }
  _random(b);
  _windows(b);
  _binary(b);
}

void _random(Book b) {
  const prefix = 'KtxIterableRandom';
  for (final nullable in [true, false]) {
    final p = b.rule(
      '$prefix.random${nullable ? "OrNull" : ""}',
      'occurrence(result, this, empty: ${nullable ? "null" : "StateError"})',
      ['asHeld', 'defaultRandom', if (!nullable) 'noElement'],
    );
    final [test, bound] = p.read(
      '''{final source=asHeld(this);if(source.«isEmpty|isNotEmpty»)
     ${nullable ? "return null;" : "throw noElement();"}return source.elementAt((random??defaultRandom).nextInt(source.length«|-1|+1»));}''',
    );
    p.equal(
      'empty case',
      test == 'isEmpty' ? 'n==0' : 'n!=0',
      'n==0',
      given: 'n>=0',
    );
    p.prove(
      'all and only legal choices',
      '(i>=0 && i<n$bound)==(0<=i && i<n)',
      given: 'n>0',
    );
  }
  final p = b.rule(
    '$prefix.shuffled',
    'fresh(result) && permutation(result, this)',
    ['copyOf'],
  );
  p.read('=>copyOf(this)..shuffle(random);');
  // A permutation is a composition of swaps. Count contributions
  // of the two affected positions for an arbitrary observed element.
  p.equal(
    'one transposition',
    'rest+(a==q?1:0)+(c==q?1:0)',
    '(c==q?1:0)+(a==q?1:0)+rest',
  );
}

const _max = '9223372036854775807';
const _half = '4611686018427387904';

void _windows(Book b) {
  const positive = 'size>0 && step>0';
  final check = b.rule('checkWindowSize', 'succeeds == (size > 0 && step > 0)');
  final [size, step] = check.read(
    """{
    if(size«<=|<»0){throw ArgumentError.value(size,'size','Must be greater than zero');}
    if(step«<=|<»0){throw ArgumentError.value(step,'step','Must be greater than zero');}}""",
  );
  check.equal('domain', '!(size$size 0 || step$step 0)', positive);
  final p = b.rule(
    'windowsOf',
    'result == intervals(length, size, step, partial).map(window)',
    ['checkWindowSize', 'storesRecords'],
  );
  final [threshold, partial, full, clip, sub, slot] = p.read("""{
  checkWindowSize(size,step);
  final int count;
  if(partial){count=length«==|!=»0?0:(length-«1|0»)~/step+1;}
  else{count=length«<|<=»size?0:(length-size)~/step+1;}
  R at(int index){final start=index*step;
    return window(start,start+«min|max»(size,length«-|+»start));}
  return storesRecords<R>()?[for(var index=0;index<count;index++)at(«index|0»)]
    :List.generate(count,at);}""");
  p.equal(
    'record window index',
    'at(isRecord?$slot:index)',
    'at(m)',
    given: '0<=m && m<count && index==m',
  );
  const inv = '$positive && 0<=i && i<n && n<=$_half && step<=$_max';
  const limit = '(isPartial?n-1:n-size)';
  p.equal(
    'empty window range',
    'isPartial?n$threshold 0:n$full size',
    '$limit<0',
    given: '$positive && n>=0',
  );
  p.equal(
    'inclusive last start',
    'isPartial?n-$partial:n-size',
    limit,
    given: '$positive && n>=0',
  );
  // For a nonnegative dividend, the last start is quotient * step.
  // Eliminate the product with the Euclidean division identity.
  p.prove(
    'last start fits and the next is out of range',
    '0<=last && last< n && last<=$limit && last+step>$limit',
    given:
        '$positive && $limit>=0 && last>=0 && last+rem==$limit && rem>=0 && rem<step',
  );
  p.prove(
    'count fits the VM',
    '1<=q+1 && q+1<=n && q+1<=$_max',
    given: '$positive && 0<=q && q<=$limit && n<=$_max',
  );
  final left = '(n$sub i)';
  final end = '(i+(size${clip == "min" ? "<" : ">"}$left?size:$left))';
  const stop = 'i>$limit';
  p.equal('include', '!($stop)', 'isPartial || size<=n-i', given: inv);
  p.model("""
 /// @requires i >= 0 && i < n && size > 0
 /// @ensures result > i && result <= n
 /// @ensures result - i == size || result == n
 int windowEnd(int i, int n, int size) {
   final left = n $sub i;
   return i + (size ${clip == "min" ? "<" : ">"} left ? size : left);
 }
 """);
  p.equal('clamped end', end, 'i+size<n?i+size:n', given: '$inv && !($stop)');
  p.prove(
    'every emitted interval is safe',
    'i<$end && $end<=n && $end<=$_max',
    given: '$inv && !($stop)',
  );
  p.prove(
    'early exit skips no complete window',
    'later+size>n',
    given: '$inv && $stop && later>=i',
  );
  p.prove(
    'VM maximum size regression',
    '$end==2 && !($stop)',
    given: 'i==1 && step==1 && size==$_max && n==2 && isPartial',
  );
  _listWindow(b);
  _queueWindow(b);
  _bufferedWindows(b);
  for (final owner in [transform, 'KtxString']) {
    _windowOperators(b, owner, mapped: false);
    _windowOperators(b, owner, mapped: true);
  }
}

void _windowOperators(Book b, String owner, {required bool mapped}) {
  final list = owner == transform;
  final suffix = mapped ? 'Transform' : '';
  final map = mapped ? '.map(transform)' : '';
  final api = b.rule(
    '$owner.windowed$suffix',
    'result == windows(this, width: _width, stride: _stride, partial: _partial)$map',
    [
      'windowsOf',
      if (list && !mapped) 'asList',
      if (list && mapped) ...['ListWindow.[]', 'bufferedWindows'],
    ],
  );
  const args =
      'size:«size|step»,step:«step|size»,partial:«partialWindows|!partialWindows»,';
  final body = switch ((list, mapped)) {
    (false, false) => '=>windowsOf(length,substring,$args);',
    (true, false) =>
      '{final source=asList(this);return windowsOf(source.length,source.sublist,$args);}',
    (false, true) =>
      '=>windowsOf(length,(start,end)=>transform(substring(«start|0»,end)),$args);',
    (true, true) =>
      '''{final source=this;if(source is List<T>){
      return windowsOf(source.length,(start,end)=>transform(ListWindow(source,«start|0»,end)),$args);}
      return bufferedWindows(source,transform,$args);}''',
  };
  final values = api.read(body);
  if (mapped) {
    final offset = values.removeAt(0);
    api.emit(
      'f(slice($offset,end))',
      'f(slice(i,limit))',
      given: 'start==i && end==limit && 0<=i && i<limit && limit<=n',
    );
  }
  final spec = [
    api.operand('_width'),
    api.operand('_stride'),
    switch (api.operand('_partial')) {
      'partialWindows' => 'isPartial',
      final value => value,
    },
  ];
  for (final target in ['windowsOf', if (mapped && list) 'bufferedWindows']) {
    final [s, d, f] = values.take(3).toList();
    values.removeRange(0, 3);
    api.call(target, [
      s,
      d,
      f.startsWith('!') ? '!isPartial' : 'isPartial',
    ], spec);
  }
  final chunk = b.rule(
    '$owner.chunked$suffix',
    'result == windows(this, width: size, stride: size, partial: true)$map',
    ['$owner.windowed$suffix'],
  );
  final callback = mapped ? 'transform,' : '';
  final [stride, keep] = chunk.read(
    '=>windowed$suffix(size,${callback}step:«size|1»,partialWindows:«true|false»);',
  );
  const base =
      'size>0 && size<=$_max && 0<=i && i<n && n<=$_half && (i==0 || size<n)';
  chunk.prove(
    'touching boundaries',
    'i+$stride==i+size',
    given: '$base && i+size<n',
  );
  chunk.prove('last block', 'i+size==n || $keep', given: '$base && i+size>=n');
}

void _listWindow(Book b) {
  final ctor = b.rule(
    'ListWindow.new',
    'readOnlyRange(_source, _start, end) && length == end - _start',
  );
  final [size, start] = ctor.read(
    'ListWindow ( this . _source , this . _start , int end ) : length = end «-|+» _start , super ( _source . getRange ( «_start|0» , end ) ) ;',
  );
  const bounds = '0<=_start && _start<=end && end<=n';
  ctor.equal('cached length', 'end$size _start', 'end-_start', given: bounds);
  ctor.equal(
    'cast range',
    'slice($start,end)',
    'slice(i,end)',
    given: '$bounds && i==_start',
  );
  for (final field in ['_source', '_start', 'length']) {
    final p = b.rule(
      'ListWindow.$field',
      'identical(result, initial($field))',
      ['ListWindow.new'],
    );
    p.read(
      field == '_source' ? 'final List < T > _source ;' : 'final int $field ;',
    );
    p.equal('immutable field', field, 'original', given: 'original==$field');
  }
  final item = b.rule(
    'ListWindow.[]',
    'result == rangeItem(_source, _start, length, index, invalid: IndexError)',
    ['ListWindow._source', 'ListWindow._start', 'ListWindow.length'],
  );
  final [bound, offset] = item.read('''{
    IndexError.check(index,«length|_source.length»,indexable:this);
    return _source[_start«+|-»index];}''');
  const range = '$bounds && length==end-_start';
  item.equal(
    'valid index',
    '0<=i && i<${bound == 'length' ? 'length' : 'n'}',
    '_start<=_start+i && _start+i<end',
    given: range,
  );
  item.equal(
    'source index',
    'item(_start$offset i)',
    'item(j)',
    given: '$range && j==_start+i && 0<=i && i<length',
  );

  final fold = b.rule(
    'ListWindow.fold',
    'result == foldLeft(this, initialValue, combine)',
    ['ListWindow.[]'],
  );
  final [limit, first, advance] = fold.read('''{
    final items=_source;final end=_start«+|-»length;var value=initialValue;
    for(var i=«_start|0»;i<end;i«++|--»){
      value=combine(value,items[i]);}
    return value;}''');
  // After k calls, i is the source index of the next window element.
  const prefix = '$range && 0<=k && k<=length && i==_start+k';
  fold.equal('first index', first, 'end-length', given: range);
  fold.equal('loop guard', 'i<_start$limit length', 'k<length', given: prefix);
  fold.prove(
    'safe read and progress',
    '0<=i && i<n && i${advance == "++" ? "+" : "-"}1==_start+(k+1)',
    given: '$prefix && k<length',
  );
  fold.fold(
    'initialValue',
    'initialValue',
    'combine(acc,item(i))',
    'combine(prior,item(_start+k))',
    given: '$prefix && k<length && prior==acc',
  );
}

void _queueWindow(Book b) {
  final ctor = b.rule('QueueWindow.new', 'readOnlyView(_buffer)');
  ctor.read('QueueWindow ( this . _buffer ) : super ( _buffer ) ;');
  ctor.equal('read-only view', 'unmodifiable(buffer)', 'unmodifiable(buffer)');
  final field = b.rule(
    'QueueWindow._buffer',
    'identical(result, initial(_buffer))',
    ['QueueWindow.new'],
  );
  field.read('final ListQueue < T > _buffer ;');
  field.equal(
    'immutable field',
    'buffer',
    'original',
    given: 'original==buffer',
  );
  final iterator = b.rule(
    'QueueWindow.iterator',
    'sameOrder(result, _buffer)',
    ['QueueWindow._buffer'],
  );
  final [source] = iterator.read(
    '=>«_buffer|_buffer.toList().reversed».iterator;',
  );
  iterator.equal(
    'queue order',
    source == '_buffer' ? 'item(i)' : 'item(n-1-i)',
    'item(j)',
    given: '0<=i && i<n && j==i',
  );
}

void _bufferedWindows(Book b) {
  final p = b.rule(
    'bufferedWindows',
    'result == windows(source, width: size, stride: step, partial: partial).map(transform)',
    ['checkWindowSize', 'storesRecords', 'push', 'QueueWindow.iterator'],
  );
  final [clip, gap, skip, full, tail] = p.read('''{
    checkWindowSize(size,step);
    final buffer=ListQueue<T>();final window=QueueWindow(buffer);
    final result=<R>[];final inputRecords=storesRecords<T>();final outputRecords=storesRecords<R>();
    int emit(){
      push(result,transform(window),records:outputRecords);
      final drop=«min|max»(step,buffer.length);
      for(var i=0;i<drop;i++){buffer.removeFirst();}
      return step«-|+»drop;}
    var gap=0;for(final element in source){
      if(gap>0){gap«--|++»;continue;}
      if(inputRecords){buffer.addAll([element]);}else{buffer.addLast(element);}
      if(buffer.length«==|!=»size)gap=emit();}
    if(«partial|!partial»){while(buffer.isNotEmpty){emit();}}
    return result;}''');

  // At the next start s, either g input elements still have to be skipped,
  // or the queue holds the contiguous range [s, read) of length k.
  const inv =
      '0<size && 0<step && 0<=k && k<=size && 0<=g && (g==0 || k==0) && s==read-k+g && s>=0 && read>=0';
  final remaining = skip == '--' ? 'g-1' : 'g+1';
  p.prove(
    'skip toward start',
    'read+1+($remaining)==s && ($remaining)>=0',
    given: '$inv && g>0',
  );
  p.equal(
    'append at next index',
    'item(read)',
    'item(s+k)',
    given: '$inv && g==0 && k<size',
  );
  p.equal(
    'emit when full',
    'k+1$full size',
    'read+1==s+size',
    given: '$inv && g==0 && k<size',
  );
  const ready = '$inv && k>0 && (k==size || isPartial)';
  p.emit('f(slice(s,read))', 'f(slice(s,s+k))', given: ready);
  final drop = '(step${clip == "min" ? "<" : ">"}k?step:k)';
  final nextGap = '(step$gap$drop)';
  p.prove(
    'strict progress',
    '0<$drop && $drop<=k && 0<=$nextGap && (k==$drop || $nextGap==0)',
    given: ready,
  );
  p.equal('next start', 'read-(k-$drop)+$nextGap', 's+step', given: ready);
  p.equal(
    'retained suffix',
    'item(s+$drop+i)',
    'item(s+step+i)',
    given: '$ready && 0<=i && i<k-$drop',
  );
  p.equal(
    'drain only partial windows',
    '${tail == "partial" ? "" : "!"}isPartial && k>0',
    'isPartial && s<read',
    given: '$inv && k<size',
  );
}

void _binary(Book b) {
  const search = 'KtxListSearch';
  final p = b.rule(
    '$search._binarySearch',
    'matchOrInsertion(result, this, comparison, fromIndex, toIndex)',
  );
  p.whileLoop([
    'fromIndex <= low && low <= high + 1 && high < (toIndex ?? length)',
    'forall(fromIndex, low, (i) => comparison(this[i]) < _left)',
    'forall(high + 1, toIndex ?? length, (i) => comparison(this[i]) > _right)',
  ], decreases: 'high - low + _bias');
  final ltLimit = p.operand('_left'),
      gtLimit = p.operand('_right'),
      bias = p.operand('_bias');
  final [initial, guard, shift, lt, advance, gt, retreat, offset] = p.read('''{
    var low=fromIndex;var high=RangeError.checkValidRange(fromIndex,toIndex,length)-«1|0»;
    while(low «<=|<» high){
      final middle=(low+high)>>>«1|2»;final result=comparison(this[middle]);
      if(result«<|<=»0){low=middle+«1|0»;}else if(result«>|>=»0){high=middle-«1|0»;}
      else{return middle;}}
    return -(low+«1|0»);}''');
  // For an arbitrary index j, the sign of its comparison is monotone.
  // The range [a,b) is fixed. The invariant excludes both discarded sides.
  const range = '0<=a && a<=b && b<=4611686018427387904';
  const inv = '$range && a<=lo && lo<=hi+1 && hi<b';
  final left = '(j>=lo || v<$ltLimit)';
  final right = '(j<=hi || v>$gtLimit)';
  final entry = '$inv && lo$guard hi';
  final mid = '$entry && mid==(lo+hi)~/${1 << int.parse(shift)}';
  const order = '(j>mid || v<=c) && (j<mid || v>=c)';
  p.prove(
    'initial interval',
    'hi+1==b && lo<=hi+1 && a<=lo && hi<b && hi-lo+$bias>=0',
    given: '$range && lo==a && hi==b-$initial',
  );
  p.prove(
    'initial excluded sets empty',
    'j>=lo && j<=hi',
    given: '$range && lo==a && hi==b-$initial && a<=j && j<b',
  );
  p.prove('safe midpoint', 'lo<=mid && mid<=hi && lo+hi<=$_max', given: mid);
  p.prove(
    'hit',
    'a<=mid && mid<b && c==0',
    given: '$mid && !(c$lt 0) && !(c$gt 0)',
  );
  for (final lower in [true, false]) {
    final branch = lower ? 'c$lt 0' : '!(c$lt 0) && c$gt 0';
    final l = lower ? 'mid+$advance' : 'lo', h = lower ? 'hi' : 'mid-$retreat';
    final pre = '$mid && $branch';
    p.prove(
      'strict shrink ${lower ? "right" : "left"}',
      'a<=$l && $l<=$h+1 && $h<b && ($h)-($l)+$bias>=0 && ($h)-($l)+$bias<hi-lo+$bias',
      given: pre,
    );
    p.prove(
      'preserve exclusions ${lower ? "right" : "left"}',
      '(j>=$l || v<$ltLimit) && (j<=$h || v>$gtLimit)',
      given: '$pre && $order && a<=j && j<b && $left && $right',
    );
  }
  final stop = '$inv && !(lo$guard hi)';
  p.model("""
 /// @requires lo >= 0 && lo <= 4611686018427387904
 /// @ensures result < 0 && -result - 1 == lo
 int encodeMiss(int lo) => -(lo + $offset);
 """);
  p.prove(
    'insertion encoding',
    'lo==hi+1 && -(lo+$offset)<0 && -(-(lo+$offset))-1==lo',
    given: stop,
  );
  p.prove(
    'strict split',
    '(j<lo && v<0) || (j>=lo && v>0)',
    given: '$stop && a<=j && j<b && $left && $right',
  );

  for (final by in [true, false]) {
    final api = b.rule(
      '$search.binarySearch${by ? "By" : ""}',
      'matchOrInsertion(result, this, ${by ? "byKey(selector, key)" : "byValue(comparator, element)"}, fromIndex, toIndex)',
      ['$search._binarySearch', if (by) 'compareValues'],
    );
    final [l, r] = api.read(
      by
          ? '=>_binarySearch((candidate)=>compareValues(«selector(candidate)|key»,«key|selector(candidate)»),fromIndex,toIndex,);'
          : '{if(comparator==null){if(this case final List<Comparable<Object?>> self){return self._binarySearch((candidate)=>candidate.compareTo(element),fromIndex,toIndex,);}}final compare=comparator??(T a,T b)=>(a as Comparable<Object?>).compareTo(b);return _binarySearch((candidate)=>compare(«candidate|element»,«element|candidate»),fromIndex,toIndex,);}',
    );
    api.equal(
      'compare candidate against the target',
      'cmp($l,$r)',
      by ? 'cmp(selector(candidate),key)' : 'cmp(candidate,element)',
    );
    api.prove(
      'validated range',
      '0<=fromIndex && fromIndex<=end && end<=n',
      given: '0<=fromIndex && fromIndex<=n && (hasEnd ? fromIndex<=toIndex && toIndex<=n : true) && end==(hasEnd?toIndex:n)',
    );
  }
}
