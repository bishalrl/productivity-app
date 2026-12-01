sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is ResultFailure<T>;

  T? get valueOrNull => switch (this) {
        Success(:final value) => value,
        ResultFailure() => null,
      };

  String? get errorOrNull => switch (this) {
        Success() => null,
        ResultFailure(:final message) => message,
      };

  R when<R>({
    required R Function(T value) success,
    required R Function(String message) failure,
  }) {
    return switch (this) {
      Success(:final value) => success(value),
      ResultFailure(:final message) => failure(message),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class ResultFailure<T> extends Result<T> {
  const ResultFailure(this.message);
  final String message;
}
