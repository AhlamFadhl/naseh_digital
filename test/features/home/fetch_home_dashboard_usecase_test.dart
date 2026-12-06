import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/home/domain/entities/home_dashboard.dart';
import 'package:naseh_digital/features/home/domain/repositories/home_repository.dart';
import 'package:naseh_digital/features/home/domain/usecases/fetch_home_dashboard_usecase.dart';

class _MockRepo extends Mock implements HomeRepository {}

class _MockSession extends Mock implements SessionManager {}

void main() {
  late _MockRepo repo;
  late _MockSession session;
  late FetchHomeDashboardUseCase useCase;

  const active = User(id: 1, name: 'A', email: 'a@a.com');

  setUpAll(() => registerFallbackValue(active));

  setUp(() {
    repo = _MockRepo();
    session = _MockSession();
    useCase = FetchHomeDashboardUseCase(repo, session);
    when(() => session.updateCachedUser(any())).thenAnswer((_) async {});
    when(() => session.clearSession()).thenAnswer((_) async {});
  });

  test('fails with Unauthorized when nobody is signed in', () async {
    when(() => session.currentUserId).thenReturn(null);

    final result = await useCase();

    expect((result as FailureResult).failure, isA<UnauthorizedFailure>());
    verifyNever(() => repo.fetchDashboard(any()));
  });

  test('updates the cached user when the server sends one', () async {
    when(() => session.currentUserId).thenReturn(1);
    when(() => repo.fetchDashboard(1))
        .thenAnswer((_) async => const Success(HomeDashboard(user: active)));

    final result = await useCase();

    expect(result, isA<Success<HomeDashboard>>());
    verify(() => session.updateCachedUser(active)).called(1);
  });

  test('keeps the session untouched when no user is returned', () async {
    when(() => session.currentUserId).thenReturn(1);
    when(() => repo.fetchDashboard(1))
        .thenAnswer((_) async => const Success(HomeDashboard()));

    await useCase();

    verifyNever(() => session.updateCachedUser(any()));
    verifyNever(() => session.clearSession());
  });

  test('ends the session for a suspended account', () async {
    when(() => session.currentUserId).thenReturn(1);
    when(() => repo.fetchDashboard(1)).thenAnswer(
      (_) async => Success(HomeDashboard(user: active.copyWith(isSuspended: true))),
    );

    final result = await useCase();

    expect(
      (result as FailureResult).failure,
      isA<AccountSuspendedFailure>(),
    );
    verify(() => session.clearSession()).called(1);
    verifyNever(() => session.updateCachedUser(any()));
  });

  test('propagates repository failures', () async {
    when(() => session.currentUserId).thenReturn(1);
    when(() => repo.fetchDashboard(1)).thenAnswer(
      (_) async => const FailureResult(NetworkFailure()),
    );

    final result = await useCase();

    expect((result as FailureResult).failure, const NetworkFailure());
  });
}
