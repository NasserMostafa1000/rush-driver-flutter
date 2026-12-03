import 'typedefs.dart';

/// Base contract for application use cases (domain layer).
abstract interface class UseCase<Output, Params> {
  ResultFuture<Output> call(Params params);
}

/// Marker for use cases that take no parameters.
final class NoParams {
  const NoParams();
}
