import 'proof.dart';
import 'sequences.dart';

const _s = 'KtxString';
const _pair = '$_s._splitsPair';

void strings(Book b) {
  _cuts(b);
  _unicode(b);
  _lines(b);
  final build = b.rule(
    'buildString',
    'Call builder once on a fresh buffer, return its string snapshot.',
  );
  build.read(
    r"{final buffer=StringBuffer();builderAction(buffer);return '$buffer';}",
  );
  build.equal(
    'snapshot',
    'text(built)',
    'text(action(empty))',
    given: 'built==action(empty)',
  );
  final blank = b.rule(
    '$_s.isBlank',
    'Exactly the strings whose SDK trim result is empty.',
  );
  final [hi, cut] = blank.read('''{for(var index=0;index<length;index++){
    final unit=codeUnitAt(index);if(unit==0x20||unit>=0x09&&unit«<=|<»0x0D)continue;
    return unit«>=|>»0x80&&substring(index).trim().isEmpty;}return true;}''');
  final ascii = '(u==32 || u>=9 && u$hi 13)';
  blank.equal(
    'skip exactly ASCII whitespace',
    ascii,
    'u==32 || (8<u && u<14)',
    given: '0<=u && u<=65535',
  );
  blank.equal(
    'fallback to SDK trim',
    'u$cut 128 && isTailBlank',
    'isTailBlank',
    given: '0<=u && u<=65535 && !$ascii && (u>=128 || !isTailBlank)',
  );
  final notBlank = b.rule('$_s.isNotBlank', 'Complement of isBlank.', [
    '$_s.isBlank',
  ]);
  final [op] = notBlank.read('=>«!|»isBlank();');
  notBlank.equal('complement', '$op(n==0)', 'n>0', given: 'n>=0');
  final orEmpty = b.rule(
    'KtxNullableString.orEmpty',
    'Replace null by the empty string.',
  );
  orEmpty.read("=>this??'';");
  orEmpty.equal(
    'fallback',
    'text==nil ? emptyText : text',
    'text!=nil?text:emptyText',
  );
  for (final empty in [true, false]) {
    final name = empty ? 'Empty' : 'Blank';
    final predicate = empty ? 'isEmpty' : 'isBlank()';
    final needs = [if (!empty) '$_s.isBlank'];
    final fallback = b.rule(
      '$_s.if$name',
      'Use the fallback exactly when $predicate holds.',
      needs,
    );
    final [test] = fallback.read(
      '=>«$predicate|!$predicate»?defaultValue():this;',
    );
    final guard = test.startsWith('!') ? '!isMatch' : 'isMatch';
    fallback.equal('value', '$guard?fallback:input', '!isMatch?input:fallback');
    fallback.equal('calls', '$guard?1:0', 'isMatch?1:0');
    final nil = b.rule(
      'KtxNullableString.isNullOr$name',
      'Null or $predicate.',
      needs,
    );
    final [result] = nil.read('=>this?.$predicate??«true|false»;');
    nil.equal('lift', 'text==nil?$result:isMatch', 'text==nil || isMatch');
  }
}

