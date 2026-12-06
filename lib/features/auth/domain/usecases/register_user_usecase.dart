import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/repositories/auth_repository.dart';

/// Registers a new user and persists the resulting session.
class RegisterUserUseCase {
  RegisterUserUseCase(this._repository, this._sessionManager);

  final AuthRepository _repository;
  final SessionManager _sessionManager;

  Future<Result<User>> call(RegisterParams params) async {
    final result = await _repository.register(params);
    if (result case Success<User>(:final data)) {
      await _sessionManager.saveSession(user: data, rememberMe: true);
    }
    return result;
  }
}
