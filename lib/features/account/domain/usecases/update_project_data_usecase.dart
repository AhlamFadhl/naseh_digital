import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/account/domain/repositories/account_repository.dart';
import 'package:naseh_digital/features/account/domain/usecases/update_personal_data_usecase.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';

class UpdateProjectDataUseCase {
  UpdateProjectDataUseCase(this._repository, this._session);

  final AccountRepository _repository;
  final SessionManager _session;

  Future<Result<User>> call(ProjectInfo project) async {
    final userId = _session.currentUserId;
    if (userId == null) return const FailureResult(UnauthorizedFailure());
    final result = await _repository.updateProject(
      userId: userId,
      project: project,
    );
    if (result case Success(:final data)) {
      await cacheUpdatedUser(_session, data);
    }
    return result;
  }
}
