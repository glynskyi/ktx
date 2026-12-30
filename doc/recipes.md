# Recipes

Short answers to common questions about Dart collections and strings. They need
`import 'package:ktx/ktx.dart';`. A comment in an example is what `print` shows
for the result, and a test runs every example. Where Dart needs no help, the
recipe uses Dart alone.

- **Sort:** [by a property](#sort-objects-by-a-property),
  [by several properties](#sort-by-several-properties),
  [with null last](#sort-with-null-last),
  [by a bool or an enum](#sort-by-a-bool-or-an-enum),
  [ignoring case](#sort-text-ignoring-case),
  [a map by its values](#sort-a-map-by-its-values)
- **Find:** [an element or null](#find-an-element-or-null),
  [the largest and the smallest](#find-the-largest-and-the-smallest),
  [an index while mapping](#use-the-index-of-an-element),
  [random elements](#pick-random-elements)
- **Change:** [remove duplicates](#remove-duplicates),
  [remove elements](#remove-elements),
  [update one element](#update-one-element),
  [put a separator between elements](#put-a-separator-between-elements)
- **Split and join:** [pages and batches](#split-a-list-into-pages),
  [two lists by a condition](#split-a-list-by-a-condition),
  [two lists into pairs](#go-through-two-lists-together),
  [a list of lists into one](#flatten-a-list-of-lists)
- **Compare:** [two lists](#compare-two-lists),
  [each element with the next](#compare-each-element-with-the-next)
- **Total:** [a sum and an average](#sum-a-property),
  [a running total](#show-a-running-total),
  [a moving average](#compute-a-moving-average)
- **Group:** [by a property](#group-by-a-property),
  [keep one field](#group-by-one-field-and-keep-another),
  [count occurrences](#count-occurrences),
  [a total for each group](#sum-each-group),
  [totals across pages](#total-sales-across-pages),
  [a set per key](#collect-distinct-values-per-key)
- **Maps:** [from a list](#turn-a-list-into-a-map), [filter](#filter-a-map),
  [merge](#merge-two-maps)
- **Strings:** [capitalize](#capitalize-the-first-letter),
  [cut out a part](#cut-a-part-out-of-a-string),
  [parse pairs of hex digits](#parse-pairs-of-hex-digits)

## Sort objects by a property

```dart
const people = [(name: 'Ann', age: 31), (name: 'Bob', age: 27)];

people.sortedBy((p) => p.age).map((p) => p.name); // (Bob, Ann)
people.sortedByDescending((p) => p.age).map((p) => p.name); // (Ann, Bob)
```

`sortedBy` returns a new list. To sort the list itself, call `sortBy`:

```dart
final words = ['banana', 'fig', 'apple'];
words.sortBy((word) => word.length); // words is now [fig, apple, banana]
```

## Sort by several properties

Give `compareBy` one selector after another. The next one decides when the
values of the previous one are equal.

```dart
const people = [
  (name: 'Cid', age: 31),
  (name: 'Ann', age: 31),
  (name: 'Bob', age: 27),
];

final sorted = people.sortedWith(compareBy((p) => p.age, (p) => p.name));
sorted.map((p) => p.name); // (Bob, Ann, Cid)
```

To mix ascending and descending, chain the comparators:

```dart
const scores = [('Ann', 7), ('Bob', 9), ('Cid', 9)];

final order = compareByDescending<(String, int)>(
  (score) => score.second,
).thenBy((score) => score.first);
scores.sortedWith(order); // [(Bob, 9), (Cid, 9), (Ann, 7)]
```

## Sort with null last

`null` sorts first by default. `nullsLast` changes that:

```dart
const tasks = [('Rest', null), ('Pay', 3), ('Call', 1)];

tasks.sortedBy((task) => task.second);
// [(Rest, null), (Call, 1), (Pay, 3)]

tasks.sortedWith(compareByWith(nullsLast(), (task) => task.second));
// [(Call, 1), (Pay, 3), (Rest, null)]
```

`nullsLast(reverseOrder())` puts the largest value first and `null` still last.

## Sort by a bool or an enum

Dart cannot compare these two, so turn them into a number:

```dart
enum Level { low, high }

const tasks = [
  (name: 'Rest', done: true, level: Level.low),
  (name: 'Pay', done: false, level: Level.high),
];

tasks.sortedBy((t) => t.done ? 1 : 0).map((t) => t.name); // (Pay, Rest)
tasks.sortedBy((t) => t.level.index).map((t) => t.name); // (Rest, Pay)
```

## Sort text ignoring case

```dart
['b', 'C', 'a'].sorted(); // [C, a, b]
['b', 'C', 'a'].sortedBy((text) => text.toLowerCase()); // [a, b, C]
```

## Sort a map by its values

A map keeps the order in which its entries were added.

```dart
final stock = {'pear': 7, 'fig': 2, 'apple': 5};

stock.entries.sortedBy((entry) => entry.value).toMap();
// {fig: 2, apple: 5, pear: 7}
```

## Find an element or null

`firstWhere` throws when nothing matches. `find` returns `null`:

```dart
const people = [(name: 'Ann', age: 31), (name: 'Bob', age: 27)];

people.find((p) => p.name == 'Bob')?.age; // 27
people.find((p) => p.name == 'Dan')?.age; // null
```

## Find the largest and the smallest

`maxBy` returns the element, `maxOf` the value.

```dart
const people = [(name: 'Ann', age: 31), (name: 'Bob', age: 27)];

people.maxBy((p) => p.age).name; // Ann
people.maxOf((p) => p.age); // 31
people.minBy((p) => p.age).name; // Bob
[3, 9, 2].max; // 9
{'tea': 3, 'soup': 7}.maxBy((name, price) => price).key; // soup
```

These throw on an empty collection. Each has a variant that returns `null`:

```dart
<int>[].maxOrNull; // null
<String>[].maxByOrNull((word) => word.length); // null
```

## Use the index of an element

```dart
['a', 'b'].mapIndexed((index, e) => '${index + 1}. $e'); // [1. a, 2. b]
['a', 'b', 'c'].filterIndexed((index, _) => index.isEven); // [a, c]
```

In a loop, Dart's own `indexed` is enough:

```dart
for (final (index, e) in ['a', 'b'].indexed) {
  print('$index: $e'); // 0: a, 1: b
}
```

## Pick random elements

```dart
const names = ['Ann', 'Bob', 'Cid'];

names.random();
names.shuffled().take(2);
<String>[].randomOrNull(); // null
```

Pass a `Random` with a seed to get the same choice in every test run.

## Remove duplicates

A set removes equal elements and keeps the order. `distinctBy` compares one
property:

```dart
[3, 1, 3, 2].toSet().toList(); // [3, 1, 2]

const people = [('Ann', 'Rome'), ('Bob', 'Oslo'), ('Cid', 'Rome')];
people.distinctBy((person) => person.second); // [(Ann, Rome), (Bob, Oslo)]
```

## Remove elements

`filterNot` returns a new list. `removeWhere` and `removeAll` change the list:

```dart
final numbers = [1, 2, 3, 4, 5];

numbers.filterNot((n) => n.isEven); // [1, 3, 5]
numbers.removeWhere((n) => n > 4); // numbers is now [1, 2, 3, 4]
numbers.removeAll([1, 9]); // numbers is now [2, 3, 4]
```

## Update one element

Dart's collection `for` and `if` copy a list with one element replaced:

```dart
const tasks = [(id: 1, done: false), (id: 2, done: false)];

final updated = [
  for (final task in tasks)
    if (task.id == 2) (id: task.id, done: true) else task,
];
updated.map((task) => task.done); // (false, true)
```

With a known index:

```dart
['a', 'b', 'c'].mapIndexed((index, e) => index == 1 ? 'B' : e); // [a, B, c]
```

## Put a separator between elements

In Flutter this puts a divider between two widgets:

```dart
const items = ['a', 'b', 'c'];

final separated = [
  for (final (index, item) in items.indexed) ...[if (index > 0) '-', item],
];
separated; // [a, -, b, -, c]
```

## Split a list into pages

```dart
[1, 2, 3, 4, 5].chunked(2); // [[1, 2], [3, 4], [5]]
```

To get a total for each batch, including the last short batch, use
`chunkedTransform`.

```dart
[1, 2, 3, 4, 5].chunkedTransform(2, (batch) => batch.sum); // [3, 7, 5]
```

![Animated example of chunked](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/chunked.svg)

## Split a list by a condition

```dart
final (adults, children) = [31, 8, 27, 12].partition((age) => age >= 18);
// ([31, 27], [8, 12])
```

![Animated example of partition](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/partition.svg)

## Go through two lists together

```dart
const names = ['Ann', 'Bob'];
const ages = [31, 27];

for (final (name, age) in names.zip(ages)) {
  print('$name is $age'); // Ann is 31, Bob is 27
}
names.zip(ages).toMap(); // {Ann: 31, Bob: 27}
```

`zip` stops at the end of the shorter list.

## Flatten a list of lists

```dart
[[1, 2], [3]].flatten(); // [1, 2, 3]
{'fruit': ['fig', 'pear'], 'nuts': ['almond']}.values.flatten();
// [fig, pear, almond]
```

## Compare two lists

`==` on two lists is `true` only for the same object. For the same elements in
the same order:

```dart
bool sameElements<T>(List<T> a, List<T> b) =>
    a.length == b.length && a.zip(b).every((pair) => pair.first == pair.second);

sameElements([1, 2], [1, 2]); // true
sameElements([1, 2], [2, 1]); // false
```

To ignore the order, or to see what changed:

```dart
const before = [1, 2, 3];
const after = [3, 4, 1];

before.containsAll([3, 1]); // true
after.filterNot(before.contains); // [4]
before.filterNot(after.contains); // [2]
```

## Compare each element with the next

`zipWithNext` returns adjacent pairs. To compute the change from day to day,
pass the calculation to `zipWithNextTransform`.

```dart
const temperatures = [18, 21, 20];

temperatures.zipWithNext(); // [(18, 21), (21, 20)]
temperatures.zipWithNextTransform((a, b) => b - a); // [3, -1]
```

## Sum a property

```dart
const cart = [(name: 'tea', price: 3.5), (name: 'cake', price: 4.0)];

cart.sumOf((item) => item.price); // 7.5
cart.map((item) => item.price).average; // 3.75
[1, 2, 3].sum; // 6
```

The sum of an empty collection is zero.

## Show a running total

```dart
[10, 20, 5].runningReduce((total, e) => total + e); // [10, 30, 35]
[10, 20, 5].runningFold(100, (balance, e) => balance - e); // [100, 90, 70, 65]
```

![Animated example of runningFold](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/runningFold.svg)

## Compute a moving average

Each window starts one element later by default. Change `step` to space
them farther apart and set `partialWindows` to include a short final window.

```dart
const readings = [1, 2, 6, 4];

readings.windowedTransform(2, (w) => w.average); // [1.5, 4.0, 5.0]
readings.windowedTransform(3, (w) => w.average, step: 2, partialWindows: true);
// [3.0, 5.0]
```

The callback can read the window until it returns. Use `w.toList()` inside
the callback to keep a copy, or `readings.windowed(2)` for all the snapshots.

![Animated example of windowed](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/windowed.svg)

## Group by a property

```dart
['fig', 'pear', 'kiwi'].groupBy((word) => word.length);
// {3: [fig], 4: [pear, kiwi]}
```

![Animated example of groupBy](https://raw.githubusercontent.com/glynskyi/ktx/master/doc/animations/groupBy.svg)

## Group by one field and keep another

Use `groupByTransform` to collect every reading from each sensor in one pass.
Use `associateByTransform` if you only need the last reading per sensor.

```dart
const readings = [
  (sensor: 'hall', temp: 19),
  (sensor: 'desk', temp: 22),
  (sensor: 'hall', temp: 20),
];

readings.groupByTransform((r) => r.sensor, (r) => r.temp);
// {hall: [19, 20], desk: [22]}
readings.associateByTransform((r) => r.sensor, (r) => r.temp);
// {hall: 20, desk: 22}
```

For data that arrives in batches, `groupByTransformTo` appends to the lists
already in the map. `associateByTransformTo` updates the last value for each
key in the batch. Both return the same map you passed in.

## Count occurrences

```dart
['a', 'b', 'a'].groupingBy((letter) => letter).eachCount(); // {a: 2, b: 1}
```

## Sum each group

`groupingBy` works out one value for each group without building the groups.

```dart
const sales = [('tea', 3), ('cake', 4), ('tea', 5)];

sales.groupingBy((sale) => sale.first).fold(0, (sum, sale) => sum + sale.second);
// {tea: 8, cake: 4}
```

## Total sales across pages

Pass the same map to `foldTo` as each page arrives. An existing key
continues from its total. Only a new key starts at zero.

```dart
final totals = <String, int>{};
const pages = [
  [('tea', 3), ('cake', 4)],
  [('tea', 5), ('coffee', 2)],
];

for (final page in pages) {
  page.groupingBy((sale) => sale.first)
      .foldTo(totals, 0, (sum, sale) => sum + sale.second);
}
print(totals); // {tea: 8, cake: 4, coffee: 2}
```

Use `eachCountTo` to count sales instead. Both methods visit each sale once
and keep just the current total or count for each product.

## Collect distinct values per key

To find the colors available for each product, give each key its own set.
The first callback creates the set once per key. The second runs for
every item, including the first one.

```dart
const items = [('hat', 'red'), ('bag', 'blue'), ('hat', 'red'), ('hat', 'tan')];

items.groupingBy((item) => item.first).foldWithKey(
  (_, _) => <String>{},
  (_, colors, item) => colors..add(item.second),
); // {hat: {red, tan}, bag: {blue}}
```

Use `foldWithKeyTo` to keep adding to an existing map of sets. Passing
a single set to `fold` would share that set across all keys.

## Turn a list into a map

```dart
const people = [(id: 7, name: 'Ann'), (id: 9, name: 'Bob')];

people.associateBy((p) => p.id)[9]?.name; // Bob
people.associate((p) => (p.id, p.name)); // {7: Ann, 9: Bob}
['fig', 'pear'].associateWith((word) => word.length); // {fig: 3, pear: 4}
```

When two elements have the same key, the last one wins. Use `groupBy` to keep
both.

## Filter a map

```dart
final prices = {'tea': 3, 'soup': 7, 'cake': 4};

prices.filterValues((price) => price < 5); // {tea: 3, cake: 4}
prices.filter((name, price) => name.length == 4 && price > 5); // {soup: 7}
prices.mapValues((name, price) => price * 2); // {tea: 6, soup: 14, cake: 8}
```

## Merge two maps

With a spread, the second map wins. To add up the values, start with a
copy of the first map and fold in the entries of the second.

```dart
const monday = {'tea': 1, 'cake': 2};
const tuesday = {'tea': 4};

final last = {...monday, ...tuesday}; // {tea: 4, cake: 2}

final total = {...monday};
tuesday.entries.groupingBy((entry) => entry.key)
    .foldTo(total, 0, (sum, entry) => sum + entry.value); // {tea: 5, cake: 2}
```

## Capitalize the first letter

```dart
'kotlin'.replaceFirstChar((c) => c.toUpperCase()); // Kotlin
```

For every word, split the text, change each word and join them again:

```dart
'to do list'
    .split(' ')
    .map((word) => word.replaceFirstChar((c) => c.toUpperCase()))
    .join(' '); // To Do List
```

## Cut a part out of a string

Name the text around the part instead of counting characters:

```dart
const path = 'photos/2026/cat.png';

path.substringAfterLast('/'); // cat.png
path.substringBeforeLast('/'); // photos/2026
path.removePrefix('photos/').substringBefore('/'); // 2026
```

Text without the delimiter comes back unchanged. A second argument replaces it:

```dart
'README'.substringAfterLast('.'); // README
'README'.substringAfterLast('.', 'no extension'); // no extension
```

## Parse pairs of hex digits

For a six-digit RGB color, each two digits give one channel. The string
version of `chunkedTransform` passes each pair to the parser in order.

```dart
'FF8040'.chunkedTransform(2, (s) => int.parse(s, radix: 16)); // [255, 128, 64]
```
