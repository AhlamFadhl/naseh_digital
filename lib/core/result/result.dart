import 'package:naseh_digital/core/error/app_failure.dart';

/// Either a successful value or a typed [AppFailure].
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is FailureResult<T>;

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) {
    final self = this;
    return switch (self) {
      Success<T>() => onSuccess(self.data),
      FailureResult<T>() => onFailure(self.failure),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final AppFailure failure;
}
