import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';

class SaveDraftAnswerUseCase {
  SaveDraftAnswerUseCase(this._drafts);

  final EvaluationDraftStore _drafts;

  Future<void> call({required int questionId, required int? answer}) =>
      _drafts.saveAnswer(questionId, answer);
}
