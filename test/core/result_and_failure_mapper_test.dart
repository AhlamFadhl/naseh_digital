import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/result/result.dart';

DioException _dio(DioExceptionType type, {int? status, dynamic data}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null
        ? null
        : Response(requestOptions: options, statusCode: status, data: data),
  );
}

void main() {
  group('Result.fold', () {
    test('calls onSuccess for Success', () {
      const Result<int> result = Success(2);
      expect(result.fold(onSuccess: (d) => d * 2, onFailure: (_) => -1), 4);
    });

    test('calls onFailure for FailureResult', () {
      const Result<int> result = FailureResult(NetworkFailure());
      expect(
        result.fold(onSuccess: (_) => 'ok', onFailure: (f) => f.message),
        const NetworkFailure().message,
      );
    });
  });

  group('FailureMapper', () {
    const mapper = FailureMapper();

    test('maps NetworkException', () {
      expect(mapper.mapError(const NetworkException()), isA<NetworkFailure>());
    });

    test('maps timeouts', () {
      final e = _dio(DioExceptionType.connectionTimeout);
      expect(mapper.mapError(e), isA<TimeoutFailure>());
    });

    test('maps connection error', () {
      final e = _dio(DioExceptionType.connectionError);
      expect(mapper.mapError(e), isA<NetworkFailure>());
    });

    test('maps 401 to UnauthorizedFailure', () {
      final e = _dio(DioExceptionType.badResponse, status: 401);
      expect(mapper.mapError(e), isA<UnauthorizedFailure>());
    });

    test('maps 500 with string message', () {
      final e = _dio(
        DioExceptionType.badResponse,
        status: 500,
        data: {'message': 'boom'},
      );
      expect(
        mapper.mapError(e),
        const ServerFailure('boom', statusCode: 500),
      );
    });

    test('maps 422 with validation map', () {
      final e = _dio(
        DioExceptionType.badResponse,
        status: 422,
        data: {
          'message': {
            'email': ['bad email'],
            'pass': ['short'],
          },
        },
      );
      final failure = mapper.mapError(e) as ServerFailure;
      expect(failure.message, 'bad email\nshort');
    });

    test('maps ServerException', () {
      final failure = mapper.mapError(const ServerException('no'));
      expect(failure, const ServerFailure('no'));
    });

    test('maps unknown errors', () {
      expect(mapper.mapError(StateError('x')), isA<UnknownFailure>());
    });
  });
}
