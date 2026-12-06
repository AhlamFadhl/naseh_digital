import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/repositories/auth_repository.dart';
import 'package:naseh_digital/features/auth/domain/usecases/login_user_usecase.dart';

class _MockRepository extends Mock implements AuthRepository {}

class _MockSession extends Mock implements SessionManager {}

void main() {
  late _MockRepository repository;
  late _MockSession session;
  late LoginUserUseCase useCase;

  const credentials = LoginCredentials(email: 'a@a.com', password: 'p');
  const activeUser = User(id: 1, name: 'A', email: 'a@a.com');

  setUpAll(() {
    registerFallbackValue(activeUser);
  });

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    useCase = LoginUserUseCase(repository, session);
    when(
      () => session.saveSession(
        user: any(named: 'user'),
        rememberMe: any(named: 'rememberMe'),
        token: any(named: 'token'),
      ),
    ).thenAnswer((_) async {});
  });

  test('saves session and returns user for an active account', () async {
    when(
      () => repository.login(credentials),
    ).thenAnswer((_) async => const Success(activeUser));

    final result = await useCase(credentials, rememberMe: true);

    expect(result, isA<Success<User>>());
    verify(
      () => session.saveSession(user: activeUser, rememberMe: true),
    ).called(1);
  });

  test('rejects suspended accounts without saving the session', () async {
    final suspended = activeUser.copyWith(isSuspended: true);
    when(
      () => repository.login(credentials),
    ).thenAnswer((_) async => Success(suspended));

    final result = await useCase(credentials, rememberMe: true);

    expect(
      (result as FailureResult<User>).failure,
      isA<AccountSuspendedFailure>(),
    );
    verifyNever(
      () => session.saveSession(
        user: any(named: 'user'),
        rememberMe: any(named: 'rememberMe'),
      ),
    );
  });

  test('propagates repository failures without saving', () async {
    when(
      () => repository.login(credentials),
    ).thenAnswer((_) async => const FailureResult(NetworkFailure()));

    final result = await useCase(credentials, rememberMe: false);

    expect((result as FailureResult<User>).failure, const NetworkFailure());
    verifyNever(
      () => session.saveSession(
        user: any(named: 'user'),
        rememberMe: any(named: 'rememberMe'),
      ),
    );
  });
}
