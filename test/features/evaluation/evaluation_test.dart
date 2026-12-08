import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';
import 'package:naseh_digital/features/evaluation/domain/services/evaluation_scoring.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/get_evaluation_results_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/load_evaluation_questions_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/save_draft_answer_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/submit_evaluation_usecase.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_state.dart';

class _MockRepo extends Mock implements EvaluationRepository {}

class _MockDrafts extends Mock implements EvaluationDraftStore {}

class _MockSession extends Mock implements SessionManager {}

class _MockLoad extends Mock implements LoadEvaluationQuestionsUseCase {}

class _MockSave extends Mock implements SaveDraftAnswerUseCase {}

class _MockSubmit extends Mock implements SubmitEvaluationUseCase {}

class _MockResults extends Mock implements GetEvaluationResultsUseCase {}

EvaluationQuestion q(int id, int number, int group, {int? answer}) =>
    EvaluationQuestion(
      id: id,
      number: number,
      title: 't$id',
      groupId: group,
      groupName: 'g$group',
      answer: answer,
    );

void main() {
  group('EvaluationScoring', () {
    final questions = [
      q(1, 1, 1, answer: 1),
      q(2, 2, 1, answer: 0),
      q(3, 3, 1),
      q(4, 1, 2, answer: 1),
    ];

    test('groupScore sums answers of one group, null counts as 0', () {
      expect(EvaluationScoring.groupScore(questions, 1), 1);
      expect(EvaluationScoring.groupScore(questions, 2), 1);
      expect(EvaluationScoring.groupScore(questions, 3), 0);
    });

    test('totalScore sums everything', () {
      expect(EvaluationScoring.totalScore(questions), 2.0);
    });

    test('remainingGroups', () {
      expect(EvaluationScoring.remainingGroups(5), 10);
      expect(EvaluationScoring.remainingGroups(15), 0);
    });
  });

  group('LoadEvaluationQuestionsUseCase', () {
    test('restores drafts only for unanswered questions', () async {
      final repo = _MockRepo();
      final drafts = _MockDrafts();
      when(() => repo.fetchQuestions()).thenAnswer(
        (_) async => Success([q(1, 1, 1), q(2, 2, 1, answer: 0), q(3, 3, 1)]),
      );
      when(() => drafts.readAnswers()).thenReturn({1: 1, 2: 1});

      final result = await LoadEvaluationQuestionsUseCase(repo, drafts)();

      final list = (result as Success<List<EvaluationQuestion>>).data;
      expect(list.map((e) => e.answer), [1, 0, null]);
    });

    test('propagates failures', () async {
      final repo = _MockRepo();
      when(() => repo.fetchQuestions()).thenAnswer(
        (_) async => const FailureResult(NetworkFailure()),
      );
      final result =
          await LoadEvaluationQuestionsUseCase(repo, _MockDrafts())();
      expect(result, isA<FailureResult<List<EvaluationQuestion>>>());
    });
  });

  group('SubmitEvaluationUseCase', () {
    late _MockRepo repo;
    late _MockDrafts drafts;
    late _MockSession session;
    const user = User(id: 7, name: 'A', email: 'a@a.com');
    final questions = [q(1, 1, 1, answer: 1), q(2, 2, 1, answer: 1)];

    setUpAll(() => registerFallbackValue(user));

    setUp(() {
      repo = _MockRepo();
      drafts = _MockDrafts();
      session = _MockSession();
      when(() => session.currentUserId).thenReturn(7);
      when(() => session.currentUser).thenReturn(user);
      when(() => session.updateCachedUser(any())).thenAnswer((_) async {});
      when(() => drafts.clear()).thenAnswer((_) async {});
      when(() => drafts.saveAnswer(any(), any())).thenAnswer((_) async {});
      when(() => drafts.markGroupUploaded(any(), any()))
          .thenAnswer((_) async {});
      when(() => drafts.readUploadedGroups()).thenReturn(const {});
    });

    test('sends answers and total, clears drafts, stores the score', () async {
      when(() => repo.submit(
            userId: 7,
            answers: {1: 1, 2: 1},
            total: 2.0,
          )).thenAnswer((_) async => const Success(null));

      final result =
          await SubmitEvaluationUseCase(repo, drafts, session)(questions);

      expect((result as Success<double>).data, 2.0);
      verify(() => drafts.clear()).called(1);
      verify(() => session.updateCachedUser(
          user.copyWith(evaluationResult: 2.0))).called(1);
    });

    test('keeps drafts when submitting fails', () async {
      when(() => repo.submit(
            userId: any(named: 'userId'),
            answers: any(named: 'answers'),
            total: any(named: 'total'),
          )).thenAnswer((_) async => const FailureResult(NetworkFailure()));

      final result =
          await SubmitEvaluationUseCase(repo, drafts, session)(questions);

      expect(result, isA<FailureResult<double>>());
      verifyNever(() => drafts.clear());
    });

    test('requires a signed-in user', () async {
      when(() => session.currentUserId).thenReturn(null);
      final result =
          await SubmitEvaluationUseCase(repo, drafts, session)(questions);
      expect((result as FailureResult).failure, isA<UnauthorizedFailure>());
    });

    test('submitGroup sends only target group, marks uploaded, keeps drafts',
        () async {
      final twoGroups = [
        q(1, 1, 1, answer: 1),
        q(2, 2, 1, answer: 0),
        q(3, 1, 2, answer: 1),
      ];
      when(() => repo.submit(
            userId: 7,
            answers: {1: 1, 2: 0},
            total: 2.0,
            isUpdate: false,
          )).thenAnswer((_) async => const Success(null));

      final result = await SubmitEvaluationUseCase(repo, drafts, session)
          .submitGroup(groupId: 1, allQuestions: twoGroups);

      expect((result as Success<Map<int, int?>>).data, {1: 1, 2: 0});
      verify(() => drafts.markGroupUploaded(1, {1: 1, 2: 0})).called(1);
      verifyNever(() => drafts.clear());
      // Not all groups uploaded yet -> do not mark user as fully evaluated.
      verifyNever(() => session.updateCachedUser(any()));
    });

    test('submitGroup updates cached user once all groups are uploaded',
        () async {
      final twoGroups = [
        q(1, 1, 1, answer: 1),
        q(2, 1, 2, answer: 1),
      ];
      when(() => drafts.readUploadedGroups()).thenReturn(const {
        1: {1: 1},
      });
      when(() => repo.submit(
            userId: 7,
            answers: {2: 1},
            total: 2.0,
            isUpdate: false,
          )).thenAnswer((_) async => const Success(null));

      final result = await SubmitEvaluationUseCase(repo, drafts, session)
          .submitGroup(groupId: 2, allQuestions: twoGroups);

      expect(result, isA<Success<Map<int, int?>>>());
      verify(() => session.updateCachedUser(
            user.copyWith(evaluationResult: 2.0),
          )).called(1);
    });
  });

  group('EvaluationCubit', () {
    late _MockLoad load;
    late _MockSave save;
    late _MockSubmit submit;
    late _MockResults results;

    final questions = [
      for (var i = 1; i <= 10; i++) q(i, i, 1),
      q(11, 10, 2),
    ];

    setUp(() {
      load = _MockLoad();
      save = _MockSave();
      submit = _MockSubmit();
      results = _MockResults();
      when(() => load()).thenAnswer((_) async => Success(questions));
      when(() => load.readUploadedGroups()).thenReturn(const {});
      when(() => save(
            questionId: any(named: 'questionId'),
            answer: any(named: 'answer'),
          )).thenAnswer((_) async {});
      when(() => submit.submitGroup(
            groupId: any(named: 'groupId'),
            allQuestions: any(named: 'allQuestions'),
            isUpdate: any(named: 'isUpdate'),
          )).thenAnswer((invocation) async {
        final gid = invocation.namedArguments[#groupId] as int;
        final all =
            invocation.namedArguments[#allQuestions] as List<EvaluationQuestion>;
        return Success({
          for (final item in all.where((e) => e.groupId == gid))
            item.id: item.answer,
        });
      });
    });

    EvaluationCubit build() => EvaluationCubit(
          loadQuestions: load,
          saveDraft: save,
          submitEvaluation: submit,
          getResults: results,
        );

    blocTest<EvaluationCubit, EvaluationState>(
      'ensureLoaded loads once',
      build: build,
      act: (cubit) async {
        await cubit.ensureLoaded();
        await cubit.ensureLoaded();
      },
      verify: (cubit) {
        expect(cubit.state.loadStatus, EvaluationLoadStatus.ready);
        expect(cubit.state.questions.length, 11);
        verify(() => load()).called(1);
      },
    );

    blocTest<EvaluationCubit, EvaluationState>(
      'selectAnswer updates only the current question',
      build: build,
      act: (cubit) async {
        await cubit.ensureLoaded();
        cubit.selectAnswer(1);
      },
      verify: (cubit) {
        expect(cubit.state.questions[0].answer, 1);
        expect(cubit.state.questions[1].answer, isNull);
      },
    );

    blocTest<EvaluationCubit, EvaluationState>(
      'next saves the draft and advances inside a group',
      build: build,
      act: (cubit) async {
        await cubit.ensureLoaded();
        cubit.selectAnswer(0);
        await cubit.next();
      },
      verify: (cubit) {
        expect(cubit.state.index, 1);
        expect(cubit.state.event, isNull);
        verify(() => save(questionId: 1, answer: 0)).called(1);
      },
    );

    blocTest<EvaluationCubit, EvaluationState>(
      'next on the 10th question asks to show the group summary',
      build: build,
      act: (cubit) async {
        await cubit.ensureLoaded();
        for (var i = 0; i < 10; i++) {
          await cubit.next();
        }
      },
      verify: (cubit) {
        expect(cubit.state.index, 9);
        expect(cubit.state.event?.kind, EvaluationEventKind.openGroupFinish);
        expect(cubit.state.event?.groupId, 1);
        expect(cubit.state.event?.groupName, 'g1');
      },
    );

    blocTest<EvaluationCubit, EvaluationState>(
      'continueFromFinish uploads finished group and moves on, previous goes back',
      build: build,
      act: (cubit) async {
        await cubit.ensureLoaded();
        for (var i = 0; i < 10; i++) {
          cubit.selectAnswer(answerYes);
          await cubit.next();
        }
        await cubit.continueFromFinish();
        expect(cubit.state.index, 10);
        expect(cubit.state.event?.kind, EvaluationEventKind.openQuestion);
        expect(cubit.state.groupUploadStatus(1), GroupUploadStatus.uploaded);
        cubit.previousFromFinish();
      },
      verify: (cubit) {
        expect(cubit.state.index, 9);
        verify(() => submit.submitGroup(
              groupId: 1,
              allQuestions: any(named: 'allQuestions'),
              isUpdate: false,
            )).called(1);
      },
    );

    blocTest<EvaluationCubit, EvaluationState>(
      'editing a saved group marks it modified and allows re-upload',
      build: build,
      act: (cubit) async {
        await cubit.ensureLoaded();
        for (var i = 0; i < 10; i++) {
          cubit.selectAnswer(answerYes);
          await cubit.next();
        }
        await cubit.submitGroup(1);
        expect(cubit.state.groupUploadStatus(1), GroupUploadStatus.uploaded);

        cubit.selectAnswer(answerNo);
        expect(cubit.state.groupUploadStatus(1), GroupUploadStatus.modified);

        await cubit.submitGroup(1);
      },
      verify: (cubit) {
        expect(cubit.state.groupUploadStatus(1), GroupUploadStatus.uploaded);
        verify(() => submit.submitGroup(
              groupId: 1,
              allQuestions: any(named: 'allQuestions'),
              isUpdate: true,
            )).called(1);
      },
    );

    blocTest<EvaluationCubit, EvaluationState>(
      'on the last question continueFromFinish submits group and opens the result',
      build: build,
      act: (cubit) async {
        await cubit.ensureLoaded();
        for (var i = 0; i < 10; i++) {
          cubit.selectAnswer(answerYes);
          await cubit.next();
        }
        await cubit.continueFromFinish();
        cubit.selectAnswer(answerYes);
        await cubit.next();
        await cubit.continueFromFinish();
      },
      verify: (cubit) {
        expect(cubit.state.isSubmitting, isFalse);
        expect(cubit.state.event?.kind, EvaluationEventKind.openResult);
        verify(() => submit.submitGroup(
              groupId: 2,
              allQuestions: any(named: 'allQuestions'),
              isUpdate: false,
            )).called(1);
      },
    );

    blocTest<EvaluationCubit, EvaluationState>(
      'submit failure raises submitFailed and blocks advancing',
      setUp: () => when(() => submit.submitGroup(
            groupId: any(named: 'groupId'),
            allQuestions: any(named: 'allQuestions'),
            isUpdate: any(named: 'isUpdate'),
          )).thenAnswer(
        (_) async => const FailureResult(NetworkFailure()),
      ),
      build: build,
      act: (cubit) async {
        await cubit.ensureLoaded();
        for (var i = 0; i < 10; i++) {
          cubit.selectAnswer(answerYes);
          await cubit.next();
        }
        await cubit.continueFromFinish();
      },
      verify: (cubit) {
        expect(cubit.state.index, 9);
        expect(cubit.state.event?.kind, EvaluationEventKind.submitFailed);
        expect(cubit.state.failure, const NetworkFailure());
      },
    );

    blocTest<EvaluationCubit, EvaluationState>(
      'loadResults stores the groups',
      setUp: () => when(() => results()).thenAnswer(
        (_) async => const Success([
          EvaluationGroupResult(id: 1, name: 'g', score: 4),
        ]),
      ),
      build: build,
      act: (cubit) => cubit.loadResults(),
      verify: (cubit) {
        expect(cubit.state.resultsStatus, ResultsStatus.loaded);
        expect(cubit.state.groupResults.single.score, 4);
      },
    );
  });
}
