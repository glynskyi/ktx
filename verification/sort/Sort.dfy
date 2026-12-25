// KTX stable sorting. Each occurrence is labelled by its original position.
// r[i] is the mathematical rank of occurrence i in the requested preorder.
// Only the sign of a comparison is observed. No machine negation is needed.

function Ids(lo: nat, n: nat): seq<int> {
  seq(n, i => lo + i)
}

function Rank(r: seq<int>, i: int): int {
  if 0 <= i < |r| then r[i] else 0
}

predicate Earlier(r: seq<int>, i: int, j: int) {
  Rank(r,i) < Rank(r,j) || (Rank(r,i) == Rank(r,j) && i < j)
}

predicate Sorted(r: seq<int>, s: seq<int>) {
  forall i,j :: 0 <= i < j < |s| ==> Earlier(r,s[i],s[j])
}

predicate Before(r: seq<int>, a: seq<int>, b: seq<int>) {
  forall i,j :: 0 <= i < |a| && 0 <= j < |b| ==> Earlier(r,a[i],b[j])
}

predicate Run(r: seq<int>, lo: nat, s: seq<int>) {
  lo + |s| <= |r| &&
  multiset(s) == multiset(Ids(lo,|s|)) &&
  Sorted(r,s)
}

lemma Bounds(r: seq<int>, lo: nat, s: seq<int>, i: int)
  requires Run(r,lo,s) && 0 <= i < |s|
  ensures lo <= s[i] < lo+|s| <= |r|
{
  assert s[i] in s;
  assert s[i] in multiset(Ids(lo,|s|));
  assert s[i] in Ids(lo,|s|);
  var j :| 0 <= j < |s| && Ids(lo,|s|)[j] == s[i];
  assert s[i] == lo+j;
}

lemma JoinIds(lo: nat, m: nat, n: nat)
  ensures Ids(lo,m) + Ids(lo+m,n) == Ids(lo,m+n)
{
  var both := Ids(lo,m) + Ids(lo+m,n);
  forall i | 0 <= i < m+n
    ensures both[i] == Ids(lo,m+n)[i]
  {
    if i < m { assert both[i] == Ids(lo,m)[i]; }
    else { assert both[i] == Ids(lo+m,n)[i-m]; }
  }
}

lemma JoinSorted(r: seq<int>, a: seq<int>, b: seq<int>)
  requires Sorted(r,a) && Sorted(r,b) && Before(r,a,b)
  ensures Sorted(r,a+b)
{
  forall i,j | 0 <= i < j < |a+b|
    ensures Earlier(r,(a+b)[i],(a+b)[j])
  {
    if j < |a| { assert Earlier(r,a[i],a[j]); }
    else if i < |a| { assert Earlier(r,a[i],b[j-|a|]); }
    else { assert Earlier(r,b[i-|a|],b[j-|a|]); }
  }
}

lemma Split(r: seq<int>, s: seq<int>, at: nat)
  requires Sorted(r,s) && at <= |s|
  ensures Sorted(r,s[..at]) && Sorted(r,s[at..]) && Before(r,s[..at],s[at..])
{
  forall i,j | 0 <= i < j < |s|-at
    ensures Earlier(r,s[at..][i],s[at..][j])
  { assert Earlier(r,s[at+i],s[at+j]); }
  forall i,j | 0 <= i < at && 0 <= j < |s|-at
    ensures Earlier(r,s[..at][i],s[at..][j])
  { assert Earlier(r,s[i],s[at+j]); }
}

// This is the only comparison primitive in the two sorting loops.
function Compare(r: seq<int>, i: int, j: int): int
  requires 0 <= i < |r| && 0 <= j < |r|
{
  if r[i] < r[j] then -1 else if r[i] > r[j] then 1 else 0
}

lemma Filled(r: seq<int>, base: nat, s: seq<int>, x: int, h: nat)
  requires Run(r,base,s) && x == base + |s| && x < |r|
  requires h <= |s|
  requires h > 0 ==> Rank(r,s[h-1]) <= Rank(r,x)
  requires forall i :: h <= i < |s| ==> Rank(r,s[i]) > Rank(r,x)
  ensures Run(r,base,s[..h]+[x]+s[h..])
{
  var a,b := s[..h],s[h..];
  Split(r,s,h);
  forall i | 0 <= i < h
    ensures Earlier(r,a[i],x)
  {
    Bounds(r,base,s,i);
    if i < h-1 { assert Earlier(r,s[i],s[h-1]); }
  }
  assert Before(r,a,[x]);
  JoinSorted(r,a,[x]);
  forall i,j | 0 <= i < |a|+1 && 0 <= j < |b|
    ensures Earlier(r,(a+[x])[i],b[j])
  {
    if i == h { assert Rank(r,s[h+j]) > Rank(r,x); }
    else { assert Earlier(r,a[i],b[j]); }
  }
  JoinSorted(r,a+[x],b);
  assert s == a+b;
  assert Ids(x,1) == [x];
  JoinIds(base,|s|,1);
  assert multiset(a+[x]+b) == multiset(s)+multiset([x]);
}

