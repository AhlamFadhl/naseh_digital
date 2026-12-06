import 'package:dio/dio.dart';
import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/network/api_client.dart';

/// [ApiClient] backed by Dio. Only HTTP 200 responses are accepted.
class DioApiClient implements ApiClient {
  DioApiClient(this._dio);

  final Dio _dio;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    return _unwrap(await _dio.get(path, queryParameters: query));
  }

  @override
  Future<dynamic> post(String path, {required Object data}) async {
    return _unwrap(await _dio.post(path, data: data));
  }

  @override
  Future<dynamic> put(String path, {required Map<String, dynamic> data}) async {
    return _unwrap(await _dio.put(path, data: data));
  }

  dynamic _unwrap(Response response) {
    if (response.statusCode == 200) return response.data;
    throw ServerException(
      'خطأ: ${response.statusCode}',
      statusCode: response.statusCode,
    );
  }
}
