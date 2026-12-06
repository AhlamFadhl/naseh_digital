import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/result/result.dart';

/// Wraps repository calls: returns [Success] or a mapped [FailureResult].
mixin RepositoryGuard {
  FailureMapper get failureMapper;

  Future<Result<T>> guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (error) {
      return FailureResult(failureMapper.mapError(error));
    }
  }

  Future<Result<void>> guardVoid(Future<void> Function() action) {
    return guard<void>(() async {
      await action();
    });
  }
}