function Put(s: seq<int>, i: nat, x: int): seq<int>
  requires i < |s|
  ensures |Put(s,i,x)| == |s|
  ensures Put(s,i,x)[..i] == s[..i]
  ensures Put(s,i,x)[i+1..] == s[i+1..]
  ensures Put(s,i,x)[i..] == [x]+s[i+1..]
  ensures Put(s,i,x)[..i+1] == s[..i]+[x]
  ensures Put(s,i,x) == s[..i]+[x]+s[i+1..]
{
  s[i:=x]
}

// The only allowed tie behaviour follows from the strict order on input
// occurrences. These contracts are proved independently of any loop state.
function Shifts(c: int): bool
  ensures Shifts(c) ==> c > 0
  ensures !Shifts(c) ==> c <= 0
{
  c > 0 // dart:shiftPolicy
}

function LeftFirst(c: int): bool
  ensures LeftFirst(c) ==> c <= 0
  ensures !LeftFirst(c) ==> c > 0
{
  c <= 0 // dart:mergePolicy
}

// Local coordinates on the current insertion run. The untouched suffix
// is framed by InsertionRun. The old hole is deliberately unconstrained.
method {:isolate_assertions} Insert(r: seq<int>, base: nat, initial: seq<int>, next: nat) returns (source: seq<int>)
  requires |initial| == next+1 && Run(r,base,initial[..next])
  requires initial[next] == base+next < |r|
  ensures |source| == |initial| && Run(r,base,source)
{
  source := initial;
  var element := source[next]; // dart:element
  var hole := next; // dart:hole
  ghost var prior := initial[..next];
  if hole > 0 { Bounds(r,base,prior,hole-1); assert source[hole-1] == prior[hole-1]; }
  while hole > 0 && Shifts(Compare(r,source[hole-1],element)) // dart:shift
    invariant 0 <= hole <= next && |source| == next+1
    invariant source[..hole] == prior[..hole]
    invariant source[hole+1..] == prior[hole..]
    invariant forall i :: hole <= i < next ==> Rank(r,prior[i]) > Rank(r,element)
    invariant 0 < hole ==> 0 <= source[hole-1] < |r|
    decreases hole
  {
    assert source[hole-1] == prior[hole-1];
    source := Put(source,hole,source[hole-1]); // dart:move
    assert source[hole..] == [prior[hole-1]] + prior[hole..] == prior[hole-1..];
    hole := hole-1; // dart:holeBack
    if hole > 0 { Bounds(r,base,prior,hole-1); }
  }
  if hole > 0 { assert prior[hole-1] == source[hole-1]; }
  source := Put(source,hole,element); // dart:fill
  assert source == prior[..hole]+[element]+prior[hole..];
  Filled(r,base,prior,element,hole);
}

method InsertionRun(r: seq<int>, base: nat, initial: seq<int>) returns (source: seq<int>)
  requires 0 < |initial| && base + |initial| <= |r|
  requires initial == Ids(base,|initial|)
  ensures |source| == |initial| && Run(r,base,source)
{
  source := initial;
  var next := 1; // dart:first
  assert initial[..1] == Ids(base,1);
  while next < |source| // dart:more
    invariant 1 <= next <= |source| == |initial|
    invariant Run(r,base,source[..next])
    invariant source[next..] == initial[next..]
    decreases |source|-next
  {
    assert source[next] == initial[next] == base+next;
    assert source[..next+1][..next] == source[..next];
    var updated := Insert(r,base,source[..next+1],next);
    source := updated + source[next+1..];
    next := next+1; // dart:advance
    assert source[..next] == updated;
  }
  assert source[..next] == source;
}

// At a merge frontier every written item precedes both unread tails.
// The equation tracks original occurrences, including duplicate keys.
predicate Frontier(r: seq<int>, written: seq<int>, x: seq<int>, y: seq<int>, all: seq<int>) {
  Sorted(r,written) && Sorted(r,x) && Sorted(r,y) &&
  Before(r,written,x) && Before(r,written,y) &&
  multiset(written)+multiset(x)+multiset(y) == multiset(all)
}

lemma Take(r: seq<int>, d: seq<int>, x: seq<int>, y: seq<int>, all: seq<int>)
  requires Frontier(r,d,x,y,all) && |x| > 0 && |y| > 0
  requires Earlier(r,x[0],y[0])
  ensures Frontier(r,d+[x[0]],x[1..],y,all)
{
  assert x == [x[0]] + x[1..];
  Split(r,x,1);
  forall i | 0 <= i < |d|
    ensures Earlier(r,d[i],x[0])
  { }
  assert Before(r,d,[x[0]]);
  JoinSorted(r,d,[x[0]]);
  var w := d+[x[0]];
  forall i,j | 0 <= i < |w| && 0 <= j < |y|
    ensures Earlier(r,w[i],y[j])
  {
    if i == |d| {
      if j > 0 { assert Earlier(r,y[0],y[j]); }
    } else { assert Earlier(r,d[i],y[j]); }
  }
  forall i,j | 0 <= i < |w| && 0 <= j < |x|-1
    ensures Earlier(r,w[i],x[1..][j])
  {
    if i == |d| { assert Earlier(r,x[0],x[j+1]); }
    else { assert Earlier(r,d[i],x[j+1]); }
  }
}