void _cuts(Book b) {
  for (final replace in [true, false]) {
    for (final before in [true, false]) {
      for (final last in [true, false]) {
        final name =
            '${replace ? "replace" : "substring"}${before ? "Before" : "After"}${last ? "Last" : ""}';
        final p = b.rule(
          '$_s.$name',
          '${replace ? "Replace" : "Extract"} text ${before ? "before" : "after"} the ${last ? "last" : "first"} delimiter, or return the fallback.',
        );
        const position = '«index+delimiter.length|index»';
        final result = replace
            ? (before
                  ? 'replacement+substring($position)'
                  : 'substring(0,$position)+replacement')
            : before
            ? 'substring(0,$position)'
            : 'substring($position)';
        final [lookup, missing, bound] = p.read(
          '''=>switch(«lastIndexOf|indexOf»(delimiter)){
        -1=>missingDelimiterValue??«this|delimiter»,final index=>$result,};''',
        );
        final cut = bound == 'index' ? 'pos' : 'pos+d';
        p.equal(
          'fallback',
          'isSet?fallback:${missing == "this" ? "text" : "delimiter"}',
          '!isSet?text:fallback',
        );
        p.equal(
          'selected occurrence',
          lookup == 'lastIndexOf' ? 'last' : 'first',
          last ? 'last' : 'first',
        );
        const pre = 'n>=0 && d>=0 && 0<=pos && pos+d<=n && r>=0';
        p.prove('cut fits', '0<=$cut && $cut<=n', given: pre);
        final actual = before == replace ? 'n-($cut)' : '($cut)';
        final expected = before
            ? (replace ? 'n-pos' : 'pos')
            : (replace ? 'pos+d' : 'n-d-pos');
        p.equal(
          'length',
          '$actual+${replace ? "r" : 0}',
          '$expected+${replace ? "r" : 0}',
          given: pre,
        );
        if (replace) {
          final emitted = before
              ? 'j<r?repl(j):unit($cut+j-r)'
              : 'j<$cut?unit(j):repl(j-($cut))';
          final spec = before
              ? 'j>=r?unit(pos+j-r):repl(j)'
              : 'j>=pos+d?repl(j-pos-d):unit(j)';
          p.equal(
            'delimiter preserved and replacement placed',
            emitted,
            spec,
            given: '$pre && j>=0 && j<$expected+r',
          );
        } else {
          p.equal(
            'source index',
            before ? 'unit(j)' : 'unit($cut+j)',
            before ? 'unit(j)' : 'unit(pos+d+j)',
            given: '$pre && j>=0 && j<$expected',
          );
        }
      }
    }
  }
  for (final left in [true, false]) {
    final id = left ? 'Prefix' : 'Suffix';
    final p = b.rule(
      '$_s.remove$id',
      'Remove the matching $id once, otherwise keep the input.',
    );
    final [guard] = p.read(
      left ? '=>«startsWith|endsWith»(prefix)?substring(prefix.length):this;' : '=>«endsWith|startsWith»(suffix)?substring(0,length-suffix.length):this;',
    );
    final yes = guard == 'startsWith' ? 'isStart' : 'isEnd',
        expected = left ? 'isStart' : 'isEnd';
    p.equal(
      'length',
      '$yes?n-k:n',
      'n-($expected?k:0)',
      given: 'n>=0 && k>=0 && k<=n',
    );
    p.equal(
      'first retained unit',
      left ? '$yes?k:0' : '0',
      left ? 'isStart?k:0' : '0',
    );
  }
  final both = b.rule(
    '$_s.removeSurrounding',
    'Remove both matching affixes exactly when they do not overlap.',
  );
  final [guard] = both.read(
    '''{final ending=suffix??prefix;final end=length-ending.length;
  return prefix.length«<=|<» end && startsWith(prefix) && endsWith(ending)?substring(prefix.length,end):this;}''',
  );
  const pre = 'a>=0 && z>=0 && n>=0 && end==n-z';
  both.equal(
    'nonoverlap',
    'a$guard end && isStart && isEnd',
    'isStart && isEnd && a+z<=n',
    given: pre,
  );
  both.prove(
    'middle range',
    'a<=end && end<=n && end-a==n-(a+z)',
    given: '$pre && a$guard end',
  );
  for (final take in [true, false]) {
    for (final last in [true, false]) {
      final prefix = take != last;
      final p = b.rule(
        '$_s.${take ? "take" : "drop"}${last ? "Last" : ""}',
        '${take ? "Keep" : "Drop"} up to n ${last ? "trailing" : "leading"} UTF-16 code units.',
        ['countWithin'],
      );
      final [cut] = p.read(
        '=>substring(${prefix ? "0," : ""}«length-countWithin(length,n)|countWithin(length,n)»);',
      );
      final split = cut.startsWith('length-') ? 'n-k' : 'k';
      const domain = 'n>=0 && request>=0 && k==(request<n?request:n)';
      p.prove('valid split', '0<=$split && $split<=n', given: domain);
      p.equal(
        'output length',
        prefix ? split : 'n-($split)',
        take ? 'k' : 'n-k',
        given: domain,
      );
      p.equal(
        'offset',
        prefix ? '0' : split,
        last ? (take ? 'n-k' : '0') : (take ? '0' : 'k'),
        given: domain,
      );
    }
  }
}

