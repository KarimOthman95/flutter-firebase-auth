/// Error types surfaced to the UI (docs/architecture.md § 5).
///
/// data-layer repositories catch Firebase exceptions and throw a [Failure];
/// Cubits catch it and emit an error state with a safe message.
sealed class Failure implements Exception {
  const Failure(this.message);

  /// Safe to show to the user.
  final String message;
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class AiFailure extends Failure {
  const AiFailure(super.message);
}
