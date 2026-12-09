import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/category_card.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/get_evaluation_results_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/load_evaluation_questions_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/save_draft_answer_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/submit_evaluation_usecase.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';

class _MockSessionManager extends Mock implements SessionManager {}

class _MockLoad extends Mock implements LoadEvaluationQuestionsUseCase {}

class _MockSave extends Mock implements SaveDraftAnswerUseCase {}

class _MockSubmit extends Mock implements SubmitEvaluationUseCase {}

class _MockResults extends Mock implements GetEvaluationResultsUseCase {}

const _legalCategory = Category(id: 5, name: 'قانونية', groupId: 6);

EvaluationCubit _buildCubit({
  Map<int, Map<int, int?>> uploadedGroups = const {},
  List<EvaluationQuestion> questions = const [
    EvaluationQuestion(
      id: 1,
      number: 1,
      title: 'G1 Q1',
      groupId: 1,
      groupName: 'التسويق',
    ),
    EvaluationQuestion(
      id: 61,
      number: 1,
      title: 'G6 Q1',
      groupId: 6,
      groupName: 'القانونية',
    ),
  ],
}) {
  final load = _MockLoad();
  when(() => load()).thenAnswer((_) async => Success(questions));
  when(() => load.readUploadedGroups()).thenReturn(uploadedGroups);
  return EvaluationCubit(
    loadQuestions: load,
    saveDraft: _MockSave(),
    submitEvaluation: _MockSubmit(),
    getResults: _MockResults(),
  );
}

Future<void> _pumpCard(
  WidgetTester tester, {
  required Category category,
  required EvaluationCubit cubit,
  void Function(Category?)? onAskOpened,
  void Function(Category?)? onConsultantsOpened,
}) {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, __) => Scaffold(
          body: Center(
            child: SizedBox(
              width: 160,
              height: 140,
              child: CategoryCard(category: category),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/${RouteNames.categoryConsultants}',
        name: RouteNames.categoryConsultants,
        builder: (_, state) {
          final extra = state.extra as Category?;
          onConsultantsOpened?.call(extra);
          return Scaffold(body: Text('consultants-${extra?.name}'));
        },
      ),
      GoRoute(
        path: '/${RouteNames.askConsultation}',
        name: RouteNames.askConsultation,
        builder: (_, state) {
          final extra = state.extra as Category?;
          onAskOpened?.call(extra);
          return Scaffold(body: Text('ask-${extra?.name}'));
        },
      ),
      GoRoute(
        path: '/${RouteNames.evaluationQuestion}',
        name: RouteNames.evaluationQuestion,
        builder: (_, __) => const Scaffold(body: Text('evaluation-question')),
      ),
      GoRoute(
        path: '/${RouteNames.evaluation}',
        name: RouteNames.evaluation,
        builder: (_, __) => const Scaffold(body: Text('evaluation-start')),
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
  late _MockSessionManager session;

  setUp(() async {
    await sl.reset();
    session = _MockSessionManager();
    when(() => session.isEvaluated).thenReturn(false);
    sl.registerSingleton<SessionManager>(session);
  });

  tearDown(() async {
    await sl.reset();
  });

  group('CategoryCard', () {
    testWidgets(
        'shows evaluation required dialog when linked group is not uploaded and jumps to group on confirm',
        (tester) async {
      final cubit = _buildCubit();
      addTearDown(cubit.close);

      await _pumpCard(tester, category: _legalCategory, cubit: cubit);
      await tester.pumpAndSettle();

      await tester.tap(find.text('قانونية'));
      await tester.pumpAndSettle();

      expect(find.text('التقييم مطلوب قبل الاستشارة'), findsOneWidget);
      expect(find.text('البدء في التقييم'), findsOneWidget);
      expect(find.text('ask-قانونية'), findsNothing);

      await tester.tap(find.text('البدء في التقييم'));
      await tester.pumpAndSettle();

      expect(find.text('evaluation-question'), findsOneWidget);
      expect(cubit.state.pendingCategory, _legalCategory);
      expect(cubit.state.current?.groupId, 6);
    });

    testWidgets(
        'opens AskConsultationPage directly when linked group is uploaded even if full evaluation is incomplete',
        (tester) async {
      final cubit = _buildCubit(uploadedGroups: const {
        6: {61: answerYes},
      });
      addTearDown(cubit.close);

      Category? opened;
      await _pumpCard(
        tester,
        category: _legalCategory,
        cubit: cubit,
        onAskOpened: (c) => opened = c,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('قانونية'));
      await tester.pumpAndSettle();

      expect(find.text('التقييم مطلوب قبل الاستشارة'), findsNothing);
      expect(find.text('ask-قانونية'), findsOneWidget);
      expect(opened, _legalCategory);
    });

    testWidgets(
        'still prompts for linked group even when SessionManager.isEvaluated is true',
        (tester) async {
      when(() => session.isEvaluated).thenReturn(true);
      final cubit = _buildCubit();
      addTearDown(cubit.close);

      await _pumpCard(tester, category: _legalCategory, cubit: cubit);
      await tester.pumpAndSettle();

      await tester.tap(find.text('قانونية'));
      await tester.pumpAndSettle();

      expect(find.text('التقييم مطلوب قبل الاستشارة'), findsOneWidget);
      expect(find.text('ask-قانونية'), findsNothing);
    });

    testWidgets(
        'falls back to SessionManager.isEvaluated when category has no linked groupId',
        (tester) async {
      when(() => session.isEvaluated).thenReturn(true);
      final cubit = _buildCubit();
      addTearDown(cubit.close);
      const unlinkedCategory = Category(id: 5, name: 'عامة');

      await _pumpCard(tester, category: unlinkedCategory, cubit: cubit);
      await tester.pumpAndSettle();

      await tester.tap(find.text('عامة'));
      await tester.pumpAndSettle();

      expect(find.text('ask-عامة'), findsOneWidget);
    });

    testWidgets(
        'opens CategoryConsultantsPage when unlocked category has linked consultants',
        (tester) async {
      final cubit = _buildCubit(uploadedGroups: const {
        6: {61: answerYes},
      });
      addTearDown(cubit.close);

      const categoryWithConsultants = Category(
        id: 5,
        name: 'قانونية',
        groupId: 6,
        consultants: [
          Consultant(id: 1, name: 'محمد عمر البان', image: 'img1.jpg'),
        ],
      );

      Category? opened;
      await _pumpCard(
        tester,
        category: categoryWithConsultants,
        cubit: cubit,
        onConsultantsOpened: (c) => opened = c,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('قانونية'));
      await tester.pumpAndSettle();

      expect(find.text('consultants-قانونية'), findsOneWidget);
      expect(opened, categoryWithConsultants);
    });
  });
}