lemma Boundary(r: seq<int>, x: seq<int>, y: seq<int>)
  requires Sorted(r,x) && Sorted(r,y) && |x| > 0
  requires |y| > 0 ==> Earlier(r,x[|x|-1],y[0])
  ensures Before(r,x,y)
{
  forall i,j | 0 <= i < |x| && 0 <= j < |y|
    ensures Earlier(r,x[i],y[j])
  {
    if i < |x|-1 { assert Earlier(r,x[i],x[|x|-1]); }
    if j > 0 { assert Earlier(r,y[0],y[j]); }
  }
}

lemma Finish(r: seq<int>, d: seq<int>, x: seq<int>, y: seq<int>, all: seq<int>)
  requires Frontier(r,d,x,y,all) && Before(r,x,y)
  ensures Sorted(r,d+x+y) && multiset(d+x+y) == multiset(all)
{
  JoinSorted(r,d,x);
  forall i,j | 0 <= i < |d+x| && 0 <= j < |y|
    ensures Earlier(r,(d+x)[i],y[j])
  {
    if i < |d| { assert Earlier(r,d[i],y[j]); }
    else { assert Earlier(r,x[i-|d|],y[j]); }
  }
  JoinSorted(r,d+x,y);
}

// The two different buffers are snapshots. This is List.setRange with
// a start, an exclusive end and a skip count, including zero-length copies.
function Copy(dst: seq<int>, begin: nat, end: nat, src: seq<int>, skip: nat): seq<int>
  requires begin <= end <= |dst| && skip + (end-begin) <= |src|
  ensures |Copy(dst,begin,end,src,skip)| == |dst|
  ensures Copy(dst,begin,end,src,skip)[..end] == dst[..begin]+src[skip..skip+(end-begin)]
{
  dst[..begin] + src[skip..skip+(end-begin)] + dst[end..]
}

lemma CrossBounds(r: seq<int>, base: nat, s: seq<int>, m: nat, l: nat, k: nat)
  requires l < m <= k < |s|
  requires Run(r,base,s[..m]) && Run(r,base+m,s[m..])
  ensures 0 <= s[l] < base+m <= s[k] < |r|
{
  Bounds(r,base,s[..m],l);
  Bounds(r,base+m,s[m..],k-m);
  assert s[m..][k-m] == s[k];
}

lemma JoinBags(r: seq<int>, base: nat, s: seq<int>, middle: nat)
  requires middle <= |s|
  requires Run(r,base,s[..middle]) && Run(r,base+middle,s[middle..])
  ensures multiset(s) == multiset(Ids(base,|s|))
{
  JoinIds(base,middle,|s|-middle);
  assert s == s[..middle]+s[middle..];
  assert multiset(s) == multiset(s[..middle])+multiset(s[middle..]);
}

// One pair in local coordinates. scratch is arbitrary, so an unwritten
// destination position could contain any value.
method {:isolate_assertions} Merge(r: seq<int>, base: nat, source: seq<int>, scratch: seq<int>, middle: nat)
    returns (target: seq<int>)
  requires 0 < middle <= |source| == |scratch|
  requires Run(r,base,source[..middle]) && Run(r,base+middle,source[middle..])
  ensures |target| == |source| && Run(r,base,target)
{
  target := scratch;
  var end := |source|;
  var left, right, next := 0, middle, 0; // dart:cursors
  assert source == source[..middle]+source[middle..];
  if middle < end { CrossBounds(r,base,source,middle,middle-1,middle); }
  if middle < end && Compare(r,source[middle-1],source[middle]) > 0 { // dart:boundary
    while left < middle && right < end // dart:live
      invariant 0 <= left <= middle <= right <= end == |target|
      invariant 0 <= next == left+(right-middle) <= end
      invariant Frontier(r,target[..next],source[left..middle],source[right..],source)
      decreases end-next
    {
      CrossBounds(r,base,source,middle,left,right);
      ghost var d,x,y := target[..next],source[left..middle],source[right..];
      assert x[0] == source[left] && y[0] == source[right];
      if LeftFirst(Compare(r,source[left],source[right])) { // dart:choose
        Take(r,d,x,y,source);
        target := Put(target,next,source[left]); // dart:firstWrite
        left := left+1; // dart:firstStep
        assert source[left..middle] == x[1..];
        assert target[..next+1] == d+[x[0]];
      } else {
        Take(r,d,y,x,source);
        target := Put(target,next,source[right]); // dart:secondWrite
        right := right+1; // dart:secondStep
        assert source[right..] == y[1..];
        assert target[..next+1] == d+[y[0]];
      }
      next := next+1; // dart:written
    }
    assert Before(r,source[left..middle],source[right..]);
  } else {
    assert source[..middle][middle-1] == source[middle-1];
    if middle < end { assert source[middle..][0] == source[middle]; }
    Boundary(r,source[..middle],source[middle..]);
  }
  ghost var prefix := target[..next];
  Finish(r,prefix,source[left..middle],source[right..],source);
  // Dart evaluates argument 1 before the assignment in argument 2.
  var begin := next; // dart:begin
  next := next+(middle-left); // dart:split
  target := Copy(target,begin,next,source,left); // dart:copyLeft
  assert target[..next] == prefix+source[left..middle];
  target := Copy(target,next,end,source,right); // dart:copyRight
  assert target == target[..end] == prefix+source[left..middle]+source[right..];
  JoinBags(r,base,source,middle);
}

