import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/repositories/consultation_repository.dart';

class CreateConsultationUseCase {
  CreateConsultationUseCase(this._repository, this._session);

  final ConsultationRepository _repository;
  final SessionManager _session;

  Future<Result<void>> call({
    required Category category,
    required String title,
    required String content,
    int consultantId = 0,
    List<String> imageFilePaths = const [],
  }) {
    final userId = _session.currentUserId;
    if (userId == null) {
      return Future.value(const FailureResult(UnauthorizedFailure()));
    }
    return _repository.createConsultation(
      NewConsultation(
        userId: userId,
        categoryId: category.id,
        title: title,
        content: content,
        consultantId: consultantId,
        imageFilePaths: imageFilePaths,
      ),
    );
  }
}
