/// Kotlin's scope functions, available on every value.
extension KtxScope<T> on T {
  /// Calls [block] with this value as its argument and returns its result.
  ///
  /// ```dart
  /// final length = name?.let((it) => it.length);
  /// ```
  @pragma('vm:prefer-inline')
  R let<R>(R Function(T it) block) => block(this);

  /// Calls [block] with this value as its argument and returns this value.
  ///
  /// ```dart
  /// final user = loadUser().also((it) => log('loaded ${it.name}'));
  /// ```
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
  @pragma('vm:prefer-inline')
  T? takeIf(bool Function(T it) predicate) => predicate(this) ? this : null;

  /// Returns this value if it does not satisfy [predicate], or `null`
  /// otherwise.
  ///
  /// ```dart
  /// final odd = 4.takeUnless((it) => it.isEven); // null
  /// ```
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
/// ```
void repeat(int times, void Function(int index) action) {
  for (var index = 0; index < times; index++) {
    action(index);
  }
}
