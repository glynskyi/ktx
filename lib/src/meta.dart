/// A copy of the `useResult` annotation from `package:meta`.
///
/// The analyzer recognizes it by the name of the library that declares it, so
/// this copy has the same effect and KTX can stay free of dependencies. If the
/// analyzer ever stops doing that, `test/use_result_test.dart` fails the
/// analysis.
// ignore: unnecessary_library_name
library meta;

/// Marks a function that returns a changed copy, so that the analyzer reports
/// a call that ignores the result.
///
/// @law identical(useResult, const UseResult._())
const UseResult useResult = UseResult._();

/// The type of [useResult].
final class UseResult {
  /// @law constantInstance(UseResult, fields: 0)
  const UseResult._();
}
