import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/strategies/auth_credential_strategy.dart';
import 'package:naseh_digital/features/auth/domain/usecases/login_user_usecase.dart';

/// Acquires credentials through a strategy, then logs in with them.
class LoginWithStrategyUseCase {
  LoginWithStrategyUseCase(this._loginUser);

  final LoginUserUseCase _loginUser;

  Future<Result<User>> call(
    AuthCredentialStrategy strategy, {
    required bool rememberMe,
  }) async {
    final credentials = await strategy.acquireCredentials();
    return switch (credentials) {
      Success(:final data) => _loginUser(data, rememberMe: rememberMe),
      FailureResult(:final failure) => FailureResult(failure),
    };
  }
}
