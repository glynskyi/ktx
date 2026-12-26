import 'maps.dart';
import 'proof.dart';
import 'sequences.dart';

/// The optimization flag can take either value. Both implementations have
/// to satisfy the same observable contract, independent of the platform.
void storage(Book b) {
  b.rule('storesRecords', 'result == needsRecordStorage(T)')
    ..read('=> !identical(0,0.0) && <T>[] is List<Record?>;')
    ..equal('strategy', '!isWeb && isRecord', '!(isWeb || !isRecord)');
  final copy = b.rule(
    'copyOf',
    'fresh(result) && sameOrder(result, iterable)',
    ['storesRecords'],
  );
  copy.read(
    '=>iterable is List<T> || iterable is Set<T> || !storesRecords<T>()?iterable.toList():[for(final element in iterable)element];',
  );
  copy.emit('x', 'x');
  copy.equal(
    'same contents on both paths',
    'isFast?sdkItem(i):literalItem(i)',
    'item(i)',
    given: 'sdkItem(i)==item(i) && literalItem(i)==item(i)',
  );
  final indices = b.rule('_indicesOf', 'result == range(0, list.length)');
  final [index] = indices.read(
    '=>List.generate(list.length,(index)=>«index|0»,growable:false);',
  );
  indices.equal('identity index', index, 'i', given: '0<=i && i<n && index==i');

  final gather = b.rule(
    'elementsAt',
    'result == gather(source, indices, invalid: RangeError)',
    ['storesRecords'],
  );
  final [item, slot] = gather.read(
    '=>storesRecords<T>()?[for(final index in indices)source[«index|0»]]:List.generate(indices.length,(index)=>source[«indices[index]|index»]);',
  );
  gather.emit('at($item)', 'at(pos(i))', given: 'index==pos(i)');
  gather.equal(
    'generated lookup',
    slot == 'index' ? 'at(i)' : 'at(pos(i))',
    'at(offset)',
    given: 'offset==pos(i)',
  );
  gather.prove(
    'index validity',
    '(p<0 || p>=n)==!(0<=p && p<n)',
    given: 'n>=0',
  );

  final append = b.rule('push', 'list == append(old(list), element)');
  final [added] = append.read(
    '{if(records){list.addAll([«element|element,element»]);}else{list.add(element);}}',
  );
  append.emit('x', 'x', destination: true);
  append.equal(
    'one append',
    'n+(isRecord?${added.split(",").length}:1)',
    'n+1',
  );

  final write = b.rule(
    'put',
    'map == write(old(map), key, value, preserveKeyOrder: true)',
  );
  final [k, v] = write.read(
    '{if(records){map.addEntries([MapEntry(«key|value»,«key|value»)]);}else{map[key]=value;}}',
  );
  write.put(
    '(isRecord?$k:key)',
    '(isRecord?$v:value)',
    'key',
    'value',
    dest: true,
  );
}
