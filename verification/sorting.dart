import 'proof.dart';
import 'sequences.dart';
import 'sort/schema.dart';

/// Give every input occurrence a ghost stamp equal to its original position.
/// A sorted run is a permutation of a contiguous input interval ordered by
/// (rank, stamp). Integer ranks suffice for any finite total preorder.
String _le(String x, String y) =>
    '(k($x)<k($y) || (k($x)==k($y) && stamp($x)<=stamp($y)))';
String _min(String x, String y) => '($x<$y?$x:$y)';

void sorting(Book b) {
  final run = b.rule('_runLength', 'powerOfTwo(_runLength) && _runLength > 0');
  final [width] = run.read(runPattern);
  run.prove('initial width', '$width==16 && $width>0');
  final p = b.rule('stableSort', 'stableSortOf(list, old(list), comparator)', [
    '_runLength',
    'storesRecords',
    'copyOf',
    '_indicesOf',
    'elementsAt',
  ]);
  final [cut, inc, shift, doubleBy, stride, bypass, tie, head, tail, rest] = p
      .read(sortPattern);
  p.prove(
    'short list has no inversion',
    '!(0<=i && i<j && j<n)',
    given: 'n>=0 && n<$cut',
  );
  p.prove(
    'lexicographic transitivity',
    _le('x', 'z'),
    given: '${_le("x", "y")} && ${_le("y", "z")}',
  );
  p.prove(
    'ordered occurrences imply stability',
    'k(x)<=k(y) && (k(x)!=k(y) || stamp(x)<=stamp(y))',
    given: _le('x', 'y'),
  );
  _runs(p, width, inc, doubleBy, stride);
  _insertion(p, shift);
  _merge(p, bypass, tie, head, tail, rest);
  _keySort(b);
  _ordered(b);
  _apis(b);
}

void _runs(Proof p, String width, String inc, String doubleBy, String stride) {
  const chunk = '0<=a && a<n && n<=2147483647';
  final end = _min('a+$width', 'n');
  p.prove(
    'insertion runs progress and cover without gaps',
    'a<z && z<=n && z<=a+$width && (z==n || z==a+$width) && a+$inc==a+1 && a+$inc<=z',
    given: '$chunk && z==$end',
  );
  p.prove(
    'insert next or run is complete',
    'i==z || (i<z && i+1<=z && z-(i+1)<z-i)',
    given: '$chunk && z==$end && i>=a+1 && i<=z',
  );
  final half = _min('a+w', 'n'), stop = _min('m+w', 'n');
  p.prove(
    'disjoint adjacent runs become one run of the next width',
    'a<m && m<=z && z<=n && z==${_min("a+$doubleBy*w", "n")} && (z==n || z==a+$stride*w) && a+$stride*w>a',
    given: '$chunk && w>0 && w<n && m==$half && z==$stop',
  );
  p.prove(
    'outer variant, no arithmetic overflow',
    'n-w*$doubleBy<n-w && w*$doubleBy<=4294967294 && a+$stride*w<9223372036854775807',
    given: '$chunk && 0<w && w<n',
  );
  p.prove('one final run', '${_min("w", "n")}==n', given: 'w>=n && n>=0');
}