// Prefixes contain only complete runs while more work remains. The final
// run may be shorter. Its empty neighbour is a valid merge input.
function Min(a: nat, b: nat): nat { if a < b then a else b }

opaque predicate Blocks(r: seq<int>, lo: nat, s: seq<int>, width: nat, full: bool)
  requires 0 < width
  decreases |s|
{
  |s| == 0 ||
    (var m := Min(width,|s|);
     (!full || m == width) &&
     Run(r,lo,s[..m]) && Blocks(r,lo+m,s[m..],width,full))
}

lemma EmptyBlocks(r: seq<int>, w:nat)
  requires 0 < w
  ensures Blocks(r,0,[],w,true) && Blocks(r,0,[],w,false)
{
  reveal Blocks();
}

lemma Extend(r: seq<int>, lo: nat, p: seq<int>, tail: seq<int>, w: nat)
  requires w > 0 && Blocks(r,lo,p,w,true)
  requires 0 < |tail| <= w && Run(r,lo+|p|,tail)
  ensures Blocks(r,lo,p+tail,w,false)
  ensures |tail| == w ==> Blocks(r,lo,p+tail,w,true)
  decreases |p|
{
  reveal Blocks();
  if |p| == 0 {
    assert p+tail == tail;
    assert tail[..|tail|] == tail;
    assert tail[|tail|..] == [];
  } else {
    assert w <= |p|;
    Extend(r,lo+w,p[w..],tail,w);
    assert (p+tail)[..w] == p[..w];
    assert (p+tail)[w..] == p[w..]+tail;
  }
}

lemma Pair(r: seq<int>, lo: nat, s: seq<int>, w: nat, m: nat, z: nat)
  requires w > 0 && 0 < |s| && Blocks(r,lo,s,w,false)
  requires m == Min(w,|s|) && z == Min(m+w,|s|)
  ensures Run(r,lo,s[..z][..m]) && Run(r,lo+m,s[..z][m..])
  ensures Blocks(r,lo+z,s[z..],w,false)
{
  reveal Blocks();
  assert s[..z][..m] == s[..m];
  assert s[..z][m..] == s[m..][..z-m];
  assert s[z..] == s[m..][z-m..];
  assert z-m == Min(w,|s[m..]|);
  if |s[m..]| == 0 {
    assert s[..z][m..] == Ids(lo+m,0) == [];
    assert Run(r,lo+m,[]);
  }
}

lemma Single(r: seq<int>, source: seq<int>, width: nat)
  requires 0 < width && |source| <= width && |source| == |r|
  requires Blocks(r,0,source,width,false)
  ensures Run(r,0,source)
{
  reveal Blocks();
  if |source| == 0 { assert source == Ids(0,0); }
  else { assert source[..Min(width,|source|)] == source; }
}

// The proof over mathematical indices has no length cap. The extra range
// checks give sufficient conditions for each native Dart index update.
predicate Fits(n: nat, index: int) {
  0 <= index && (n <= 3074457345618258602 ==> index <= 9223372036854775807)
}

const RunLength: nat := 16 // dart:run

method Seed(r: seq<int>, initial: seq<int>) returns (source: seq<int>)
  requires initial == Ids(0,|r|)
  ensures |source| == |r| && Blocks(r,0,source,RunLength,false)
{
  var length := |r|;
  source := initial;
  EmptyBlocks(r,RunLength);
  var start := 0; // dart:startSeed
  assert source[..0] == [];
  while start < length // dart:seedLoop
    invariant 0 <= start && |source| == length
    invariant start <= length ==> Blocks(r,0,source[..start],RunLength,true)
    invariant Blocks(r,0,source[..Min(start,length)],RunLength,false)
    invariant start <= length ==> source[start..] == initial[start..]
    decreases length-start
  {
    assert Fits(length,start+RunLength);
    var end := Min(start+RunLength,length); // dart:seedEnd
    ghost var p := source[..start];
    assert source[start..end] == initial[start..end];
    JoinIds(0,start,end-start);
    JoinIds(0,end,length-end);
    assert initial[..end] == Ids(0,end);
    assert initial[start..end] == Ids(start,end-start);
    var run := InsertionRun(r,start,source[start..end]);
    Extend(r,0,p,run,RunLength);
    // Restrict the unchanged suffix from start to the end of this run.
    assert source[end..] == initial[end..] by {
      assert source[start..] == initial[start..];
      assert source[end..] == source[start..][end-start..];
      assert initial[end..] == initial[start..][end-start..];
    }
    source := source[..start]+run+source[end..];
    assert source[..end] == p+run;
    assert source[end..] == initial[end..];
    start := start+RunLength; // dart:nextSeed
  }
  assert source[..Min(start,length)] == source;
}

