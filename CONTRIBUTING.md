# Contributing to KTX

## What belongs here

A function belongs in KTX when it exists in Kotlin's standard library and Dart
has no built-in for it. Kotlin names that only rename a Dart member, such as
`filter`, `all` or `drop` on an iterable, are out of scope; they are listed in
the README table "Kotlin functions that Dart already has".

String functions work on whole strings. Kotlin functions that pass each character
to a callback stay out, because Dart has no type for one character. The only
exception is `replaceFirstChar`. `ignoreCase` parameters stay out as well.

When adding a function:

- Keep Kotlin's name and semantics. Functions are eager and return a new
  collection. A variant with an `OrNull` suffix returns `null` on an empty
  collection; the variant without it throws a `StateError`.
- Dart has no overloads. Use an optional argument when the return type stays
  the same; otherwise choose one form and note the difference in the README
  section "Differences from Kotlin".
- Return pairs as records, never as a class.
- Sorting must stay stable. Use `stableSort` from
  `lib/src/collections/internal.dart`.
- Do not store elements with `add`, `map[key] =` or a plain `List.generate`:
  for records that is about 50 times slower in a native build. Use a collection
  literal or a helper from `internal.dart`; `storesRecords` there explains it.
- If the function returns a changed copy, mark it with `@useResult` from
  `lib/src/meta.dart`.
- If `package:collection` has a member with the same name, put the function in
  one of the extensions that `lib/with_collection.dart` hides, and add the name
  to that file, to the README section "Using KTX with package:collection" and to
  `tool/src/examples.dart`. Other functions of a hidden extension need a
  forwarder in `lib/src/collections/with_collection.dart`.

## Checks

```sh
dart format lib example test test_fixes tool
dart analyze --fatal-infos
dart test
dart test -p chrome # optional: the same tests compiled to JavaScript
```

Every public member needs a doc comment with a short example, and tests for
empty input, typical input and error cases. CI runs the same checks on Dart 3.8,
which is the oldest supported version, on 3.14 and on the current stable release.
Only 3.14 checks the formatting.

`test_fixes` has code for KTX 1.x and the result that `dart fix` must give for
it. After changing `lib/fix_data.yaml`, run
`dart fix --compare-to-golden` in that folder.

## Checking contracts

Use Dart 3.14 in the separate [verification package](verification/README.md).
The quick check uses the published version of [Pur](https://pub.dev/packages/pur).

```sh
cd verification
dart pub get
dart test verification_test.dart sort/sort_test.dart
```

The [full check](verification/README.md#run-all-the-checks) also runs Z3,
cvc5 and Dafny. With Z3 and cvc5 on `PATH`, run
`dart run verify.dart --check-lock --list` from `verification/` to inspect
the laws after verification. The standalone Pur CLI reports a missing
model for project-specific laws. When changing a
function, review its [contract](verification/coverage.md) and add a test
that would catch the defect. Update the rule if the implementation changed.
A new public member also needs a rule and an entry in the inventory.

## Documentation

`test/documentation_test.dart` runs every example in the library, the README,
`doc` and `example`. The comment after a statement is what `print` shows for its
result. `tool/src/examples.dart` explains the format.

Two parts of `doc` are generated:

- `doc/operators.md` comes from the doc comments. A new function needs a place in
  `sections` in `tool/src/reference.dart`.
- `doc/animations` comes from `tool/src/animations.dart`, which calls the real
  functions. Show an animation as the last line of the doc comment.

Run `dart run tool/generate.dart` after a change; a test fails when they are out
of date. `dart doc` builds the API documentation, with `doc/*.md` as its topics.

## Releasing

1. Set `version` in `pubspec.yaml` and add a section to `CHANGELOG.md`.
   Refresh `verification/pubspec.lock` and the [inventory](verification/README.md#review-a-change).
2. Merge to `master` and wait for CI, including Pur. If GitHub publishing is
   disabled on pub.dev, run `dart pub publish` from that clean commit before tagging.
3. Tag that commit with the version and push the tag:

   ```sh
   git tag -a 2.2.2 -m 2.2.2
   git push origin 2.2.2
   ```

   The "Publish to pub.dev" workflow runs tests and Pur, then uploads the
   package or checks the existing pub.dev release against the tag.
   See the comment at the top of `.github/workflows/publish.yml` for the
   one-time setup on pub.dev.
4. Create a GitHub release for the tag with the changelog section as its notes.