void _insertion(Proof p, String shift) {
  // [a,i) is sorted. Remove the occurrence x at i. For a hole h,
  // [a,h) is untouched and (h,i] is the old [h,i) shifted right.
  const inv = '0<=a && a<=h && h<=i && i<z';
  const sign = '((cmp<0)==(k(prev)<k(x))) && ((cmp>0)==(k(prev)>k(x)))';
  final moving = 'h>a && cmp$shift 0';
  p.prove('hole starts at the end', '!(h<=j && j<i)', given: '$inv && h==i');
  p.prove(
    'safe shift and strict decrease',
    'a<=h-1 && h-1<i && h-1-a<h-a && k(prev)>k(x)',
    given: '$inv && $sign && $moving',
  );
  p.prove(
    'shifted elements have strictly larger keys',
    'k(old(j))>k(x)',
    given:
        '$inv && $sign && $moving && prev==old(h-1) && h-1<=j && j<i && (j<h || k(old(j))>k(x))',
  );
  p.prove(
    'left of final hole precedes inserted element',
    _le('old(j)', 'x'),
    given:
        '$inv && $sign && !($moving) && a<=j && j<h && k(old(j))<=k(prev) && stamp(old(j))<stamp(x)',
  );
  p.prove(
    'right of hole follows inserted element',
    _le('x', 'old(j)'),
    given: '$inv && h<=j && j<i && k(old(j))>k(x)',
  );
  // The completed insertion is a bijection [a,i] -> [a,i]. Prove
  // both inverses, and that every pair of old occurrences keeps order.
  const from = '(j==h?i:(j<h?j:j-1))';
  const to = '(t==i?h:(t<h?t:t+1))';
  p.prove(
    'read back each output position',
    'a<=t && t<=i && $to==j',
    given: '$inv && a<=j && j<=i && t==$from',
  );
  p.prove(
    'preserve every input occurrence',
    'a<=j && j<=i && $from==t',
    given: '$inv && a<=t && t<=i && j==$to',
  );
  p.prove(
    'untouched ordering',
    '$from<(r<h?r:r-1)',
    given: '$inv && a<=j && j<r && r<=i && j!=h && r!=h',
  );
}

void _merge(
  Proof p,
  String bypass,
  String tie,
  String head,
  String tail,
  String rest,
) {
  const inv =
      '0<=a && a<=left && left<=m && m<=right && right<=z && out==a+(left-a)+(right-m)';
  const live = '$inv && left<m && right<z';
  const sign = '((cmp<0)==(k(l)<k(r))) && ((cmp>0)==(k(l)>k(r)))';
  const ordered = '$sign && stamp(l)<stamp(r)';
  p.prove(
    'base cursors',
    'out==a && a<=m && m<=z',
    given: '$inv && left==a && right==m',
  );
  p.prove(
    'bypassing the merge is legal',
    _le('l', 'r'),
    given: '$ordered && !(cmp$bypass 0)',
  );
  p.prove(
    'bypass preserves cross-run order',
    _le('u', 'v'),
    given:
        '$ordered && !(cmp$bypass 0) && ${_le("u", "l")} && ${_le("r", "v")}',
  );
  // The head of the left run always has a smaller original position.
  // A tie must consume it first. Compare signs, never assume +/-1.
  for (final take in [true, false]) {
    final useLeft = (take ? head : tail) == 'left';
    final branch = take ? 'cmp$tie 0' : '!(cmp$tie 0)';
    final picked = useLeft ? 'l' : 'r', other = useLeft ? 'r' : 'l';
    final left = useLeft ? 'left+1' : 'left',
        right = useLeft ? 'right' : 'right+1';
    final pre = '$live && $ordered && $branch';
    final label = take ? 'then' : 'else';
    p.prove(
      '$label minimum head and stable tie',
      _le(picked, other),
      given: pre,
    );
    p.prove(
      '$label every remaining occurrence follows the chosen one',
      _le(picked, 'v'),
      given: '$pre && (${_le("l", "v")} || ${_le("r", "v")})',
    );
    p.prove(
      '$label next output position and strict progress',
      'a<=out && out<z && $left<=m && $right<=z && out+1==$left+$right-m && (z-out-1)<(z-out)',
      given: pre,
    );
    // Observe any single original position q. Exactly its own read
    // consumes it. No output can be emitted twice or disappear.
    p.equal(
      '$label conservation per occurrence',
      '(q>=left && q<m?1:0)+(q>=right && q<z?1:0)',
      '(q==${useLeft ? "left" : "right"}?1:0)+(q>=$left && q<m?1:0)+(q>=$right && q<z?1:0)',
      given: pre,
    );
  }
  // The two setRange calls either copy one remaining sorted suffix or
  // both unconsumed runs when their boundary was already in order.
  final split = 'out+m-$rest';
  p.prove(
    'copy bounds and exact sizes',
    'a<=out && out<=$split && $split<=z && $split-out==m-left && z-($split)==z-right',
    given: inv,
  );
  p.prove(
    'left tail correspondence',
    'out<=out+q-left && out+q-left<$split && left+(out+q-left-out)==q',
    given: '$inv && left<=q && q<m',
  );
  p.prove(
    'right tail correspondence',
    '$split<=$split+q-right && $split+q-right<z && right+($split+q-right-($split))==q',
    given: '$inv && right<=q && q<z',
  );
  p.prove(
    'one empty remainder on loop exit',
    'out==$split || $split==z',
    given: '$inv && !(left<m && right<z)',
  );
}

