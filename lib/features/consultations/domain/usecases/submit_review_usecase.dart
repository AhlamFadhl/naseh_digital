import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/consultations/domain/repositories/consultation_repository.dart';

class SubmitReviewUseCase {
  SubmitReviewUseCase(this._repository, this._session);

  final ConsultationRepository _repository;
  final SessionManager _session;

  Future<Result<int>> call({
    required int consultationId,
    required int rating,
  }) {
    final userId = _session.currentUserId;
    if (userId == null) {
      return Future.value(const FailureResult(UnauthorizedFailure()));
    }
    if (rating < 1 || rating > 5) {
      return Future.value(
        const FailureResult(ValidationFailure('يرجى اختيار التقييم')),
      );
    }
    return _repository.submitReview(
      consultationId: consultationId,
      userId: userId,
      rating: rating,
    );
  }
}
