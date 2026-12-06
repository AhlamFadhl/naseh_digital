import 'package:dio/dio.dart';
import 'package:naseh_digital/core/network/app_config.dart';

/// Builds a fully configured [Dio] instance.
abstract final class DioFactory {
  static Dio create({
    required AppConfig config,
    required List<Interceptor> interceptors,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        receiveDataWhenStatusError: true,
      ),
    );
    dio.interceptors.addAll(interceptors);
    return dio;
  }
}
