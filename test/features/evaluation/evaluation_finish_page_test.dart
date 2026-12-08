import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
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
      answer: answerYes,
    );
    when(() => load()).thenAnswer((_) async => Success([question]));
    when(() => load.readUploadedGroups()).thenReturn(const {});
    when(
      () => save(
        questionId: any(named: 'questionId'),
        answer: any(named: 'answer'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => submit.submitGroup(
        groupId: 15,
        allQuestions: any(named: 'allQuestions'),
        isUpdate: false,
      ),
    ).thenAnswer((_) async => const Success({1: answerYes}));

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

  testWidgets(
      'EvaluationFinishPage uploads non-last group and shows re-save label when modified',
      (tester) async {
    final load = _MockLoad();
    final save = _MockSave();
    final submit = _MockSubmit();
    final questions = [
      const EvaluationQuestion(
        id: 1,
        number: 10,
        title: 'G1 Q10',
        groupId: 1,
        groupName: 'Group 1',
        answer: answerYes,
      ),
      const EvaluationQuestion(
        id: 2,
        number: 1,
        title: 'G2 Q1',
        groupId: 2,
        groupName: 'Group 2',
      ),
    ];
    when(() => load()).thenAnswer((_) async => Success(questions));
    when(() => load.readUploadedGroups()).thenReturn(const {
      1: {1: answerNo},
    });
    when(
      () => submit.submitGroup(
        groupId: 1,
        allQuestions: any(named: 'allQuestions'),
        isUpdate: true,
      ),
    ).thenAnswer((_) async => const Success({1: answerYes}));
    when(
      () => save(
        questionId: any(named: 'questionId'),
        answer: any(named: 'answer'),
      ),
    ).thenAnswer((_) async {});

    final cubit = EvaluationCubit(
      loadQuestions: load,
      saveDraft: save,
      submitEvaluation: submit,
      getResults: _MockResults(),
    );
    addTearDown(cubit.close);

    await cubit.ensureLoaded();
    await cubit.next();

    final router = GoRouter(
      initialLocation: '/finish',
      routes: [
        GoRoute(
          path: '/finish',
          builder: (_, __) => const EvaluationFinishPage(
            groupId: 1,
            groupName: 'Group 1',
          ),
        ),
        GoRoute(
          path: '/${RouteNames.evaluationQuestion}',
          name: RouteNames.evaluationQuestion,
          builder: (_, __) => const Scaffold(body: Text('question-page')),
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

    expect(find.text('تم التعديل - يحتاج إعادة حفظ'), findsOneWidget);
    expect(find.text('إعادة الحفظ والمتابعة'), findsOneWidget);

    await tester.ensureVisible(find.text('إعادة الحفظ والمتابعة'));
    await tester.tap(find.text('إعادة الحفظ والمتابعة'));
    await tester.pumpAndSettle();

    expect(find.text('question-page'), findsOneWidget);
    verify(
      () => submit.submitGroup(
        groupId: 1,
        allQuestions: any(named: 'allQuestions'),
        isUpdate: true,
      ),
    ).called(1);
  });

  testWidgets(
      'EvaluationFinishPage uploads pending category group and opens AskConsultation',
      (tester) async {
    final load = _MockLoad();
    final save = _MockSave();
    final submit = _MockSubmit();
    const legalCategory = Category(id: 5, name: 'قانونية', groupId: 6);
    final questions = [
      const EvaluationQuestion(
        id: 1,
        number: 10,
        title: 'G1 Q10',
        groupId: 1,
        groupName: 'Group 1',
      ),
      const EvaluationQuestion(
        id: 60,
        number: 10,
        title: 'G6 Q10',
        groupId: 6,
        groupName: 'القانونية',
        answer: answerYes,
      ),
    ];
    when(() => load()).thenAnswer((_) async => Success(questions));
    when(() => load.readUploadedGroups()).thenReturn(const {});
    when(
      () => save(
        questionId: any(named: 'questionId'),
        answer: any(named: 'answer'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => submit.submitGroup(
        groupId: 6,
        allQuestions: any(named: 'allQuestions'),
        isUpdate: false,
      ),
    ).thenAnswer((_) async => const Success({60: answerYes}));

    final cubit = EvaluationCubit(
      loadQuestions: load,
      saveDraft: save,
      submitEvaluation: submit,
      getResults: _MockResults(),
    );
    addTearDown(cubit.close);

    await cubit.openGroupForCategory(legalCategory);
    await cubit.next();

    Category? openedCategory;
    final router = GoRouter(
      initialLocation: '/finish',
      routes: [
        GoRoute(
          path: '/finish',
          builder: (_, __) => const EvaluationFinishPage(
            groupId: 6,
            groupName: 'القانونية',
          ),
        ),
        GoRoute(
          path: '/${RouteNames.askConsultation}',
          name: RouteNames.askConsultation,
          builder: (_, state) {
            openedCategory = state.extra as Category?;
            return Scaffold(body: Text('ask-${openedCategory?.name}'));
          },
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

    expect(find.text('حفظ والانتقال للاستشارة'), findsOneWidget);

    await tester.ensureVisible(find.text('حفظ والانتقال للاستشارة'));
    await tester.tap(find.text('حفظ والانتقال للاستشارة'));
    await tester.pumpAndSettle();

    expect(find.text('ask-قانونية'), findsOneWidget);
    expect(openedCategory, legalCategory);
    expect(cubit.state.pendingCategory, isNull);
    verify(
      () => submit.submitGroup(
        groupId: 6,
        allQuestions: any(named: 'allQuestions'),
        isUpdate: false,
      ),
    ).called(1);
  });

  testWidgets(
      'EvaluationFinishPage blocks saving when group has unanswered questions and resumes them',
      (tester) async {
    final load = _MockLoad();
    final save = _MockSave();
    final submit = _MockSubmit();
    final questions = [
      const EvaluationQuestion(
        id: 1,
        number: 1,
        title: 'G1 Q1',
        groupId: 1,
        groupName: 'Group 1',
      ),
      const EvaluationQuestion(
        id: 10,
        number: 10,
        title: 'G1 Q10',
        groupId: 1,
        groupName: 'Group 1',
        answer: answerYes,
      ),
    ];
    when(() => load()).thenAnswer((_) async => Success(questions));
    when(() => load.readUploadedGroups()).thenReturn(const {});
    when(
      () => save(
        questionId: any(named: 'questionId'),
        answer: any(named: 'answer'),
      ),
    ).thenAnswer((_) async {});

    final cubit = EvaluationCubit(
      loadQuestions: load,
      saveDraft: save,
      submitEvaluation: submit,
      getResults: _MockResults(),
    );
    addTearDown(cubit.close);

    await cubit.ensureLoaded();
    await cubit.next(); // skip Q1
    await cubit.next(); // finish Q10

    final router = GoRouter(
      initialLocation: '/finish',
      routes: [
        GoRoute(
          path: '/finish',
          builder: (_, __) => const EvaluationFinishPage(
            groupId: 1,
            groupName: 'Group 1',
          ),
        ),
        GoRoute(
          path: '/${RouteNames.evaluationQuestion}',
          name: RouteNames.evaluationQuestion,
          builder: (_, __) => const Scaffold(body: Text('question-page')),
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

    expect(find.text('استكمال الأسئلة المتبقية'), findsOneWidget);
    expect(find.text('حفظ والمتابعة'), findsNothing);

    final submitted = await cubit.submitGroup(1);
    expect(submitted, isFalse);
    verifyNever(
      () => submit.submitGroup(
        groupId: any(named: 'groupId'),
        allQuestions: any(named: 'allQuestions'),
        isUpdate: any(named: 'isUpdate'),
      ),
    );

    await tester.ensureVisible(find.text('استكمال الأسئلة المتبقية'));
    await tester.tap(find.text('استكمال الأسئلة المتبقية'));
    await tester.pumpAndSettle();

    expect(find.text('question-page'), findsOneWidget);
    expect(cubit.state.current?.id, 1);
  });
}
