/// Result type for clean error handling
/// Represents either a success with data or a failure with an error message
sealed class Result<T> {
  const Result();

  /// Check if this result is a success
  bool get isSuccess => this is Success<T>;

  /// Check if this result is a failure
  bool get isFailure => this is Failure<T>;

  /// Get the data if success, null otherwise
  T? get data => switch (this) {
    Success(data: final d) => d,
    Failure() => null,
  };

  /// Get the error message if failure, null otherwise
  String? get error => switch (this) {
    Success() => null,
    Failure(error: final e) => e,
  };

  /// Map over the result, transforming success values
  Result<R> map<R>(R Function(T) transform) {
    return switch (this) {
      Success(data: final d) => Success(transform(d)),
      Failure(error: final e) => Failure(e),
    };
  }

  /// Execute a function based on the result type
  R when<R>({
    required R Function(T data) success,
    required R Function(String error) failure,
  }) {
    return switch (this) {
      Success(data: final d) => success(d),
      Failure(error: final e) => failure(e),
    };
  }
}

/// Success result containing data
final class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);

  @override
  String toString() => 'Success($data)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Success<T> && other.data == data;

  @override
  int get hashCode => data.hashCode;
}

/// Failure result containing error message
final class Failure<T> extends Result<T> {
  final String error;

  const Failure(this.error);

  @override
  String toString() => 'Failure($error)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Failure<T> && other.error == error;

  @override
  int get hashCode => error.hashCode;
}
