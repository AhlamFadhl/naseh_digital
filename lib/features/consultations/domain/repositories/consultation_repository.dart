import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';

abstract class ConsultationRepository {
  Future<Result<List<Category>>> getCategories();

  Future<Result<List<Consultation>>> getUserConsultations(int userId);

  Future<Result<List<ChatReply>>> getReplies(int consultationId);

  Future<Result<void>> markRepliesRead(int consultationId);

  Future<Result<void>> sendReply(NewReply reply);

  Future<Result<void>> setFavorite({
    required int consultationId,
    required int userId,
    required bool isFavorite,
  });

  /// Returns the stored rating.
  Future<Result<int>> submitReview({
    required int consultationId,
    required int userId,
    required int rating,
  });

  Future<Result<void>> createConsultation(NewConsultation consultation);
}
