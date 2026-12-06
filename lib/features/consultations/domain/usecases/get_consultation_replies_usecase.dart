import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/repositories/consultation_repository.dart';

/// Loads a consultation's replies, with the original question as first message.
class GetConsultationRepliesUseCase {
  GetConsultationRepliesUseCase(this._repository);

  final ConsultationRepository _repository;

  Future<Result<List<ChatReply>>> call(Consultation consultation) async {
    final result = await _repository.getReplies(consultation.id);
    return switch (result) {
      Success(:final data) => Success([questionAsReply(consultation), ...data]),
      FailureResult(:final failure) => FailureResult(failure),
    };
  }

  /// The original question, shown as the first chat message.
  ChatReply questionAsReply(Consultation consultation) {
    return ChatReply(
      id: 0,
      text: consultation.content,
      userId: consultation.userId,
      consultationId: consultation.id,
      consultantId: consultation.consultantId,
      imagePaths: consultation.imagePath.isEmpty
          ? const []
          : consultation.imagePath.split(','),
      sentAt: consultation.createdAt,
    );
  }
}
