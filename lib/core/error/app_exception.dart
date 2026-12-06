/// Exceptions thrown by data sources and converted to failures at the
/// repository boundary.
sealed class AppException implements Exception {
  const AppException([this.message = '']);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends AppException {
  const NetworkException([super.message]);
}

class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});

  final int? statusCode;
}

class AuthCancelledException extends AppException {
  const AuthCancelledException([super.message]);
}

class ParseException extends AppException {
  const ParseException([super.message]);
}

class CacheException extends AppException {
  const CacheException([super.message]);
}