lemma Window(r: seq<int>, s: seq<int>, a: nat, m: nat, z: nat, w: nat)
  requires 0 < w && a < |s| && m == Min(a+w,|s|) && z == Min(m+w,|s|)
  requires Blocks(r,a,s[a..],w,false)
  ensures Run(r,a,s[a..z][..m-a]) && Run(r,m,s[a..z][m-a..])
  ensures Blocks(r,z,s[z..],w,false)
{
  assert s[a..z] == s[a..][..z-a];
  assert s[z..] == s[a..][z-a..];
  Pair(r,a,s[a..],w,m-a,z-a);
  assert a+(m-a) == m && a+(z-a) == z;
}

method MergePass(r: seq<int>, source: seq<int>, scratch: seq<int>, width: nat)
    returns (target: seq<int>)
  requires 0 < width < |r| == |source| == |scratch|
  requires Blocks(r,0,source,width,false)
  ensures |target| == |source| && Blocks(r,0,target,2*width,false)
{
  var length := |r|;
  target := scratch;
  var start := 0; // dart:startPass
  EmptyBlocks(r,2*width);
  assert target[..0] == [];
  assert source[0..] == source;
  while start < length // dart:passLoop
    invariant 0 <= start && |target| == length
    invariant start <= length ==> Blocks(r,start,source[start..],width,false)
    invariant start <= length ==> Blocks(r,0,target[..start],2*width,true)
    invariant Blocks(r,0,target[..Min(start,length)],2*width,false)
    decreases length-start
  {
    assert Fits(length,start+width) && Fits(length,start+2*width);
    var middle := Min(start+width,length); // dart:middle
    assert Fits(length,middle+width);
    var end := Min(middle+width,length); // dart:passEnd
    assert end == Min(start+2*width,length);
    ghost var p := target[..start];
    Window(r,source,start,middle,end,width);
    assert Run(r,middle,source[start..end][middle-start..]);
    assert start+(middle-start) == middle;
    var segment := source[start..end];
    var dest := target[start..end];
    var cut := middle-start;
    assert 0 < cut <= |segment| == |dest|;
    assert Run(r,start,segment[..cut]);
    assert Run(r,start+cut,segment[cut..]);
    var merged := Merge(r,start,segment,dest,cut);
    Extend(r,0,p,merged,2*width);
    target := target[..start]+merged+target[end..];
    assert target[..end] == p+merged;
    if start+2*width <= length { assert start+2*width == end; }
    start := start+2*width; // dart:stride
    if start <= length {
      assert start == end;
      assert Blocks(r,end,source[end..],width,false);
    }
  }
  assert target[..Min(start,length)] == target;
}

method StableSort(r: seq<int>, initial: seq<int>) returns (list: seq<int>)
  requires initial == Ids(0,|r|)
  ensures |list| == |r| && Run(r,0,list)
{
  list := initial;
  var length := |list|; // dart:size
  if length < 2 { return; } // dart:cut
  var source := list; // dart:snapshot
  source := Seed(r,source);
  if length > RunLength { // dart:needsMerge
    var target := source; // dart:allocate
    var width := RunLength; // dart:width
    while width < length // dart:doubler
      invariant 0 < width && |target| == |source| == length
      invariant Blocks(r,0,source,width,false)
      decreases length-width
    {
      target := MergePass(r,source,target,width);
      var merged := target; // dart:swap1
      target := source; // dart:swap2
      source := merged; // dart:swap3
      assert Fits(length,2*width);
      width := width*2; // dart:grow
    }
    Single(r,source,width);
  } else {
    Single(r,source,RunLength);
  }
  list := source; // dart:commit
}

// Transfer a permutation of positions to arbitrary payloads. An arbitrary
// total v simply describes the input at its finite set of positions.
function Project<T>(s: seq<int>, v: int -> T): seq<T> {
  seq(|s|, i requires 0 <= i < |s| => v(s[i]))
}

lemma Concat<T>(a: seq<int>, b: seq<int>, v: int -> T)
  ensures Project(a+b,v) == Project(a,v)+Project(b,v)
{
  forall i | 0 <= i < |a|+|b|
    ensures Project(a+b,v)[i] == (Project(a,v)+Project(b,v))[i]
  {
    if i < |a| { assert (a+b)[i] == a[i]; }
    else { assert (a+b)[i] == b[i-|a|]; }
  }
}

