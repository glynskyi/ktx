/// Kotlin's scope functions, available on every value.
extension KtxScope<T> on T {
  /// Calls [block] with this value as its argument and returns its result.
  ///
  /// ```dart
  /// int.tryParse('42')?.let((it) => 'The answer is $it'); // The answer is 42
  /// int.tryParse('?')?.let((it) => 'The answer is $it'); // null
  /// ```
  ///
  /// @law calls(block) == 1 && result == block(this)
  @pragma('vm:prefer-inline')
  R let<R>(R Function(T it) block) => block(this);

  /// Calls [block] with this value as its argument and returns this value.
  ///
  /// ```dart
  /// final total = [1, 2, 3].sum.also((it) => print('total: $it')); // 6
  /// ```
  ///
  /// @law calls(block) == 1 && result == this
  @pragma('vm:prefer-inline')
  T also(void Function(T it) block) {
    block(this);
    return this;
  }

  /// Returns this value if it satisfies [predicate], or `null` otherwise.
  ///
  /// ```dart
  /// final even = 4.takeIf((it) => it.isEven); // 4
  /// ```
  ///
  /// @law result == (predicate(this) ? this : null)
  @pragma('vm:prefer-inline')
  T? takeIf(bool Function(T it) predicate) => predicate(this) ? this : null;

  /// Returns this value if it does not satisfy [predicate], or `null`
  /// otherwise.
  ///
  /// ```dart
  /// final odd = 4.takeUnless((it) => it.isEven); // null
  /// ```
  ///
  /// @law result == (predicate(this) ? null : this)
  @pragma('vm:prefer-inline')
  T? takeUnless(bool Function(T it) predicate) => predicate(this) ? null : this;
}

/// Runs [action] the given number of [times], passing the zero-based index of
/// the current iteration.
///
/// Does nothing when [times] is zero or negative.
///
/// ```dart
/// repeat(3, (index) => print('attempt $index'));
/// // attempt 0, attempt 1, attempt 2
/// ```
///
/// @law trace(action) == range(0, max(0, times))
void repeat(int times, void Function(int index) action) {
  for (var index = 0; index < times; index++) {
    action(index);
  }
}
