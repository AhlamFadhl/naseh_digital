import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/home/domain/entities/home_dashboard.dart';
import 'package:naseh_digital/features/home/domain/repositories/home_repository.dart';

/// Loads the dashboard and syncs the refreshed user into the session.
/// A suspended account ends the session and yields [AccountSuspendedFailure].
class FetchHomeDashboardUseCase {
  FetchHomeDashboardUseCase(this._repository, this._session);

  final HomeRepository _repository;
  final SessionManager _session;

  Future<Result<HomeDashboard>> call() async {
    final userId = _session.currentUserId;
    if (userId == null) {
      return const FailureResult(UnauthorizedFailure());
    }
    final result = await _repository.fetchDashboard(userId);
    return switch (result) {
      Success(:final data) => _applyUser(data),
      FailureResult() => result,
    };
  }

  Future<Result<HomeDashboard>> _applyUser(HomeDashboard dashboard) async {
    final user = dashboard.user;
    if (user == null) return Success(dashboard);
    if (user.isSuspended) return _endSession();
    await _session.updateCachedUser(user);
    return Success(dashboard);
  }

  Future<Result<HomeDashboard>> _endSession() async {
    await _session.clearSession();
    return const FailureResult(AccountSuspendedFailure());
  }
}
