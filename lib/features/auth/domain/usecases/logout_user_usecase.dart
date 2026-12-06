import 'package:naseh_digital/core/storage/session_manager.dart';

class LogoutUserUseCase {
  LogoutUserUseCase(this._sessionManager);

  final SessionManager _sessionManager;

  Future<void> call() => _sessionManager.clearSession();
}