void _unicode(Book b) {
  final pair = b.rule(
    _pair,
    'A cut is internal to a UTF-16 pair iff preceded by a high surrogate and followed by a low one.',
  );
  final [lower, upper, hi, lo] = pair.read(
    '''=>index«>|>=»0 && index«<|<=»length &&
    codeUnitAt(index-1)&0xFC00==«0xD800|0xDC00» && codeUnitAt(index)&0xFC00==«0xDC00|0xD800»;''',
  );
  pair.prove(
    'no out-of-range reads',
    '0<=i-1 && i<n',
    given: 'i$lower 0 && i$upper n',
  );
  // On 16-bit code units mask 0xfc00 selects the high six bits.
  pair.equal(
    'surrogate ranges',
    'a~/1024==${int.parse(hi) ~/ 1024} && d~/1024==${int.parse(lo) ~/ 1024}',
    '55296<=a && a<56320 && 56320<=d && d<57344',
    given: '0<=a && a<65536 && 0<=d && d<65536',
  );
  final replace = b.rule(
    '$_s.replaceFirstChar',
    'Replace the first code point and retain the remaining units. Empty input makes no call.',
    [_pair],
  );
  final [size] = replace.read(
    '''{if(isEmpty)return this;final end=_splitsPair(1)?«2|1»:1;
   return transform(substring(0,end))+substring(end);}''',
  );
  replace.prove(
    'code point extent',
    '0<end && end<=n && end==1+(isPair?1:0)',
    given: 'n>0 && (!isPair || n>1) && end==(isPair?$size:1)',
  );
  replace.equal(
    'concatenation',
    'j<r?replacement(j):unit(end+j-r)',
    'j>=r?unit(j-r+end):replacement(j)',
    given: 'n>=end && end>=1 && r>=0 && j>=0 && j<n-end+r',
  );
  final reverse = b.rule(
    '$_s.reversed',
    'Reverse code points of well-formed UTF-16. No grapheme segmentation.',
    [_pair],
  );
  final [offset] = reverse.read(
    '''{final units=Uint16List(length);
    for(var start=0,end=length;start<length;start++){
    if(_splitsPair(start+1)){units[--end]=codeUnitAt(start+«1|0»);units[--end]=codeUnitAt(start++);}
    else{units[--end]=codeUnitAt(start);}}return String.fromCharCodes(units);}''',
  );
  const bounds = 'i>=0 && i<n && end==n-i';
  reverse.prove(
    'single unit progress',
    '0<=end-1 && end-1<n && end-1==n-(i+1)',
    given: bounds,
  );
  reverse.prove(
    'paired write bounds',
    '0<=end-2 && end-1<n && end-2==n-(i+2)',
    given: '$bounds && i+1<n',
  );
  reverse.equal(
    'preserve surrogate order',
    'pair(unit(i),unit(i+$offset))',
    'pair(unit(i),unit(j))',
    given: '$bounds && j==i+1 && j<n',
  );
  reverse.prove(
    'bijection and involution',
    '0<=j && j<n && n-1-j==i',
    given: '0<=i && i<n && j==n-1-i',
  );
  reverse.prove('reversed order', 'n-1-i>n-1-j', given: '0<=i && i<j && j<n');
  for (final front in [true, false]) {
    final p = b.rule(
      '$_s.common${front ? "Prefix" : "Suffix"}With',
      'Longest shared ${front ? "prefix" : "suffix"} ending at a code-point boundary.',
      [_pair],
    );
    final [guard, dir, correction] = p.read(
      front
          ? '''{final shortest=min(length,other.length);var end=0;
       while(end«<|<=»shortest && codeUnitAt(end)==other.codeUnitAt(end)){end«++|--»;}
       if(_splitsPair(end)||other._splitsPair(end))end«--|++»;return substring(0,end);}'''
          : '''{final shift=other.length-length;final first=max(0,-shift);var start=length;
       while(start«>|>=»first && codeUnitAt(start-1)==other.codeUnitAt(start-1+shift)){start«--|++»;}
       if(_splitsPair(start)||other._splitsPair(start+shift))start«++|--»;return substring(start);}''',
    );
    // h is the number of matching units already consumed, in traversal order.
    const inv =
        'n>=0 && m>=0 && shift==m-n && first==(0>(-shift)?0:-shift) && h>=0 && h<=n && h<=m';
    final live = front ? 'h$guard (n<m?n:m)' : 'n-h$guard first';
    final next = (dir == '++') == front ? 'h+1' : 'h-1';
    final corrected = (correction == '--') == front ? 'h-1' : 'h+1';
    p.equal('aligned ranges', live, 'h<n && h<m', given: inv);
    p.prove(
      'safe access and termination',
      '$next==h+1 && $next<=n && $next<=m && n-($next)<n-h',
      given: '$inv && $live',
    );
    if (!front) {
      p.prove(
        'right alignment',
        'n-h-1+shift==m-h-1 && 0<=m-h-1 && m-h-1<m',
        given: '$inv && $live',
      );
    }
    p.prove(
      'preserve every matched unit',
      'j<h || j==h',
      given: '$inv && $live && 0<=j && j<$next',
    );
    p.prove(
      'maximal raw match',
      'h==n || h==m || !isEqual',
      given: '$inv && !($live && isEqual)',
    );
    p.prove(
      'repair one split',
      '0<=$corrected && $corrected==h-1',
      given: '$inv && h>0 && (isSplitA || isSplitB)',
    );
    // The last matched unit is common. On a prefix rollback it is high,
    // so the new right neighbour cannot be low. Suffix is symmetric.
    p.prove(
      'no second split in either operand',
      front ? '!(u>=56320 && u<57344)' : '!(u>=55296 && u<56320)',
      given: front ? '55296<=u && u<56320' : '56320<=u && u<57344',
    );
  }
}

