import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/more/domain/repositories/contact_repository.dart';

class SendContactMessageUseCase {
  SendContactMessageUseCase(this._repository, this._session);

  final ContactRepository _repository;
  final SessionManager _session;

  Future<Result<void>> call({required String title, required String content}) {
    final userId = _session.currentUserId;
    if (userId == null) {
      return Future.value(const FailureResult(UnauthorizedFailure()));
    }
    return _repository.sendMessage(
      userId: userId,
      title: title,
      content: content,
    );
  }
}
