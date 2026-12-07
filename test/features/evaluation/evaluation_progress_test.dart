import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/services/evaluation_scoring.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/get_evaluation_results_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/load_evaluation_questions_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/save_draft_answer_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/submit_evaluation_usecase.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/pages/evaluation_progress_page.dart';

class _MockLoad extends Mock implements LoadEvaluationQuestionsUseCase {}

class _MockSave extends Mock implements SaveDraftAnswerUseCase {}

class _MockSubmit extends Mock implements SubmitEvaluationUseCase {}

class _MockResults extends Mock implements GetEvaluationResultsUseCase {}

EvaluationQuestion _q(
  int id,
  int number,
  int group, {
  int? answer,
  bool? isAnswered,
}) =>
    EvaluationQuestion(
      id: id,
      number: number,
      title: 't$id',
      groupId: group,
      groupName: 'g$group',
      answer: answer,
      isAnswered: isAnswered,
    );

/// Group 1: 2 of 3 answered (one of them "not applicable").
/// Group 2: 2 of 2 answered.
final _questions = [
  _q(1, 1, 1, answer: answerYes),
  _q(2, 2, 1, isAnswered: true),
  _q(3, 3, 1),
  _q(4, 1, 2, answer: answerNo),
  _q(5, 2, 2, answer: answerYes),
];

EvaluationCubit _buildCubit(
  List<EvaluationQuestion> questions, {
  _MockSave? save,
}) {
  final load = _MockLoad();
  final saveMock = save ?? _MockSave();
  when(() => load()).thenAnswer((_) async => Success(questions));
  when(() => saveMock(
        questionId: any(named: 'questionId'),
        answer: any(named: 'answer'),
      )).thenAnswer((_) async {});
  return EvaluationCubit(
    loadQuestions: load,
    saveDraft: saveMock,
    submitEvaluation: _MockSubmit(),
    getResults: _MockResults(),
  );
}

Future<void> _pumpProgressPage(WidgetTester tester, EvaluationCubit cubit) {
  final router = GoRouter(
    initialLocation: '/${RouteNames.evaluationProgress}',
    routes: [
      GoRoute(
        path: '/${RouteNames.evaluationProgress}',
        name: RouteNames.evaluationProgress,
        builder: (_, __) => const EvaluationProgressPage(),
      ),
      GoRoute(
        path: '/${RouteNames.evaluationQuestion}',
        name: RouteNames.evaluationQuestion,
        builder: (_, __) => const Scaffold(body: Text('question-page')),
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

void main() {
  group('when building an evaluation question', () {
    group('given it has an answer value', () {
      test('should be answered', () {
        expect(_q(1, 1, 1, answer: answerNo).isAnswered, isTrue);
      });
    });

    group('given it has no answer value', () {
      test('should not be answered', () {
        expect(_q(1, 1, 1).isAnswered, isFalse);
      });
    });

    group('given the user picks "not applicable"', () {
      test('should be answered with a null answer', () {
        final picked = _q(1, 1, 1).withAnswer(null);

        expect(picked.answer, isNull);
        expect(picked.isAnswered, isTrue);
      });
    });
  });

  group('when computing groups progress', () {
    group('given questions from two groups', () {
      test('should count answered and total questions per group', () {
        final progress = EvaluationScoring.groupsProgress(_questions);

        expect(progress, const [
          EvaluationGroupProgress(
            groupId: 1,
            groupName: 'g1',
            answeredCount: 2,
            totalCount: 3,
          ),
          EvaluationGroupProgress(
            groupId: 2,
            groupName: 'g2',
            answeredCount: 2,
            totalCount: 2,
          ),
        ]);
        expect(progress.first.isComplete, isFalse);
        expect(progress.last.isComplete, isTrue);
      });
    });

    group('given no questions', () {
      test('should return an empty list', () {
        expect(EvaluationScoring.groupsProgress(const []), isEmpty);
      });
    });
  });

  group('when the user presses next', () {
    group('given the current question was never touched', () {
      test('should advance while leaving it unanswered and unsaved', () async {
        final save = _MockSave();
        final cubit = _buildCubit([_q(1, 1, 1), _q(2, 2, 1)], save: save);
        addTearDown(cubit.close);
        await cubit.ensureLoaded();

        await cubit.next();

        expect(cubit.state.index, 1);
        expect(cubit.state.questions.first.isAnswered, isFalse);
        expect(cubit.state.questions.first.answer, isNull);
        expect(cubit.state.answeredCount, 0);
        verifyNever(() => save(
              questionId: any(named: 'questionId'),
              answer: any(named: 'answer'),
            ));
      });
    });

    group('given the user explicitly picks "not applicable"', () {
      test('should save null draft, mark answered, and advance', () async {
        final save = _MockSave();
        final cubit = _buildCubit([_q(1, 1, 1), _q(2, 2, 1)], save: save);
        addTearDown(cubit.close);
        await cubit.ensureLoaded();

        cubit.selectAnswer(null);
        await cubit.next();

        expect(cubit.state.index, 1);
        expect(cubit.state.questions.first.isAnswered, isTrue);
        expect(cubit.state.questions.first.answer, isNull);
        expect(cubit.state.answeredCount, 1);
        verify(() => save(questionId: 1, answer: null)).called(1);
      });
    });
  });

  group('when the user jumps to a group', () {
    group('given the group has an unanswered question', () {
      test('should move to its first unanswered question', () async {
        final cubit = _buildCubit(_questions);
        addTearDown(cubit.close);
        await cubit.ensureLoaded();

        final moved = cubit.goToGroup(1);

        expect(moved, isTrue);
        expect(cubit.state.current?.id, 3);
      });
    });

    group('given the whole group is answered', () {
      test('should move to its first question', () async {
        final cubit = _buildCubit(_questions);
        addTearDown(cubit.close);
        await cubit.ensureLoaded();

        cubit.goToGroup(2);

        expect(cubit.state.current?.id, 4);
      });
    });

    group('given the group does not exist', () {
      test('should stay on the current question', () async {
        final cubit = _buildCubit(_questions);
        addTearDown(cubit.close);
        await cubit.ensureLoaded();

        final moved = cubit.goToGroup(99);

        expect(moved, isFalse);
        expect(cubit.state.index, 0);
      });
    });
  });

  group('when the evaluation progress page opens', () {
    group('given the questions are loaded', () {
      testWidgets('should show the overall and per-group answered counts', (
        tester,
      ) async {
        final cubit = _buildCubit(_questions);
        addTearDown(cubit.close);

        await _pumpProgressPage(tester, cubit);
        await tester.pumpAndSettle();

        expect(find.text('  4  '), findsOneWidget);
        expect(find.text('من 5 سؤال'), findsOneWidget);
        expect(find.text('g1'), findsOneWidget);
        expect(find.text('3/2'), findsOneWidget);
        expect(find.text('g2'), findsOneWidget);
        expect(find.text('2/2'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      });
    });

    group('given the user taps an unfinished group', () {
      testWidgets('should open the question page on that group', (
        tester,
      ) async {
        final cubit = _buildCubit(_questions);
        addTearDown(cubit.close);
        await _pumpProgressPage(tester, cubit);
        await tester.pumpAndSettle();

        await tester.tap(find.text('g1'));
        await tester.pumpAndSettle();

        expect(find.text('question-page'), findsOneWidget);
        expect(cubit.state.current?.id, 3);
      });
    });
  });
}
