import 'package:equatable/equatable.dart';

/// Base failure class for the application
abstract class Failure extends Equatable {
  final String message;
  final String code;

  const Failure({
    required this.message,
    required this.code,
  });

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() => '[$code] $message';
}

/// Server failure
class ServerFailure extends Failure {
  const ServerFailure({
    String message = 'Server error occurred',
    String code = 'SERVER_ERROR',
  }) : super(message: message, code: code);
}

/// Network failure
class NetworkFailure extends Failure {
  const NetworkFailure({
    String message = 'Network connection error',
    String code = 'NETWORK_ERROR',
  }) : super(message: message, code: code);
}

/// Cache failure
class CacheFailure extends Failure {
  const CacheFailure({
    String message = 'Cache error occurred',
    String code = 'CACHE_ERROR',
  }) : super(message: message, code: code);
}

/// Authentication failure
class AuthFailure extends Failure {
  const AuthFailure({
    String message = 'Authentication error',
    String code = 'AUTH_ERROR',
  }) : super(message: message, code: code);
}

/// Not found failure
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    String message = 'Resource not found',
    String code = 'NOT_FOUND',
  }) : super(message: message, code: code);
}

/// Permission denied failure
class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure({
    String message = 'Permission denied',
    String code = 'PERMISSION_DENIED',
  }) : super(message: message, code: code);
}

/// Validation failure
class ValidationFailure extends Failure {
  final Map<String, String>? errors;

  const ValidationFailure({
    String message = 'Validation failed',
    String code = 'VALIDATION_ERROR',
    this.errors,
  }) : super(message: message, code: code);

  @override
  List<Object?> get props => [...super.props, errors];
}

/// Timeout failure
class TimeoutFailure extends Failure {
  const TimeoutFailure({
    String message = 'Request timed out',
    String code = 'TIMEOUT_ERROR',
  }) : super(message: message, code: code);
}

/// Cancelled operation failure
class CancelledFailure extends Failure {
  const CancelledFailure({
    String message = 'Operation cancelled',
    String code = 'CANCELLED',
  }) : super(message: message, code: code);
}

/// Already exists failure
class AlreadyExistsFailure extends Failure {
  const AlreadyExistsFailure({
    String message = 'Resource already exists',
    String code = 'ALREADY_EXISTS',
  }) : super(message: message, code: code);
}

/// Unknown/unexpected failure
class UnknownFailure extends Failure {
  const UnknownFailure({
    String message = 'An unexpected error occurred',
    String code = 'UNKNOWN_ERROR',
  }) : super(message: message, code: code);
}
