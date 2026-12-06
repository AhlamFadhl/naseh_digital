import 'package:equatable/equatable.dart';

/// Answer values stored for a question.
/// `null` means "not applicable".
const int answerYes = 0;
const int answerNo = 1;

class EvaluationQuestion extends Equatable {
  /// [isAnswered] defaults to `answer != null`. Pass it explicitly when a
  /// "not applicable" (`null`) answer was really chosen by the user.
  const EvaluationQuestion({
    required this.id,
    required this.number,
    required this.title,
    required this.groupId,
    required this.groupName,
    this.answer,
    bool? isAnswered,
  }) : isAnswered = isAnswered ?? answer != null;

  final int id;

  /// Position inside its group (1..10).
  final int number;
  final String title;
  final int groupId;
  final String groupName;
  final int? answer;

  /// Whether the user has answered this question (including "not applicable").
  final bool isAnswered;

  /// Returns an answered copy with the given [answer] (which may be `null`).
  EvaluationQuestion withAnswer(int? answer) {
    return EvaluationQuestion(
      id: id,
      number: number,
      title: title,
      groupId: groupId,
      groupName: groupName,
      answer: answer,
      isAnswered: true,
    );
  }

  @override
  List<Object?> get props =>
      [id, number, title, groupId, groupName, answer, isAnswered];
}

/// How many questions of one group are answered.
class EvaluationGroupProgress extends Equatable {
  const EvaluationGroupProgress({
    required this.groupId,
    required this.groupName,
    required this.answeredCount,
    required this.totalCount,
  });

  final int groupId;
  final String groupName;
  final int answeredCount;
  final int totalCount;

  bool get isComplete => totalCount > 0 && answeredCount == totalCount;

  double get ratio => totalCount == 0 ? 0 : answeredCount / totalCount;

  @override
  List<Object?> get props => [groupId, groupName, answeredCount, totalCount];
}

class EvaluationGroupResult extends Equatable {
  const EvaluationGroupResult({
    required this.id,
    required this.name,
    required this.score,
  });

  final int id;
  final String name;
  final int score;

  @override
  List<Object?> get props => [id, name, score];
}