String _calls(Proof p) => switch (p.operand('_calls')) {
  'length' || 'list.length' => 'n',
  final constant => constant,
};

void _keySort(Book b) {
  final p = b.rule(
    'stableSortBy',
    'stableSortOf(list, old(list), byKey(selector, descending: descending)) && calls(selector) == _calls',
    [
      'stableSort',
      'compareValues',
      'copyOf',
      '_indicesOf',
      'elementsAt',
      'storesRecords',
    ],
  );
  // The actual short branch determines the count independently of the
  // one-call-per-element specification.
  final [cut, branch, x, y, u, v, idx] = p.read(byPattern);
  final early = branch == 'return;' ? '0' : '(n>0?1:0)';
  p.prove('a short list needs no permutation', 'n<=1', given: '0<=n && n<$cut');
  final expectedCalls = _calls(p);
  p.equal('selector calls', 'n<$cut?$early:n', expectedCalls, given: 'n>=0');
  p.model("""
 /// @requires n >= 0
 /// @ensures result == $expectedCalls
 int selectorCalls(int n) => n < $cut ? $early : n;
 """);
  p.equal(
    'key order',
    'isDesc?cmp($x,$y):cmp($u,$v)',
    'isDesc?cmp(b,a):cmp(a,b)',
  );
  final from = idx == 'index' ? 'i' : 'order(i)';
  p.equal(
    'scatter from original copy',
    'at($from)',
    'at(q)',
    given: 'order(i)==q && 0<=i && i<n && q>=0 && q<n',
  );
  p.prove(
    'stable index permutation',
    'order(i)<order(j)',
    given: 'i<j && rank(order(i))==rank(order(j)) && (rank(order(i))<rank(order(j)) || order(i)<order(j))',
  );
}

void _ordered(Book b) {
  final p = b.rule('isOrdered', 'result == ordered(values, comparator)');
  final [test] = p.read(
    '''{final iterator=values.iterator;if(!iterator.moveNext())return true;var previous=iterator.current;
 while(iterator.moveNext()){final current=iterator.current;if(comparator(previous,current)«>|>=|<»0)return false;previous=current;}return true;}''',
  );
  p.fold(
    'true',
    'true',
    'isOk && !(cmp$test 0)',
    'inversions+(cmp<=0?0:1)==0',
    given: 'inversions>=0 && (isOk==(inversions==0))',
  );
  p.prove(
    'transitive closure',
    'earlier<=current',
    given: 'earlier<=previous && previous<=current',
  );
  const owner = 'KtxIterableSort', other = 'KtxComparableIterable';
  for (final (id, source, dep, reverse) in [
    ('$owner.isSortedWith', 'this,comparator', '', false),
    (
      '$owner.isSortedBy',
      'map(selector),compareValues',
      'compareValues',
      false,
    ),
    (
      '$owner.isSortedByDescending',
      'map(selector),(R? a,R? b)=>compareValues(«b|a»,«a|b»)',
      'compareValues',
      true,
    ),
    (
      '$other.isSorted',
      'this,comparator??naturalOrder()',
      'naturalOrder',
      false,
    ),
    (
      '$other.isSortedDescending',
      'this,(T a,T b)=>«b|a».compareTo(«a|b»)',
      '',
      true,
    ),
  ]) {
    final api = b.rule(
      id,
      'result == ordered(this, ${id.contains("By")
          ? "by: selector"
          : id.endsWith("Descending")
          ? "by: natural"
          : "order: comparator"}, descending: _direction)',
      ['isOrdered', if (dep.isNotEmpty) dep],
    );
    final parts = api.read('=>isOrdered($source);');
    final cmp = reverse ? 'cmp(${parts.join(",")})' : 'cmp(a,b)';
    api.equal(
      'adjacent order',
      '$cmp<=0',
      api.operand('_direction') == 'true' ? 'ra>=rb' : 'ra<=rb',
      given: '((cmp(a,b)>0)==(ra>rb)) && ((cmp(b,a)>0)==(rb>ra))',
    );
  }
}

