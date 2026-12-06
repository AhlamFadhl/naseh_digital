import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/account/domain/repositories/account_repository.dart';

/// Changes the password. The user must sign in again, so the session ends.
class ChangePasswordUseCase {
  ChangePasswordUseCase(this._repository, this._session);

  final AccountRepository _repository;
  final SessionManager _session;

  Future<Result<void>> call({
    required String oldPassword,
    required String newPassword,
  }) async {
    final userId = _session.currentUserId;
    if (userId == null) return const FailureResult(UnauthorizedFailure());
    final result = await _repository.changePassword(
      userId: userId,
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
    if (result.isSuccess) await _session.clearSession();
    return result;
  }
}
