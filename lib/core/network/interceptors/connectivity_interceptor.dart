import 'package:dio/dio.dart';
import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/network/network_info.dart';

/// Rejects requests immediately when the device is offline.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this._networkInfo);

  final NetworkInfo _networkInfo;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (await _networkInfo.isConnected) return handler.next(options);
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: const NetworkException(),
      ),
    );
  }
}
