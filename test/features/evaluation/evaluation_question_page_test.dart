import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/widgets/my_checkbox.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/get_evaluation_results_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/load_evaluation_questions_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/save_draft_answer_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/submit_evaluation_usecase.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/pages/evaluation_question_page.dart';

class _MockLoad extends Mock implements LoadEvaluationQuestionsUseCase {}

class _MockSave extends Mock implements SaveDraftAnswerUseCase {}

class _MockSubmit extends Mock implements SubmitEvaluationUseCase {}

class _MockResults extends Mock implements GetEvaluationResultsUseCase {}

EvaluationQuestion _question(
  int id,
  int number, {
  int? answer,
  bool? isAnswered,
}) =>
    EvaluationQuestion(
      id: id,
      number: number,
      title: 'Question $id',
      groupId: 1,
      groupName: 'Group 1',
      answer: answer,
      isAnswered: isAnswered,
    );

EvaluationCubit _buildCubit(List<EvaluationQuestion> questions) {
  final load = _MockLoad();
  final save = _MockSave();
  when(() => load()).thenAnswer((_) async => Success(questions));
  when(() => load.readUploadedGroups()).thenReturn(const {});
  when(() => save(
        questionId: any(named: 'questionId'),
        answer: any(named: 'answer'),
      )).thenAnswer((_) async {});
  return EvaluationCubit(
    loadQuestions: load,
    saveDraft: save,
    submitEvaluation: _MockSubmit(),
    getResults: _MockResults(),
  );
}

Future<void> _pumpQuestionPage(WidgetTester tester, EvaluationCubit cubit) {
  final router = GoRouter(
    initialLocation: '/${RouteNames.evaluationQuestion}',
    routes: [
      GoRoute(
        path: '/${RouteNames.evaluationQuestion}',
        name: RouteNames.evaluationQuestion,
        builder: (_, __) => const EvaluationQuestionPage(),
      ),
      GoRoute(
        path: '/${RouteNames.evaluationProgress}',
        name: RouteNames.evaluationProgress,
        builder: (_, __) => const Scaffold(),
      ),
      GoRoute(
        path: '/${RouteNames.home}',
        name: RouteNames.home,
        builder: (_, __) => const Scaffold(),
      ),
    ],
  );
  addTearDown(router.dispose);
  return tester.pumpWidget(
    BlocProvider.value(
      value: cubit,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
}

MyCheckbox _checkboxFor(WidgetTester tester, String label) {
  return tester.widget<MyCheckbox>(
    find.byWidgetPredicate((w) => w is MyCheckbox && w.label == label),
  );
}

void main() {
  group('EvaluationQuestionPage', () {
    testWidgets('leaves all options unchecked by default for unanswered question',
        (tester) async {
      final cubit = _buildCubit([_question(1, 1), _question(2, 2)]);
      addTearDown(cubit.close);
      await cubit.ensureLoaded();

      await _pumpQuestionPage(tester, cubit);
      await tester.pumpAndSettle();

      expect(_checkboxFor(tester, 'نعم').value, isFalse);
      expect(_checkboxFor(tester, 'لا').value, isFalse);
      expect(_checkboxFor(tester, 'لا ينطبق').value, isFalse);
    });

    testWidgets('allows advancing to next question without selecting an answer',
        (tester) async {
      final cubit = _buildCubit([_question(1, 1), _question(2, 2)]);
      addTearDown(cubit.close);
      await cubit.ensureLoaded();

      await _pumpQuestionPage(tester, cubit);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('التالي'));
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();

      expect(find.text('Question 2'), findsOneWidget);
      expect(cubit.state.index, 1);
      expect(cubit.state.questions[0].isAnswered, isFalse);
      expect(cubit.state.questions[0].answer, isNull);
    });

    testWidgets('checks "لا ينطبق" only when explicitly selected',
        (tester) async {
      final cubit = _buildCubit([_question(1, 1), _question(2, 2)]);
      addTearDown(cubit.close);
      await cubit.ensureLoaded();

      await _pumpQuestionPage(tester, cubit);
      await tester.pumpAndSettle();

      final naCheckbox = find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is MyCheckbox && w.label == 'لا ينطبق',
        ),
        matching: find.byType(Checkbox),
      );
      await tester.tap(naCheckbox);
      await tester.pumpAndSettle();

      expect(_checkboxFor(tester, 'نعم').value, isFalse);
      expect(_checkboxFor(tester, 'لا').value, isFalse);
      expect(_checkboxFor(tester, 'لا ينطبق').value, isTrue);
      expect(cubit.state.questions[0].isAnswered, isTrue);
      expect(cubit.state.questions[0].answer, isNull);
    });

    testWidgets(
        'openGroupForCategory loads lazily and jumps to target group first unanswered question',
        (tester) async {
      final questions = [
        const EvaluationQuestion(
          id: 1,
          number: 1,
          title: 'G1 Q1',
          groupId: 1,
          groupName: 'Group 1',
        ),
        const EvaluationQuestion(
          id: 2,
          number: 1,
          title: 'G6 Q1',
          groupId: 6,
          groupName: 'القانونية',
          answer: answerYes,
        ),
        const EvaluationQuestion(
          id: 3,
          number: 2,
          title: 'G6 Q2',
          groupId: 6,
          groupName: 'القانونية',
        ),
      ];
      final cubit = _buildCubit(questions);
      addTearDown(cubit.close);

      await cubit.openGroupForCategory(
        const Category(id: 5, name: 'قانونية', groupId: 6),
      );
      await _pumpQuestionPage(tester, cubit);
      await tester.pumpAndSettle();

      expect(find.text('G6 Q2'), findsOneWidget);
      expect(cubit.state.current?.groupId, 6);
      expect(cubit.state.pendingCategory?.id, 5);
    });
  });
}
