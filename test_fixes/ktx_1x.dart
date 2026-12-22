// Code for KTX 1.x. `dart fix` must turn it into ktx_1x.dart.expect.
import 'package:ktx/ktx.dart';

typedef Fruit = ({String name, int grams});

void main() {
  const fruits = <Fruit>[(name: 'Apple', grams: 180), (name: 'Fig', grams: 40)];
  final heavy = fruits.where((fruit) => fruit.grams > 30);

  print(fruits.sumBy((fruit) => fruit.grams));
  print(heavy.sumBy((fruit) => fruit.grams));
  print({'a': 1}.values.toSet().sumBy((e) => e));

  print(heavy.sortBy((fruit) => fruit.grams));
  print(heavy.sortByDescending((fruit) => fruit.grams));

  // Valid in KTX 2 with another meaning, so it must not change.
  [...fruits].sortBy((fruit) => fruit.grams);
}
