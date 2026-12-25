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

## What runs in CI

The [inventory for 2.2.2](https://github.com/glynskyi/ktx/blob/2.2.2/verification/coverage.md)
links each claim to the Dart source. The 242 public entries include
methods, functions, properties, a constructor and compatibility adapters.
The checker compares their names with Dartdoc and tracks 29 internal
declarations as well. A new member or an unfamiliar implementation
requires review.

| Check | What it establishes |
| --- | --- |
| Pur CLI | Seven source contracts on builders and callbacks. A lock file catches removed or changed clauses. |
| Pur and the KTX models | Pur translates 15 collection implementations from Dart syntax and checks 12 clauses on arithmetic fragments. The other rules use reviewed patterns for specific Dart operations. |
| Z3 and cvc5 | Each checks 635 conditions across the models. 193 public entries have local solver checks. The other 49 reduce to operations such as record projection or calls to checked members. |
| Dafny | The sorting model terminates and preserves order, occurrences and ties. It includes the path that sorts indices before retrieving records. |

Both solvers must find the premises of each condition satisfiable and
rule out a counterexample. CI also requires them to detect 60 deliberate
changes. The sorting proof has seven separate negative tests, including
taking the right-hand item first on a tie.

One example came from the faster `containsAll` in 2.2.2. A list looking
for a few items can keep a set of items still missing. Copying the
requested set with `toSet()` can preserve a custom equality relation.
Then a list containing only lowercase letters might appear to contain
`'A'`. KTX now creates a fresh set using ordinary equality for this path.
The checks include a case-insensitive set to guard against reintroducing
the error.

## Where the guarantees stop

The inventory covers specific properties of each member. The translation
from Dart and the models of SDK operations are reviewed by people. A
mistake in either can leave a bug undetected. The tests still run the
real Dart code, including error paths and the examples in this guide.

* Inputs are finite and stable. Collections behave like their SDK
  counterparts. Writable destinations do not alias the input.
* Callbacks return normally and leave inputs alone. The ordering is
  consistent and transitive, with ties allowed. Equality and hashing agree.
  Binary search assumes the range is already sorted.
* Native indices, allocation sizes and arithmetic have to fit. Mathematical
  sums require every partial sum to fit. The models preserve the order of
  floating-point operations without proving rounding accuracy.
* String offsets count UTF-16 code units. Code-point reversal assumes
  well-formed UTF-16. Random choices are checked for valid positions only.

[Run the checks from a checkout](https://github.com/glynskyi/ktx/tree/2.2.2/verification)
or [inspect a CI run](https://github.com/glynskyi/ktx/actions/workflows/ci.yml).
Pur and the solvers are development tools. Applications using KTX do not
install them.
