import 'package:naseh_digital/core/error/app_exception.dart';

/// Validates a backend envelope `{status: 1, ...}` and returns it.
/// Throws [ParseException] for malformed data and [ServerException] when the
/// backend reports `status != 1`.
Map<String, dynamic> ensureApiSuccess(dynamic data) {
  if (data is! Map<String, dynamic>) {
    throw const ParseException('Unexpected response format');
  }
  if (data['status'] == 1) return data;
  throw ServerException('${data['message'] ?? 'حدث خطأ'}');
}

/// Returns [data] as a list of JSON objects or throws [ParseException].
List<Map<String, dynamic>> ensureJsonList(dynamic data) {
  if (data is! List) throw const ParseException('Expected a list response');
  return data.cast<Map<String, dynamic>>();
}

/// Returns the list under [key] of an envelope like `{key: [...]}`.
/// A bare list is accepted too. Throws [ParseException] otherwise.
List<Map<String, dynamic>> ensureJsonListAt(dynamic data, String key) {
  if (data is Map) return ensureJsonList(data[key]);
  return ensureJsonList(data);
}
