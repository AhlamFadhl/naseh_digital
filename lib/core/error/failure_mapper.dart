import 'package:dio/dio.dart';
import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/error/app_failure.dart';

/// Translates any thrown error into an [AppFailure].
class FailureMapper {
  const FailureMapper();

  AppFailure mapError(Object error) {
    return switch (error) {
      DioException() => _mapDioException(error),
      NetworkException() => const NetworkFailure(),
      ServerException() =>
        ServerFailure(error.message, statusCode: error.statusCode),
      AuthCancelledException() => const CancelledFailure(),
      CacheException() => const CacheFailure(),
      _ => const UnknownFailure(),
    };
  }

  AppFailure _mapDioException(DioException error) {
    if (error.error is NetworkException) return const NetworkFailure();
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const TimeoutFailure(),
      DioExceptionType.connectionError => const NetworkFailure(),
      _ => _mapResponseError(error),
    };
  }

  AppFailure _mapResponseError(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode == 401) return const UnauthorizedFailure();
    final message = _extractServerMessage(error.response?.data);
    if (message.isEmpty) return const UnknownFailure();
    return ServerFailure(message, statusCode: statusCode);
  }

  String _extractServerMessage(dynamic data) {
    if (data is! Map) return '';
    final message = data['message'];
    if (message is String) return message;
    if (message is Map) return _joinValidationErrors(message);
    return '';
  }

  String _joinValidationErrors(Map errors) {
    final lines = <String>[];
    for (final value in errors.values) {
      if (value is List) lines.addAll(value.map((e) => e.toString()));
    }
    return lines.join('\n');
  }
}
