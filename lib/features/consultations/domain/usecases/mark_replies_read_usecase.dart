import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/consultations/domain/repositories/consultation_repository.dart';

class MarkRepliesReadUseCase {
  MarkRepliesReadUseCase(this._repository);

  final ConsultationRepository _repository;

  Future<Result<void>> call(int consultationId) =>
      _repository.markRepliesRead(consultationId);
}
