/// Transport abstraction used by remote data sources.
abstract class ApiClient {
  Future<dynamic> get(String path, {Map<String, dynamic>? query});

  Future<dynamic> post(String path, {required Object data});

  Future<dynamic> put(String path, {required Map<String, dynamic> data});
}
