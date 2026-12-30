# What KTX checks with Pur

Consider two items that have the same key. Sorting them in either order
would put their keys in order. KTX promises more. The items must keep
their original order, every input item must survive, and the selector must
run once per item.

```dart
var calls = 0;
final names = ['pear', 'fig', 'kiwi'].sortedBy((fruit) {
  calls++;
  return fruit.length;
});
names; // [fig, pear, kiwi]
calls; // 3
```

The equal-length names `pear` and `kiwi` stay in that order. The sort
also needs to handle the case where there is nothing to compare. KTX
2.2.0 skipped the selector for a single item. Since 2.2.1 the selector
runs once even then. CI restores the old branch in memory and checks
that [Pur](https://pub.dev/packages/pur) reports a counterexample at
length one.

## Reading a contract

The [Rattle language](https://github.com/anthropics/rattle/blob/main/rattle/docs/GUIDE.md#contracts)
inspired this approach. A precondition states what the caller supplies.
A postcondition states what the function guarantees. Pur reads these
conditions from Dart documentation comments. For example, the comment
above `buildList` includes

```text
/// @ensures calls(builderAction) == 1
///
/// @law result == frozenSnapshot(emptyList(), builderAction)
```

On any normal return, the builder ran exactly once. The result can still
be wrong if the implementation exposes the mutable list. A separate
model checks that the result is a read-only snapshot, and a Dart test
exercises the actual library.

```dart
late List<int> builder;
final saved = buildList<int>((items) {
  builder = items;
  items.add(1);
});
builder.add(2);
saved; // [1]
```

## Read the law above a method

Search for `/// @law` in `lib/` or follow a member in the
[inventory](https://github.com/glynskyi/ktx/blob/master/verification/coverage.md).
For `mapNotNull`, the comment is a Dart collection expression. The `?`
skips nulls. The order and multiplicity of the remaining items matter.

```text
/// @law `result == [for (final x in this) ?transform(x)]`
```

For `containsAll`, the receiver decides equality. For `sortedBy`,
`stableSortOf` means that the output contains every input occurrence
in order by the selected key, preserving the original order of ties.

```text
/// @law result == elements.every(this.contains)

/// @law stableSortOf(result, this, byKey(selector, descending: false)) &&
///   calls(selector) == length
```

These expressions describe mathematical results. Collection equality
compares contents and order, `identical` checks object identity, and
`old(this)` takes a snapshot before a mutation. Model operations such as
`stableSortOf` are defined by the KTX verification rules. They require
the [project runner](https://github.com/glynskyi/ktx/tree/master/verification).

## Inside the search loop

The binary search works on a sorted range. At each iteration, a negative
comparison has ruled out the left prefix and a positive comparison has
ruled out the right suffix. The interval boundaries are half-open in
`forall`. For the loop itself, `high` is inclusive.

```text
// @invariant fromIndex <= low && low <= high + 1 && high < (toIndex ?? length)
// @invariant forall(fromIndex, low, (i) => comparison(this[i]) < 0)
// @invariant forall(high + 1, toIndex ?? length, (i) => comparison(this[i]) > 0)
// @decreases high - low + 1
```

The last line counts remaining candidates. Every iteration either returns
a match or reduces this nonnegative count. When it reaches zero, `low`
is the insertion point. The model checks both branches and the encoding
`-(low + 1)` of an unsuccessful search.

## What runs in CI

The [current inventory](https://github.com/glynskyi/ktx/blob/master/verification/coverage.md)
links each claim to the Dart source. The 257 public entries include
methods, functions, properties, a constructor and compatibility adapters.
The checker compares their names and rendered laws with Dartdoc and
tracks 40 internal declarations as well. A new member or an unfamiliar
implementation requires review.

| Check | What it establishes |
| --- | --- |
| Pur source checks | 297 `@law` declarations, seven `@ensures` clauses and four loop clauses. A lock file catches removals and changes. |
| Pur and the KTX models | Pur translates 16 collection implementations from Dart syntax and checks 12 clauses on arithmetic fragments. The other rules use reviewed patterns for specific Dart operations. |
| Z3 and cvc5 | Each checks 712 conditions across the models. 203 public entries have local solver checks. The other 54 reduce to operations such as record projection or calls to checked members. |
| Dafny | The sorting model terminates and preserves order, occurrences and ties. It includes the path that sorts indices before retrieving records. |

Both solvers must find the premises of each condition satisfiable and
rule out a counterexample. CI also requires them to detect 76 deliberate
implementation changes and 14 false contracts with the code unchanged.
The sorting proof has seven separate negative tests, including
taking the right-hand item first on a tie.

One example came from the faster `containsAll` in 2.2.2. A list looking
for a few items can keep a set of items still missing. Copying the
requested set with `toSet()` can preserve a custom equality relation.
Then a list containing only lowercase letters might appear to contain
`'A'`. KTX now creates a fresh set using ordinary equality for this path.
The checks include a case-insensitive set to guard against reintroducing
the error.

For `Grouping.foldWithKeyTo`, an existing key can hold a null value.
The model tracks whether a key is present separately from its value.
One negative test changes the initializer to run whenever the old value
is null. Both solvers must find the case where that would discard a
previous batch's result.

## Where the guarantees stop

The inventory covers specific properties of each member. The translation
from Dart and the models of SDK operations are reviewed by people. A
mistake in either can leave a bug undetected. The tests still run the
real Dart code, including error paths and the examples in this guide.

* Inputs are finite and stable. Collections behave like their SDK
  counterparts. Writable destinations do not alias the input.
* Callbacks return normally and leave inputs alone. Callbacks for
  `windowedTransform` and `chunkedTransform` read the temporary list only
  during the call.
* The ordering is consistent and transitive, with ties allowed. Equality
  and hashing agree. Binary search assumes the range is already sorted.
* Native indices, allocation sizes and arithmetic have to fit. Mathematical
  sums require every partial sum to fit. The models preserve the order of
  floating-point operations without proving rounding accuracy.
* String offsets count UTF-16 code units. Code-point reversal assumes
  well-formed UTF-16. Random choices are checked for valid positions only.

[Run the checks from a checkout](https://github.com/glynskyi/ktx/tree/master/verification)
or [inspect a CI run](https://github.com/glynskyi/ktx/actions/workflows/ci.yml).
Pur and the solvers are development tools. Applications using KTX do not
install them.