lemma Preserve<T>(a: seq<int>, b: seq<int>, v: int -> T)
  requires multiset(a) == multiset(b)
  ensures multiset(Project(a,v)) == multiset(Project(b,v))
  decreases |a|
{
  if |a| == 0 { assert |b| == 0; }
  else {
    var x := a[0];
    assert x in multiset(b);
    assert x in b;
    var k :| 0 <= k < |b| && b[k] == x;
    var left,right := b[..k],b[k+1..];
    assert b == left+[x]+right && a == [x]+a[1..];
    var head := multiset([x]);
    assert multiset(a) == head+multiset(a[1..]);
    assert multiset(b) == multiset(left)+head+multiset(right);
    assert multiset(b) == head+multiset(left+right);
    forall i: int
      ensures multiset(a[1..])[i] == multiset(left+right)[i]
    {
      assert multiset(a)[i] == head[i]+multiset(a[1..])[i];
      assert multiset(b)[i] == head[i]+multiset(left+right)[i];
    }
    assert multiset(a[1..]) == multiset(left+right);
    Preserve(a[1..],left+right,v);
    Concat([x],a[1..],v);
    Concat(left,[x],v);
    Concat(left+[x],right,v);
    Concat(left,right,v);
  }
}

// Postcondition stated without the loop invariants. Strictly increasing
// original positions on a tie also distinguish equal or identical objects.
predicate Stable(r: seq<int>, order: seq<int>) {
  |order| == |r| &&
  multiset(order) == multiset(Ids(0,|r|)) &&
  (forall i :: 0 <= i < |r| ==> 0 <= order[i] < |r|) &&
  (forall i,j :: 0 <= i < j < |r| ==>
    r[order[i]] <= r[order[j]] &&
    (r[order[i]] == r[order[j]] ==> order[i] < order[j]))
}

lemma Conclude(r: seq<int>, order: seq<int>)
  requires |order| == |r| && Run(r,0,order)
  ensures Stable(r,order)
{
  forall i | 0 <= i < |order|
    ensures 0 <= order[i] < |r|
  { Bounds(r,0,order,i); }
  forall i,j | 0 <= i < j < |r|
    ensures r[order[i]] <= r[order[j]] && (r[order[i]] == r[order[j]] ==> order[i] < order[j])
  { assert Earlier(r,order[i],order[j]); }
}

// Both the record path and List.generate gather from the unmodified snapshot.
// Sorting record payloads uses StableSort<int> on the identity permutation.
method Gather<T>(r: seq<int>, v: int -> T, source: seq<T>, indices: seq<int>) returns (items: seq<T>)
  requires source == Project(Ids(0,|r|),v)
  requires Stable(r,indices)
  ensures items == Project(indices,v)
{
  items := seq(|indices|, index requires 0 <= index < |indices| => source[indices[index]]); // dart:gather
  forall i | 0 <= i < |indices|
    ensures items[i] == v(indices[i])
  {
    assert 0 <= indices[i] < |r|;
    assert Ids(0,|r|)[indices[i]] == indices[i];
  }
  assert items == Project(indices,v);
}

method SortWith<T>(r: seq<int>, v: int -> T)
    returns (list: seq<T>, order: seq<int>)
  ensures Stable(r,order) && list == Project(order,v)
  ensures multiset(list) == multiset(Project(Ids(0,|r|),v))
{
  var initial := Ids(0,|r|);
  order := StableSort(r,initial);
  Conclude(r,order);
  list := Gather(r,v,Project(initial,v),order);
  Preserve(order,initial,v);
}

// Keys represent the observed results of one traversal. A finite total
// preorder admits natural-number ranks. Null precedes every non-null rank.
datatype Key = Missing | Present(value: nat)

function Ord(k: Key): int {
  if k.Missing? then 0 else k.value+1
}

function CompareValues(a: Key, b: Key): int {
  if a.Missing? then (if b.Missing? then 0 else -1)
  else if b.Missing? then 1
  else if a.value < b.value then -1 else if a.value > b.value then 1 else 0
}

function Ranks(keys: seq<Key>, descending: bool): seq<int> {
  seq(|keys|, i requires 0 <= i < |keys| => if descending then -Ord(keys[i]) else Ord(keys[i]))
}

function KeyCompare(keys: seq<Key>, descending: bool, a: nat, b: nat): int
  requires a < |keys| && b < |keys|
{
  if descending then CompareValues(keys[b],keys[a]) else CompareValues(keys[a],keys[b]) // dart:comparator
}

lemma Orientation(keys: seq<Key>, descending: bool, a: nat, b: nat)
  requires a < |keys| && b < |keys|
  ensures Compare(Ranks(keys,descending),a,b) == KeyCompare(keys,descending,a,b)
  ensures KeyCompare(keys,descending,a,b) == 0 <==> keys[a] == keys[b]
  ensures KeyCompare(keys,descending,a,b) <= 0 <==>
    (if descending then Ord(keys[a]) >= Ord(keys[b]) else Ord(keys[a]) <= Ord(keys[b]))
{
  if keys[a].Missing? || keys[b].Missing? { }
}

predicate ByKeys(keys: seq<Key>, descending: bool, order: seq<int>) {
  Stable(Ranks(keys,descending),order) &&
  (forall i,j :: 0 <= i < j < |order| ==>
     KeyCompare(keys,descending,order[i],order[j]) <= 0 &&
     (keys[order[i]] == keys[order[j]] ==> order[i] < order[j]))
}

