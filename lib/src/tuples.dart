/// A pair of two values, as in Kotlin's `Pair`.
///
/// In Dart this is the record type `(A, B)`, so a pair has value equality,
/// prints as `(a, b)` and can be destructured:
///
/// ```dart
/// final Pair<String, int> age = ('age', 42);
/// final (name, value) = age;
/// age.first; // age
/// ```
typedef Pair<A, B> = (A, B);

/// A triple of three values, as in Kotlin's `Triple`.
///
/// In Dart this is the record type `(A, B, C)`.
///
/// ```dart
/// final Triple<String, int, bool> row = ('age', 42, true);
/// row.third; // true
/// ```
typedef Triple<A, B, C> = (A, B, C);

/// Kotlin-style accessors for two-element records.
extension KtxPair<A, B> on (A, B) {
  /// The first value, the same as `$1`.
  ///
  /// ```dart
  /// ('age', 42).first; // age
  /// ```
  ///
  /// @law result == this.$1
  A get first => $1;

  /// The second value, the same as `$2`.
  ///
  /// ```dart
  /// ('age', 42).second; // 42
  /// ```
  ///
  /// @law result == this.$2
  B get second => $2;
}

/// Kotlin-style accessors for three-element records.
extension KtxTriple<A, B, C> on (A, B, C) {
  /// The first value, the same as `$1`.
  ///
  /// ```dart
  /// ('age', 42, true).first; // age
  /// ```
  ///
  /// @law result == this.$1
  A get first => $1;

  /// The second value, the same as `$2`.
  ///
  /// ```dart
  /// ('age', 42, true).second; // 42
  /// ```
  ///
  /// @law result == this.$2
  B get second => $2;

  /// The third value, the same as `$3`.
  ///
  /// ```dart
  /// ('age', 42, true).third; // true
  /// ```
  ///
  /// @law result == this.$3
  C get third => $3;
}

/// Conversion of a pair whose values share a type.
extension KtxPairToList<T> on (T, T) {
  /// Returns a list with both values of this pair.
  ///
  /// ```dart
  /// (1, 2).toList(); // [1, 2]
  /// ```
  ///
  /// @law `result == [$1, $2]`
  List<T> toList() => [$1, $2];
}

/// Conversion of a triple whose values share a type.
extension KtxTripleToList<T> on (T, T, T) {
  /// Returns a list with all three values of this triple.
  ///
  /// ```dart
  /// (1, 2, 3).toList(); // [1, 2, 3]
  /// ```
  ///
  /// @law `result == [$1, $2, $3]`
  List<T> toList() => [$1, $2, $3];
}

/// Kotlin's `to` infix function.
extension KtxTo<A> on A {
  /// Creates a pair from this value and [that].
  ///
  /// The record literal `(a, b)` does the same; `to` reads well in chains.
  ///
  /// ```dart
  /// 'age'.to(42); // (age, 42)
  /// ```
  ///
  /// @law result == (this, that)
  (A, B) to<B>(B that) => (this, that);
}
