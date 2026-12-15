/// Base type for errors the application expects and can explain to the user.
class AppException implements Exception {
  const AppException(this.message, {this.cause});

  /// Human-readable, non-sensitive description.
  final String message;

  /// Underlying error for diagnostics only. Never show it to the user.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Input failed domain validation. [fieldErrors] maps field name -> message.
class ValidationException extends AppException {
  const ValidationException(this.fieldErrors) : super('Validation failed.');

  final Map<String, String> fieldErrors;
}

/// The requested record does not exist (or was deleted).
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// The local database rejected or failed an operation.
class PersistenceException extends AppException {
  const PersistenceException(super.message, {super.cause});
}

/// Converts any error into a message that is safe to show to the user.
String userMessageFor(Object error) {
  if (error is ValidationException) {
    return error.fieldErrors.values.join(' ');
  }
  if (error is AppException) {
    return error.message;
  }
  return 'Something went wrong. Please try again.';
}