lemma Transfer(keys: seq<Key>, descending: bool, order: seq<int>)
  requires Stable(Ranks(keys,descending),order)
  ensures ByKeys(keys,descending,order)
{
  var r := Ranks(keys,descending);
  forall i,j | 0 <= i < j < |order|
    ensures KeyCompare(keys,descending,order[i],order[j]) <= 0
    ensures keys[order[i]] == keys[order[j]] ==> order[i] < order[j]
  {
    Orientation(keys,descending,order[i],order[j]);
    assert r[order[i]] <= r[order[j]];
    assert r[order[i]] == r[order[j]] ==> order[i] < order[j];
  }
}

method StableSortBy<T>(v: int -> T, selected: seq<Key>, descending: bool, records: bool)
    returns (list: seq<T>, order: seq<int>, trace: seq<int>)
  ensures trace == Ids(0,|selected|)
  ensures ByKeys(selected,descending,order)
  ensures list == Project(order,v) && |list| == |selected|
  ensures multiset(list) == multiset(Project(Ids(0,|selected|),v))
{
  var n := |selected|;
  var initial := Ids(0,n);
  list := Project(initial,v);
  order := initial;
  trace := [];
  if |list| < 2 { // dart:keyCut
    if |list| > 0 { trace := trace+[initial[0]]; } // dart:singleton
    assert initial == trace;
    assert Run(Ranks(selected,descending),0,initial);
    Conclude(Ranks(selected,descending),initial);
    Transfer(selected,descending,initial);
    return;
  }
  var elements := list; // dart:elements
  var keys: seq<Key> := [];
  var i := 0;
  while i < |elements|
    invariant 0 <= i <= n
    invariant keys == selected[..i] && trace == initial[..i]
    decreases n-i
  {
    assert elements[i] == v(initial[i]);
    keys := keys+[selected[i]];
    trace := trace+[initial[i]];
    i := i+1;
    assert selected[..i] == selected[..i-1]+[selected[i-1]];
    assert initial[..i] == initial[..i-1]+[initial[i-1]];
  }
  assert keys == selected && trace == initial;
  order := Ids(0,|elements|); // dart:identity
  var r := Ranks(keys,descending);
  forall a,b | 0 <= a < n && 0 <= b < n
    ensures Compare(r,a,b) == KeyCompare(keys,descending,a,b)
  { Orientation(keys,descending,a,b); }
  order := StableSort(r,order);
  Conclude(r,order);
  Transfer(keys,descending,order);
  if records {
    list := Gather(r,v,elements,order);
    Preserve(order,initial,v);
    return;
  }
  var index := 0; // dart:scatterStart
  while index < |order| // dart:scatterLoop
    invariant 0 <= index <= n && |list| == n
    invariant forall j :: 0 <= j < index ==> list[j] == v(order[j])
    decreases n-index
  {
    assert 0 <= order[index] < n;
    assert initial[order[index]] == order[index];
    list := list[index := elements[order[index]]]; // dart:scatter
    index := index+1; // dart:scatterStep
  }
  assert list == Project(order,v);
  Preserve(order,initial,v);
}

// Finite total preorders. The comparator need only agree on sign. It may
// assign zero to different values and return magnitudes other than one.
type Cmp = (int,int) -> int

ghost predicate Lawful(n: nat, c: Cmp) {
  (forall i,j :: 0 <= i < n && 0 <= j < n ==>
    (c(i,j) < 0 <==> c(j,i) > 0)) &&
  (forall i,j,k :: (0 <= i < n && 0 <= j < n && 0 <= k < n &&
    c(i,j) <= 0 && c(j,k) <= 0) ==> c(i,k) <= 0)
}

function Below(n: nat, c: Cmp, i: int): set<int> {
  set k: int | 0 <= k < n && c(k,i) < 0
}

function Classes(n: nat, c: Cmp): seq<int> {
  seq(n,i => |Below(n,c,i)|)
}

lemma Monotone(n: nat, c: Cmp, i: int, j: int)
  requires Lawful(n,c) && 0 <= i < n && 0 <= j < n && c(i,j) <= 0
  ensures Below(n,c,i) <= Below(n,c,j)
  ensures c(i,j) < 0 ==> Below(n,c,i) < Below(n,c,j)
{
  forall k | k in Below(n,c,i)
    ensures k in Below(n,c,j)
  {
    assert c(i,k) > 0;
    assert c(k,j) <= 0;
    if c(k,j) >= 0 {
      assert c(j,k) <= 0;
      assert c(i,k) <= 0;
    }
  }
  if c(i,j) < 0 {
    assert c(i,i) == 0;
    assert i in Below(n,c,j) && i !in Below(n,c,i);
  }
}

lemma Smaller(a: set<int>, b: set<int>)
  requires a < b
  ensures |a| < |b|
{
  var d := b-a;
  assert d != {} && d !! a && d+a == b;
  assert |a|+|d| == |b|;
}

