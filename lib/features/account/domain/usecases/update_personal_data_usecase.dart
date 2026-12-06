import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/account/domain/repositories/account_repository.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';

/// Stores a refreshed [User] in the session, keeping the evaluation result
/// when the server response omits it.
Future<void> cacheUpdatedUser(SessionManager session, User updated) {
  final previous = session.currentUser?.evaluationResult;
  final merged = updated.evaluationResult == null
      ? updated.copyWith(evaluationResult: previous)
      : updated;
  return session.updateCachedUser(merged);
}

class UpdatePersonalDataUseCase {
  UpdatePersonalDataUseCase(this._repository, this._session);

  final AccountRepository _repository;
  final SessionManager _session;

  Future<Result<User>> call({
    required String name,
    required String email,
    required String phone,
    required String dialCode,
  }) async {
    final userId = _session.currentUserId;
    if (userId == null) return const FailureResult(UnauthorizedFailure());
    final result = await _repository.updatePersonalData(
      userId: userId,
      name: name,
      email: email,
      phone: phone,
      dialCode: dialCode,
    );
    if (result case Success(:final data)) {
      await cacheUpdatedUser(_session, data);
    }
    return result;
  }
}
