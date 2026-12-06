import 'package:dio/dio.dart';

/// Attaches standard headers per request (never mutates shared options).
class AuthHeaderInterceptor extends Interceptor {
  AuthHeaderInterceptor({this.language = 'ar', this.tokenProvider});

  final String language;
  final String? Function()? tokenProvider;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.addAll(_buildHeaders());
    handler.next(options);
  }

  Map<String, String> _buildHeaders() => {
        'lang': language,
        'Authorization': tokenProvider?.call() ?? '',
        'Content-Type': 'application/json',
      };
}
