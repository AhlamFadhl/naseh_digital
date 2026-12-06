import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/repositories/auth_repository.dart';

/// Logs a user in and persists the session. Suspended accounts are rejected.
class LoginUserUseCase {
  LoginUserUseCase(this._repository, this._sessionManager);

  final AuthRepository _repository;
  final SessionManager _sessionManager;

  Future<Result<User>> call(
    LoginCredentials credentials, {
    required bool rememberMe,
  }) async {
    final result = await _repository.login(credentials);
    return switch (result) {
      Success<User>(:final data) => _completeLogin(data, rememberMe),
      FailureResult<User>() => result,
    };
  }

  Future<Result<User>> _completeLogin(User user, bool rememberMe) async {
    if (user.isSuspended) {
      return const FailureResult(AccountSuspendedFailure());
    }
    await _sessionManager.saveSession(user: user, rememberMe: rememberMe);
    return Success(user);
  }
}
