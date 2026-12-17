/// A value that is either a success or a failure – used by repositories so
/// features never have to catch raw exceptions.
///
/// Use with a switch:
///   switch (result) {
///     case Success(:final value): ...
///     case Failure(:final message): ...
///   }
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.message, {this.statusCode});

  /// Human-readable, safe to show in the UI.
  final String message;

  /// HTTP-style code when the failure came from the backend (401, 403, 404…).
  final int? statusCode;

  @override
  String toString() => 'Failure($statusCode, $message)';
}