lemma Represent(n: nat, c: Cmp, i: int, j: int)
  requires Lawful(n,c) && 0 <= i < n && 0 <= j < n
  ensures Classes(n,c)[i] < Classes(n,c)[j] <==> c(i,j) < 0
  ensures Classes(n,c)[i] == Classes(n,c)[j] <==> c(i,j) == 0
  ensures Classes(n,c)[i] > Classes(n,c)[j] <==> c(i,j) > 0
{
  var a,b := Below(n,c,i),Below(n,c,j);
  assert Classes(n,c)[i] == |a| && Classes(n,c)[j] == |b|;
  if c(i,j) < 0 {
    Monotone(n,c,i,j);
    Smaller(a,b);
  } else if c(i,j) > 0 {
    assert c(j,i) < 0;
    Monotone(n,c,j,i);
    Smaller(b,a);
  } else {
    assert c(j,i) == 0;
    Monotone(n,c,i,j);
    Monotone(n,c,j,i);
    assert a == b;
  }
}

function Direction(r: seq<int>, descending: bool): seq<int> {
  seq(|r|, i requires 0 <= i < |r| => if descending then -r[i] else r[i])
}

function Actual(c: Cmp, descending: bool, a: int, b: int): int {
  if descending then c(b,a) else c(a,b)
}

lemma SameBranch(n: nat, c: Cmp, desc: bool, i: int, j: int)
  requires Lawful(n,c) && 0 <= i < n && 0 <= j < n
  ensures (Compare(Direction(Classes(n,c),desc),i,j) > 0 <==> Actual(c,desc,i,j) > 0)
  ensures (Compare(Direction(Classes(n,c),desc),i,j) == 0 <==> Actual(c,desc,i,j) == 0)
{
  Represent(n,c,i,j);
  Represent(n,c,j,i);
}

method SortUnder<T>(v: int -> T, n: nat, c: Cmp, desc: bool)
    returns (list: seq<T>, order: seq<int>)
  requires Lawful(n,c)
  ensures |list| == |order| == n && list == Project(order,v)
  ensures multiset(list) == multiset(Project(Ids(0,n),v))
  ensures multiset(order) == multiset(Ids(0,n))
  ensures forall i :: 0 <= i < n ==> 0 <= order[i] < n
  ensures forall i,j :: 0 <= i < j < n ==>
    Actual(c,desc,order[i],order[j]) <= 0 &&
    (Actual(c,desc,order[i],order[j]) == 0 ==> order[i] < order[j])
{
  var r := Direction(Classes(n,c),desc);
  forall i,j | 0 <= i < n && 0 <= j < n
    ensures Compare(r,i,j) > 0 <==> Actual(c,desc,i,j) > 0
  { SameBranch(n,c,desc,i,j); }
  list,order := SortWith(r,v);
  forall i,j | 0 <= i < j < n
    ensures Actual(c,desc,order[i],order[j]) <= 0
    ensures Actual(c,desc,order[i],order[j]) == 0 ==> order[i] < order[j]
  {
    SameBranch(n,c,desc,order[i],order[j]);
    assert r[order[i]] <= r[order[j]];
    assert r[order[i]] == r[order[j]] ==> order[i] < order[j];
  }
}

// Slicing a buffer is a coordinate change, not a change to the write
// footprint. These laws also cover partial final blocks and empty tails.
lemma RebasePut(s: seq<int>, a: nat, z: nat, i: nat, x: int)
  requires a <= z <= |s| && i < z-a
  ensures s[a+i] == s[a..z][i]
  ensures Put(s,a+i,x) == s[..a]+Put(s[a..z],i,x)+s[z..]
{
  assert s[..a+i] == s[..a]+s[a..z][..i];
  assert s[a+i+1..] == s[a..z][i+1..]+s[z..];
}

lemma RebaseCopy(s: seq<int>, t: seq<int>, a: nat, z: nat, b: nat, e: nat, k: nat)
  requires a <= z <= |s| == |t| && b <= e <= z-a && k+(e-b) <= z-a
  ensures Copy(t,a+b,a+e,s,a+k) == t[..a]+Copy(t[a..z],b,e,s[a..z],k)+t[z..]
{
  assert t[..a+b] == t[..a]+t[a..z][..b];
  var x,y := s[a+k..a+k+(e-b)],s[a..z][k..k+(e-b)];
  forall i | 0 <= i < e-b
    ensures x[i] == y[i]
  {
    assert s[a+k..a+k+(e-b)][i] == s[a+k+i];
    assert s[a..z][k..k+(e-b)][i] == s[a..z][k+i] == s[a+k+i];
  }
  assert s[a+k..a+k+(e-b)] == s[a..z][k..k+(e-b)];
  assert t[a+e..] == t[a..z][e..]+t[z..];
}

// sortTo appends first. If two ranks coincide, a destination occurrence
// cannot appear after a source occurrence. This says nothing about rollback
// of addAll if the subsequent comparison throws.
lemma DestinationFirst(r: seq<int>, order: seq<int>, count: nat, i: nat, j: nat)
  requires Stable(r,order) && count <= |r| && i < |r| && j < |r|
  requires order[i] < count <= order[j] && r[order[i]] == r[order[j]]
  ensures i < j
{
  if j < i { assert order[j] < order[i]; }
}
