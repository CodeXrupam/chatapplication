import 'package:dartz/dartz.dart';
import '../errors/failures.dart';

/// Type alias for Either<Failure, T>
typedef Result<T> = Either<Failure, T>;

/// Helper extension for Result type
extension ResultExtension<T> on Result<T> {
  /// Returns true if the result is a success (Right)
  bool get isSuccess => isRight();

  /// Returns true if the result is a failure (Left)
  bool get isFailure => isLeft();

  /// Gets the success value or null
  T? get valueOrNull => fold((_) => null, (r) => r);

  /// Gets the failure or null
  Failure? get failureOrNull => fold((l) => l, (_) => null);

  /// Maps the success value
  Result<R> mapSuccess<R>(R Function(T) fn) {
    return fold(
      (failure) => Left(failure),
      (value) => Right(fn(value)),
    );
  }

  /// Executes callback on success
  Result<T> onSuccess(void Function(T) callback) {
    fold((_) => null, callback);
    return this;
  }

  /// Executes callback on failure
  Result<T> onFailure(void Function(Failure) callback) {
    fold(callback, (_) => null);
    return this;
  }
}

/// Helper functions for creating Results
Result<T> success<T>(T value) => Right(value);
Result<T> failure<T>(Failure failure) => Left(failure);
