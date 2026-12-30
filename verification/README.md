# Verify KTX with Pur

[Contracts by member](coverage.md) · [Examples and assumptions](../doc/verification.md) · [CI workflow](../.github/workflows/pur.yml)

This private development package depends on the checkout at `..` and on
[Pur 0.20.0](https://pub.dev/packages/pur/versions/0.20.0). It is excluded
from the KTX archive. The models were adapted from the
[Pur case study](https://github.com/glynskyi/pur/tree/v0.19.0/tool/ktx)
under the [MIT license](LICENSE). They track the current implementation,
including the storage paths for records.

## Run all the checks

Use Dart 3.14, Z3, [cvc5 1.5.0](https://github.com/cvc5/cvc5/releases/tag/cvc5-1.5.0)
and [Dafny 4.11.0](https://github.com/dafny-lang/dafny/releases/tag/v4.11.0)
with its bundled Z3. Put the executables on `PATH`, or set `DAFNY` to
the path of the Dafny executable. Start in the KTX repository root.

```sh
out=$(mktemp -d)
dart pub get
dart doc --output "$out/api"
cd verification
dart pub get --enforce-lockfile
dart analyze --fatal-infos
dart test verification_test.dart sort/sort_test.dart
dart run verify.dart --check-lock --dartdoc="$out/api/index.json" --out="$out/proofs"
diff -u coverage.md "$out/proofs/coverage.md"
dart run sort/check.dart --mutations --out="$out/proofs/sort"
```

CI uploads the same reports as `ktx-verification`. Open `report.json`
to see source locations, claims, dependencies, reductions and solver
inputs per member. `arithmetic.dart` contains the arithmetic fragments
checked through the Pur API. Replay the solver queries with
`z3 "$out/proofs/checks.smt2"` or
`cvc5 --incremental "$out/proofs/checks.smt2"`. Each pair of results
should be `sat` and `unsat`. For `negative.smt2` and
`false-laws.smt2` both should be `sat`.

## Try changing only a comment

In [the iterable transformations](../lib/src/collections/iterable_transform.dart),
remove `?` from the `@law` for `mapNotNull`. The law now requires a slot
for every item. The body still skips nulls. From this directory run
`dart run verify.dart` without checking the lock. The output-size proof
fails. Undo the edit and run `dart run verify.dart --check-lock --list`.

The 16 comprehension laws have independent specification and implementation
equations. For the other declarations a model matches the complete theorem
conclusion. Some conclusions are fixed, while others bind operands such as
direction, projection, empty behavior and callback count. An unsupported
change fails binding. Changes within the supported choices produce new
proof obligations. The binary search binds its three invariants and
decreasing interval length to the actual `while` statement.

The project runner supplies a trusted `LawProver` to Pur after the source
reductions, arithmetic and SMT checks pass. The lookup checks the file
path, qualified member name and source snapshot. The standalone Pur CLI
cannot discharge project laws on its own. CI checks the independent Dafny
sorting proof as a separate step.

## Read a model operation

| Operation in the comment | Meaning in this project | Proof rules |
| --- | --- | --- |
| `trace(action)`, `indexed(this)` | Ordered callback arguments, with zero-based indices when present. | [Sequences](sequences.dart) |
| `firstBest` | Keep the first winner on a tie. `by` returns the item, `project` returns its key, and `empty` specifies the empty case. | [Aggregates](aggregate.dart) |
| `lastByKey`, `orderedGroups` | Keep keys in first-insertion order. A repeated key replaces its value or appends to its group. A value transform changes what gets stored for that key. | [Maps](maps.dart) |
| `addFrequencies`, `aggregateInto`, `foldInto`, `foldByKeyInto`, `reduceInto` | Continue from the destination's values, including stored nulls. Only absent keys need an initial value. Return the same map. | [Maps](maps.dart) |
| `windows` | Starts are multiples of the positive stride. Truncate each incomplete window when partial windows are enabled, otherwise omit it. The transform consumes the range at each start, including when a queue holds the overlap. | [Bounds](bounds.dart) |
| `adjacentPairs(this).mapPairs(transform)` | Pass the previous and current elements to the transform in order. A collection of length zero or one has no pairs. | [Sequences](sequences.dart) |
| `matchOrInsertion` | On a sorted range return an equal index or encode the insertion point as `-index - 1`. | [Bounds](bounds.dart) |
| `stableSortOf` | Preserve all occurrences and the input order within every tie. `old` denotes the entry snapshot of an in-place target. | [Sorting](sorting.dart) and [Dafny](sort/Sort.dfy) |
| `onEntry` | Call once with the key as the first argument and the value as the second. | [Adapters](adapters.dart) |
| `frozenSnapshot` | The builder starts empty. Later writes through the builder alias cannot change the returned collection. | [Values](values.dart) |
| `extractSide`, `replaceSide` | Use the requested occurrence of a delimiter and the fallback if it is missing. | [Strings](strings.dart) |

## How a claim is checked

* [Source parsing](source.dart) walks every Dart file in `lib`. The
  [surface lock](surface.lock) fixes the signatures, imports, defaults
  and exports. The test suite also replaces each executable body and
  requires its rule to reject the replacement.
* [The rules](proof.dart) use Pur's collection translator where it
  supports the body. For other bodies they match the complete token
  sequence, extract implementation operands and instantiate the law. For instance,
  [the sequence model](sequences.dart) compares output length and an
  arbitrary output item after each input step. [The map model](maps.dart)
  observes presence, value and insertion order of an arbitrary key.
  `R` in the inventory means a direct reduction. A forwarder can reuse
  another result only if the checker verifies the arguments. The
  dependency graph rejects missing rules and cycles.
* [Negative controls](challenges.dart) modify source in memory. Each
  requires both solvers to refute the selected condition. Fourteen controls
  edit only specifications while keeping all executable tokens intact. A parse error
  or unknown solver result fails the check. For example, restoring
  `elements.toSet()` in the optimized `containsAll` allows a custom set
  to disagree with list equality. The corresponding runtime test uses
  a case-insensitive set.
* [The sorting translator](sort/lower.dart) binds 56 instructions to
  [the annotated model](sort/Sort.dfy). It represents each input
  occurrence by its initial index. `SortUnder` establishes preservation
  of occurrences, ordering and stability for a total preorder.
  `StableSortBy` additionally checks the selector trace. When Dart sorts
  records via an index list, the recursive call sorts integers and the
  `Gather` step projects the result back to the snapshot. The checker
  requires identical generated instructions, successful Dafny verification
  and rejection of the [sorting mutations](sort/check.dart).

Dart parsing, translation rules, invariants, the interpretation of SDK
operations and the solvers are trusted. Sorting uses mathematical indices
with separate native bounds. The local sorting rules assume lengths up
to 2³¹−1. See [the guide](../doc/verification.md#where-the-guarantees-stop)
for assumptions about callbacks, equality, numeric types and storage.

## Review a change

1. From `verification/` run `dart pub get` after changing the KTX version.
   Review the local version in `pubspec.lock`.
2. Run `dart run inventory.dart > "$out/surface.lock"` and compare it with
   `surface.lock`. Review differences before replacing the lock. For changed
   inline contracts, inspect `dart run verify.dart --list` before using
   `dart run verify.dart --write-lock`.
3. Update the relevant rule and check that a plausible fault changes the
   result. Add a regression to the Dart tests. Review the counts in
   [verify.dart](verify.dart) and [the tests](verification_test.dart)
   when adding or removing declarations.
4. Regenerate Dartdoc, rerun `verify.dart` and review the diff of the
   generated `coverage.md` before copying it here. Run the full checks.
   Include the reviewed changes in the same pull request.