void _lines(Book b) {
  final newline = b.rule(
    '_lineEnd',
    'Consume CRLF as one delimiter, or a single CR or LF.',
  );
  newline.read(r"final _lineEnd = RegExp ( r'\r\n|[\r\n]' ) ;");
  newline.equal(
    'match width',
    'a==13 && c==10?2:(a==13 || a==10?1:0)',
    'a==13?(c==10?2:1):(a==10?1:0)',
  );
  final lines = b.rule(
    '$_s.lines',
    'Split on CRLF, CR and LF, retaining empty fields.',
    ['_lineEnd'],
  );
  lines.read(r"""=>split(contains('\r')?_lineEnd:'\n');""");
  lines.equal(
    'LF fast path',
    'cr==0?lf:cr+lf-crlf',
    'cr+lf-crlf',
    given: '0<=crlf && crlf<=cr && crlf<=lf',
  );
  lines.fold('1', '1', 'prior+1', 'breaks+2', given: 'prior==breaks+1');
  final join = b.rule(
    '_joinLines',
    'Omit only blank boundary lines, change remaining lines in order and separate with LF.',
    ['$_s.isNotBlank'],
  );
  final [low, high] = join.read(
    r"""=>[for(final(index,line)in lines.indexed)
    if(index«>|>=»0 && index«<|<=»lines.length-1 || line.isNotBlank())change(line),].join('\n');""",
  );
  join.emit(
    'change(line)',
    'change(line)',
    take: 'i$low 0 && i$high n-1 || !isBlank',
    keep: '!(isBlank && (i==0 || i==n-1))',
    given: '0<=i && i<n',
  );
  join.equal(
    'separator count',
    '(m>0?m-1:0)+(m>0?1:0)',
    'm+1-1',
    given: 'm>=0',
  );
  final trim = b.rule(
    '$_s.trimIndent',
    'Subtract the minimum nonblank indentation with clamping, then join retained lines.',
    [
      '$_s.lines',
      '$_s.isNotBlank',
      'KtxIterableAggregate.minOfOrNull',
      '$_s.drop',
      '_joinLines',
    ],
  );
  final [op, zero] = trim.read('''{final lines=this.lines();final indent=lines.where((line)=>line.isNotBlank())
     .minOfOrNull((line)=>line.length«-|+»line.trimLeft().length);
     return _joinLines(lines,(line)=>line.drop(indent??«0|1»));}''');
  trim.equal(
    'indent width',
    'n$op after',
    'spaces',
    given: 'after>=0 && spaces>=0 && after+spaces==n',
  );
  trim.equal('all blank fallback', zero, '0');
  trim.equal('clamp', 'n-(n<d?n:d)', 'n>d?n-d:0', given: 'n>=0 && d>=0');
  final margin = b.rule(
    '$_s.trimMargin',
    'Reject blank prefixes. Strip through the first non-space prefix when present.',
    ['$_s.isBlank', '$_s.lines', '$_s.drop', '_joinLines'],
  );
  final [fallback] = margin.read(
    '''{if(marginPrefix.isBlank()){throw ArgumentError.value(marginPrefix,'marginPrefix','Must not be blank',);}
    return _joinLines(lines(),(line){final text=line.trimLeft();return text.startsWith(marginPrefix)?text.drop(marginPrefix.length):«line|text»;});}''',
  );
  margin.equal(
    'range',
    'isHit?spaces+width:${fallback == "line" ? "0" : "spaces"}',
    'isHit?n-(after-width):0',
    given: 'spaces>=0 && after>=0 && width>0 && n==spaces+after && (!isHit || width<=after)',
  );
  final indent = b.rule(
    '$_s.prependIndent',
    'Prefix nonblank lines. Pad shorter blank lines to the indent width.',
    ['$_s.lines', '$_s.isNotBlank'],
  );
  final [op2] = indent.read(
    r"""=>[for(final line in lines())if(line.isNotBlank())indent+line
    else if(line.length«<|<=|>»indent.length)indent else line,].join('\n');""",
  );
  indent.emit(
    'isBlank?(n$op2 width?indent:line):concat(indent,line)',
    '!isBlank?concat(indent,line):(n>=width?line:indent)',
    given: 'n>=0 && width>=0',
  );
}
