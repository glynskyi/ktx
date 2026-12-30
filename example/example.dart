import 'package:ktx/ktx.dart';

typedef Fruit = ({String name, String color, int grams});

void main() {
  const fruits = <Fruit>[
    (name: 'Apple', color: 'Red', grams: 180),
    (name: 'Pear', color: 'Green', grams: 170),
    (name: 'Kiwi', color: 'Green', grams: 75),
    (name: 'Cherry', color: 'Red', grams: 8),
    (name: 'Banana', color: 'Yellow', grams: 120),
  ];

  // Building maps.
  final byName = fruits.associateBy((fruit) => fruit.name);
  final weights = fruits.associateByTransform((f) => f.name, (f) => f.grams);
  final namesByColor = fruits.groupByTransform((f) => f.color, (f) => f.name);
  final perColor = fruits.groupingBy((fruit) => fruit.color).eachCount();
  print(byName['Kiwi']); // (color: Green, grams: 75, name: Kiwi)
  print(weights); // {Apple: 180, Pear: 170, Kiwi: 75, Cherry: 8, Banana: 120}
  print(namesByColor);
  // {Red: [Apple, Cherry], Green: [Pear, Kiwi], Yellow: [Banana]}
  print(perColor); // {Red: 2, Green: 2, Yellow: 1}

  // Continue the same totals when another delivery arrives.
  final gramsByColor = {'Red': 100};
  fruits
      .groupingBy((fruit) => fruit.color)
      .foldTo(gramsByColor, 0, (total, fruit) => total + fruit.grams);
  print(gramsByColor); // {Red: 288, Green: 245, Yellow: 120}

  // Aggregates.
  print(fruits.sumOf((fruit) => fruit.grams)); // 553
  print(fruits.maxBy((fruit) => fruit.grams).name); // Apple
  print(fruits.minOf((fruit) => fruit.grams)); // 8
  print(fruits.count((fruit) => fruit.color == 'Green')); // 2
  print(fruits.find((fruit) => fruit.grams < 50)?.name); // Cherry

  // Sorting is stable and never touches the source.
  final byColorThenWeight = compareBy<Fruit>(
    (fruit) => fruit.color,
  ).thenByDescending((fruit) => fruit.grams);
  print(fruits.sortedWith(byColorThenWeight).map((fruit) => fruit.name));
  // (Pear, Kiwi, Apple, Cherry, Banana)
  print(fruits.sortedBy((fruit) => fruit.grams).first.name); // Cherry

  // Pairs are records, so results can be destructured.
  final (heavy, light) = fruits.partition((fruit) => fruit.grams > 100);
  print('${heavy.length} heavy, ${light.length} light'); // 3 heavy, 2 light

  const prices = [1.2, 0.9, 0.5];
  for (final (fruit, price) in fruits.zip(prices)) {
    print('${fruit.name}: $price'); // Apple: 1.2, Pear: 0.9, Kiwi: 0.5
  }

  final grams = fruits.map((fruit) => fruit.grams);
  print(grams.zipWithNextTransform((a, b) => b - a)); // [-10, -95, -67, 112]

  // Windows and running totals.
  print(grams.chunkedTransform(2, (batch) => batch.sum)); // [350, 83, 120]
  print(grams.windowedTransform(2, (w) => w.average));
  // [175.0, 122.5, 41.5, 64.0]
  print([1, 2, 3, 4, 5].chunked(2)); // [[1, 2], [3, 4], [5]]
  print([1, 2, 3, 4, 5].windowed(3)); // [[1, 2, 3], [2, 3, 4], [3, 4, 5]]
  print([1, 2, 3, 4].runningFold(0, (sum, e) => sum + e)); // [0, 1, 3, 6, 10]

  // Checks added in Kotlin 2.4.
  print(fruits.isSortedBy((fruit) => fruit.name)); // false
  print(fruits.allDistinctBy((fruit) => fruit.name)); // true
  print(fruits.allEqualBy((fruit) => fruit.color)); // false

  // Maps.
  print(weights.filter((_, grams) => grams > 150)); // {Apple: 180, Pear: 170}
  print(weights.mapToList((name, grams) => '$name=$grams').take(2));
  // (Apple=180, Pear=170)
  print(weights.maxBy((_, grams) => grams).key); // Apple

  // Strings.
  print('photos/2026/cat.png'.substringAfterLast('/')); // cat.png
  print('kotlin'.replaceFirstChar((c) => c.toUpperCase())); // Kotlin
  print('4000123456789010'.chunked(4).join(' ')); // 4000 1234 5678 9010
  print('12345'.chunkedTransform(2, int.parse)); // [12, 34, 5]
  print('0123'.windowedTransform(2, int.parse)); // [1, 12, 23]

  // Scope functions.
  final label = fruits
      .find((fruit) => fruit.color == 'Yellow')
      ?.let((fruit) => '${fruit.name} is yellow');
  print(label); // Banana is yellow
  print(42.takeIf((it) => it.isEven)); // 42
}