void _apis(Book b) {
  const owner = 'KtxIterableSort', other = 'KtxComparableIterable';
  for (final inPlace in [true, false]) {
    for (final descending in [true, false]) {
      final api = b.rule(
        '${inPlace ? "KtxListSort.sortBy" : "$owner.sortedBy"}${descending ? "Descending" : ""}',
        'stableSortOf(${inPlace ? "this, old(this)" : "result, this"}, byKey(selector, descending: _direction)) && calls(selector) == _calls',
        ['stableSortBy', if (!inPlace) 'copyOf'],
      );
      final call =
          'stableSortBy(${inPlace ? "this" : "result"},selector${descending ? ",descending:«true|false»" : ""});';
      final flags = api.read(
        inPlace
            ? '=>$call'
            : '{final result=copyOf(this);$call return result;}',
      );
      api.equal(
        'key orientation',
        '${flags.firstOrNull ?? "false"} ? cmp(b,a):cmp(a,b)',
        api.operand('_direction') == 'true' ? 'cmp(b,a)' : 'cmp(a,b)',
      );
      api.equal(
        'number of calls',
        'n<2?(n>0?1:0):n',
        _calls(api),
        given: 'n>=0',
      );
    }
  }
  final inPlace = b.rule(
    'KtxList.sortWith',
    'stableSortOf(this, old(this), comparator)',
    ['stableSort'],
  );
  final [arg] = inPlace.read('=>stableSort(«this|toList()»,comparator);');
  inPlace.equal(
    'mutated target',
    arg == 'this' ? 'receiver' : 'copy',
    'receiver',
    given: 'receiver!=copy',
  );
  final custom = b.rule(
    '$owner.sortedWith',
    'stableSortOf(result, this, comparator) && fresh(result)',
    ['stableSort', 'copyOf'],
  );
  final [dest] = custom.read(
    '{final result=copyOf(this);stableSort(«result|this»,comparator);return result;}',
  );
  custom.equal(
    'target identity',
    dest == 'this' ? 'receiver' : 'result',
    'result',
    given: 'receiver!=result',
  );
  final to = b.rule(
    '$owner.sortTo',
    'stableSortOf(destination, concat(old(destination), this), comparator) && identical(result, destination)',
    ['stableSort'],
  );
  to.read(
    '{destination.addAll(this);stableSort(destination,comparator);return destination;}',
  );
  to.emit('items', 'items', destination: true, spread: true);
  to.prove('destination wins a tie', 'i<m+j', given: '0<=i && i<m && 0<=j');
  for (final (id, body, dep) in [
    (
      '$other.sorted',
      '=>sortedWith(comparator??«naturalOrder|reverseOrder»());',
      '$owner.sortedWith',
    ),
    (
      '$other.sortedDescending',
      '=>sortedWith(«reverseOrder|naturalOrder»());',
      '$owner.sortedWith',
    ),
    (
      'KtxComparableList.sortDescending',
      '=>stableSort(this,«reverseOrder|naturalOrder»());',
      'stableSort',
    ),
  ]) {
    final desc = id.endsWith('Descending');
    final p = b.rule(
      id,
      'stableSortOf(${id.contains("List") ? "this, old(this)" : "result, this"}, ${desc ? "reverseOrder()" : "comparator ?? naturalOrder()"})',
      [dep, desc ? 'reverseOrder' : 'naturalOrder'],
    );
    final [order] = p.read(body);
    p.equal(
      'default ordering',
      order == 'naturalOrder' ? 'cmp(a,b)' : 'cmp(b,a)',
      desc ? 'cmp(b,a)' : 'cmp(a,b)',
    );
  }
}
