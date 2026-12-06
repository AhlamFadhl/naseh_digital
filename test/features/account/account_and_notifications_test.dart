import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/services/location_lookup_service.dart';
import 'package:naseh_digital/core/state/submit_state.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/core/utils/formatters.dart';
import 'package:naseh_digital/features/account/domain/repositories/account_repository.dart';
import 'package:naseh_digital/features/account/domain/usecases/change_password_usecase.dart';
import 'package:naseh_digital/features/account/domain/usecases/update_personal_data_usecase.dart';
import 'package:naseh_digital/features/account/domain/usecases/update_project_data_usecase.dart';
import 'package:naseh_digital/features/account/presentation/cubits/project_data_cubit.dart';
import 'package:naseh_digital/features/account/presentation/cubits/project_data_state.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/home/domain/repositories/last_seen_notification_store.dart';
import 'package:naseh_digital/features/notifications/domain/entities/app_notification.dart';
import 'package:naseh_digital/features/notifications/domain/repositories/notification_repository.dart';
import 'package:naseh_digital/features/notifications/domain/usecases/get_notifications_usecase.dart';

class _MockAccountRepo extends Mock implements AccountRepository {}

class _MockSession extends Mock implements SessionManager {}

class _MockUpdateProject extends Mock implements UpdateProjectDataUseCase {}

class _MockNotificationRepo extends Mock implements NotificationRepository {}

class _MockStore extends Mock implements LastSeenNotificationStore {}

