import 'package:equatable/equatable.dart';

/// Base exception class for the application
abstract class AppException extends Equatable implements Exception {
  final String message;
  final String code;
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    required this.code,
    this.stackTrace,
  });

  @override
  List<Object?> get props => [message, code, stackTrace];

  @override
  String toString() => '[$code] $message';
}

/// Server-related exceptions
class ServerException extends AppException {
  const ServerException({
    String message = 'Server error occurred',
    String code = 'SERVER_ERROR',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Network-related exceptions
class NetworkException extends AppException {
  const NetworkException({
    String message = 'Network connection error',
    String code = 'NETWORK_ERROR',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Cache-related exceptions
class CacheException extends AppException {
  const CacheException({
    String message = 'Cache error occurred',
    String code = 'CACHE_ERROR',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Authentication-related exceptions
class AuthException extends AppException {
  const AuthException({
    String message = 'Authentication error',
    String code = 'AUTH_ERROR',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Not found exceptions
class NotFoundException extends AppException {
  const NotFoundException({
    String message = 'Resource not found',
    String code = 'NOT_FOUND',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Permission denied exceptions
class PermissionDeniedException extends AppException {
  const PermissionDeniedException({
    String message = 'Permission denied',
    String code = 'PERMISSION_DENIED',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Validation exceptions
class ValidationException extends AppException {
  final Map<String, String>? errors;

  const ValidationException({
    String message = 'Validation failed',
    String code = 'VALIDATION_ERROR',
    this.errors,
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);

  @override
  List<Object?> get props => [...super.props, errors];
}

/// Timeout exceptions
class TimeoutException extends AppException {
  const TimeoutException({
    String message = 'Request timed out',
    String code = 'TIMEOUT_ERROR',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Cancelled operation exceptions
class CancelledException extends AppException {
  const CancelledException({
    String message = 'Operation cancelled',
    String code = 'CANCELLED',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Already exists exceptions
class AlreadyExistsException extends AppException {
  const AlreadyExistsException({
    String message = 'Resource already exists',
    String code = 'ALREADY_EXISTS',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Unknown/unexpected exceptions
class UnknownException extends AppException {
  const UnknownException({
    String message = 'An unexpected error occurred',
    String code = 'UNKNOWN_ERROR',
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

/// Firebase-specific exceptions
class FirebaseException extends AppException {
  final String? plugin;

  const FirebaseException({
    required String message,
    required String code,
    this.plugin,
    StackTrace? stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);

  @override
  List<Object?> get props => [...super.props, plugin];
}
