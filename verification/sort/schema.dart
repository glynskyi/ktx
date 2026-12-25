// Shared by the local obligations and the whole-program proof.
// A slot admits only the listed tokens. Member.read reconstructs the full
// body and compares scanner tokens, including the code between the slots.
const runPattern = 'const _runLength = «16|0|1» ;';
const sortPattern = '''{
  final length=list.length;if(length<«2|3»)return;
  if(storesRecords<T>()){
    final elements=copyOf(list);final order=_indicesOf(elements);
    stableSort<int>(order,(a,b)=>comparator(elements[a],elements[b]));
    list.setAll(0,elementsAt(elements,order));return;
  }
  var source=list.toList(growable:false);
  for(var start=0;start<length;start+=_runLength){
    final end=min(start+_runLength,length);
    for(var next=start+«1|2»;next<end;next++){
      final element=source[next];var hole=next;
      while(hole>start && comparator(source[hole-1],element)«>|>=|<»0){
        source[hole]=source[hole-1]; hole--;
      }
      source[hole]=element;
    }
  }
  if(length>_runLength){
    var target=source.toList(growable:false);
    for(var width=_runLength;width<length;width*=«2|1»){
      for(var start=0;start<length;start+=«2|1»*width){
        final middle=min(start+width,length);
        final end=min(middle+width,length);
        var left=start;var right=middle;var next=start;
        if(middle<end && comparator(source[middle-1],source[middle])«>|<|>=»0){
          while(left<middle && right<end){
            if(comparator(source[left],source[right])«<=|<|>=»0){
              target[next++]=source[«left|right»++];
            }else{ target[next++]=source[«right|left»++]; }
          }
        }
        target.setRange(next,next+=middle-«left|right»,source,left);
        target.setRange(next,end,source,right);
      }
      final merged=target;target=source;source=merged;
    }
  }
  list.setAll(0,source);
 }''';

const _compare = 'compareValues<Comparable<Object?>>(keys[«a|b»],keys[«a|b»])';
const _short = '«{if(list.isNotEmpty)selector(list.first);return;}|return;»';
const byPattern =
    '''{if(list.length<«2|1|3»)$_short
  final elements=copyOf(list);final keys=[for(final element in elements)selector(element)];
  final order=_indicesOf(elements);
  stableSort<int>(order,descending?(a,b)=>$_compare:(a,b)=>$_compare,);
  if(storesRecords<T>()){list.setAll(0,elementsAt(elements,order));return;}
  for(var index=0;index<order.length;index++){list[index]=elements[«order[index]|index»];}
 }''';