void main() {
  const user = User(id: 7, name: 'A', email: 'a@a.com');
  setUpAll(() {
    registerFallbackValue(user);
    registerFallbackValue(const ProjectInfo());
  });

  group('initialsOf', () {
    test('uses the first two words', () {
      expect(initialsOf('ali hassan saleh'), 'AH');
      expect(initialsOf('  sara  '), 'S');
      expect(initialsOf(''), '');
    });
  });

  group('account use cases', () {
    late _MockAccountRepo repo;
    late _MockSession session;

    setUp(() {
      repo = _MockAccountRepo();
      session = _MockSession();
      when(() => session.currentUserId).thenReturn(7);
      when(() => session.updateCachedUser(any())).thenAnswer((_) async {});
      when(() => session.clearSession()).thenAnswer((_) async {});
    });

    test('personal data update caches the returned user', () async {
      final updated = user.copyWith(name: 'New', evaluationResult: 3);
      when(() => repo.updatePersonalData(
            userId: 7,
            name: 'New',
            email: 'a@a.com',
            phone: '1',
            dialCode: '+967',
          )).thenAnswer((_) async => Success(updated));

      final result = await UpdatePersonalDataUseCase(repo, session)(
        name: 'New',
        email: 'a@a.com',
        phone: '1',
        dialCode: '+967',
      );

      expect(result, isA<Success<User>>());
      verify(() => session.updateCachedUser(updated)).called(1);
    });

    test('keeps the previous evaluation result when the server omits it',
        () async {
      when(() => session.currentUser)
          .thenReturn(user.copyWith(evaluationResult: 5));
      when(() => repo.updateProject(
            userId: any(named: 'userId'),
            project: any(named: 'project'),
          )).thenAnswer((_) async => const Success(user));

      await UpdateProjectDataUseCase(repo, session)(const ProjectInfo());

      verify(() => session.updateCachedUser(
          user.copyWith(evaluationResult: 5))).called(1);
    });

    test('failed update does not touch the session', () async {
      when(() => repo.updateProject(
            userId: any(named: 'userId'),
            project: any(named: 'project'),
          )).thenAnswer((_) async => const FailureResult(NetworkFailure()));

      await UpdateProjectDataUseCase(repo, session)(const ProjectInfo());

      verifyNever(() => session.updateCachedUser(any()));
    });

    test('changing the password ends the session on success only', () async {
      when(() => repo.changePassword(
            userId: 7,
            oldPassword: 'a',
            newPassword: 'b',
          )).thenAnswer((_) async => const Success(null));
      await ChangePasswordUseCase(repo, session)(
          oldPassword: 'a', newPassword: 'b');
      verify(() => session.clearSession()).called(1);

      when(() => repo.changePassword(
            userId: any(named: 'userId'),
            oldPassword: any(named: 'oldPassword'),
            newPassword: any(named: 'newPassword'),
          )).thenAnswer((_) async => const FailureResult(NetworkFailure()));
      await ChangePasswordUseCase(repo, session)(
          oldPassword: 'x', newPassword: 'y');
      verifyNever(() => session.clearSession());
    });
  });

  group('ProjectDataCubit', () {
    const lookup = LocationLookupService();
    late _MockUpdateProject update;

    setUpAll(() => registerFallbackValue(const ProjectInfo()));
    setUp(() => update = _MockUpdateProject());

    ProjectDataCubit build(ProjectInfo current) => ProjectDataCubit(
          current: current,
          updateProject: update,
          lookup: lookup,
        );

    test('starts with the saved selections and the city directorates', () {
      final aden = lookup.findCityByName('عدن')!;
      final dir = lookup.directoratesForCity(aden.id).first;
      final cubit = build(ProjectInfo(
        cityId: aden.id,
        directorateId: dir.id,
        locationId: 1,
        ageId: 1,
        typeId: 1,
      ));
      expect(cubit.state.city, aden);
      expect(cubit.state.directorate, dir);
      expect(cubit.state.directorates, lookup.directoratesForCity(aden.id));
      expect(cubit.state.isComplete, isTrue);
    });

    blocTest<ProjectDataCubit, ProjectDataState>(
      'changing the city clears the directorate',
      build: () {
        final aden = lookup.findCityByName('عدن')!;
        final dir = lookup.directoratesForCity(aden.id).first;
        return build(ProjectInfo(cityId: aden.id, directorateId: dir.id));
      },
      act: (cubit) => cubit.selectCity('صنعاء'),
      verify: (cubit) {
        expect(cubit.state.city?.name, 'صنعاء');
        expect(cubit.state.directorate, isNull);
      },
    );

    blocTest<ProjectDataCubit, ProjectDataState>(
      'submit with missing selections fails validation',
      build: () => build(const ProjectInfo()),
      act: (cubit) =>
          cubit.submit(ownerName: 'o', projectName: 'p', projectIdea: 'i'),
      verify: (cubit) {
        expect(cubit.state.submit.status, SubmitStatus.failure);
        expect(cubit.state.submit.failure, isA<ValidationFailure>());
        verifyNever(() => update(any()));
      },
    );

    blocTest<ProjectDataCubit, ProjectDataState>(
      'submit sends the project and succeeds',
      setUp: () => when(() => update(any()))
          .thenAnswer((_) async => const Success(user)),
      build: () {
        final aden = lookup.findCityByName('عدن')!;
        final dir = lookup.directoratesForCity(aden.id).first;
        return build(ProjectInfo(
          cityId: aden.id,
          directorateId: dir.id,
          locationId: 1,
          ageId: 1,
          typeId: 1,
        ));
      },
      act: (cubit) =>
          cubit.submit(ownerName: 'o', projectName: 'p', projectIdea: 'i'),
      verify: (cubit) {
        expect(cubit.state.submit.status, SubmitStatus.success);
        final sent =
            verify(() => update(captureAny())).captured.single as ProjectInfo;
        expect(sent.name, 'p');
        expect(sent.ownerName, 'o');
      },
    );
  });

  group('GetNotificationsUseCase', () {
    late _MockNotificationRepo repo;
    late _MockSession session;
    late _MockStore store;
    const items = [
      AppNotification(id: 9, title: 'a', description: ''),
      AppNotification(id: 3, title: 'b', description: ''),
    ];

    setUp(() {
      repo = _MockNotificationRepo();
      session = _MockSession();
      store = _MockStore();
      when(() => session.currentUserId).thenReturn(7);
      when(() => store.write(any())).thenAnswer((_) async {});
    });

    test('remembers the newest notification as seen', () async {
      when(() => repo.getNotifications(7))
          .thenAnswer((_) async => const Success(items));
      await GetNotificationsUseCase(repo, session, store)();
      verify(() => store.write(9)).called(1);
    });

    test('does not write for an empty list or a failure', () async {
      when(() => repo.getNotifications(7))
          .thenAnswer((_) async => const Success([]));
      await GetNotificationsUseCase(repo, session, store)();
      when(() => repo.getNotifications(7)).thenAnswer(
        (_) async => const FailureResult(NetworkFailure()),
      );
      await GetNotificationsUseCase(repo, session, store)();
      verifyNever(() => store.write(any()));
    });
  });
}
