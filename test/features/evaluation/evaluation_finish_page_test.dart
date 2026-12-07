import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/get_evaluation_results_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/load_evaluation_questions_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/save_draft_answer_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/submit_evaluation_usecase.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/pages/evaluation_finish_page.dart';

class _MockLoad extends Mock implements LoadEvaluationQuestionsUseCase {}

class _MockSave extends Mock implements SaveDraftAnswerUseCase {}

class _MockSubmit extends Mock implements SubmitEvaluationUseCase {}

class _MockResults extends Mock implements GetEvaluationResultsUseCase {}

void main() {
  testWidgets(
      'EvaluationFinishPage ignores state updates that clear event to null',
      (tester) async {
    final load = _MockLoad();
    final save = _MockSave();
    final submit = _MockSubmit();
    final question = const EvaluationQuestion(
      id: 1,
      number: 10,
      title: 'Last question',
      groupId: 15,
      groupName: 'Group 15',
    );
    when(() => load()).thenAnswer((_) async => Success([question]));
    when(() => submit(any())).thenAnswer((_) async => const Success(0.0));

    final cubit = EvaluationCubit(
      loadQuestions: load,
      saveDraft: save,
      submitEvaluation: submit,
      getResults: _MockResults(),
    );
    addTearDown(cubit.close);

    await cubit.ensureLoaded();
    // Triggers EvaluationEventKind.openGroupFinish
    await cubit.next();

    final router = GoRouter(
      initialLocation: '/finish',
      routes: [
        GoRoute(
          path: '/finish',
          builder: (_, __) => const EvaluationFinishPage(
            groupId: 15,
            groupName: 'Group 15',
          ),
        ),
        GoRoute(
          path: '/${RouteNames.evaluationResult}',
          name: RouteNames.evaluationResult,
          builder: (_, __) => const Scaffold(body: Text('result-page')),
        ),
        GoRoute(
          path: '/${RouteNames.evaluationProgress}',
          name: RouteNames.evaluationProgress,
          builder: (_, __) => const Scaffold(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // Emits copyWith(isSubmitting: true) (event becomes null), then openResult.
    await tester.ensureVisible(find.text('النتيجة'));
    await tester.tap(find.text('النتيجة'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('result-page'), findsOneWidget);
  });
}
