import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/repositories/consultation_repository.dart';

class SendChatReplyUseCase {
  SendChatReplyUseCase(this._repository, this._session);

  final ConsultationRepository _repository;
  final SessionManager _session;

  Future<Result<void>> call({
    required Consultation consultation,
    required String text,
    List<String> imageFilePaths = const [],
    String? voiceFilePath,
  }) {
    final userId = _session.currentUserId;
    if (userId == null) {
      return Future.value(const FailureResult(UnauthorizedFailure()));
    }
    final hasVoice = voiceFilePath != null && voiceFilePath.isNotEmpty;
    if (text.trim().isEmpty && imageFilePaths.isEmpty && !hasVoice) {
      return Future.value(
        const FailureResult(ValidationFailure('الرجاء إدخال رد')),
      );
    }
    return _repository.sendReply(
      NewReply(
        consultationId: consultation.id,
        consultantId: consultation.consultantId,
        userId: userId,
        text: text,
        imageFilePaths: imageFilePaths,
        voiceFilePath: voiceFilePath,
      ),
    );
  }
}
