import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/data/strategies/google_auth_strategy.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/strategies/auth_credential_strategy.dart';
import 'package:naseh_digital/features/auth/domain/usecases/login_with_strategy_usecase.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/login_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/login_state.dart';

class _MockLoginWithStrategy extends Mock implements LoginWithStrategyUseCase {}

class _MockGoogle extends Mock implements GoogleAuthStrategy {}

class _FakeStrategy extends Fake implements AuthCredentialStrategy {}

void main() {
  late _MockLoginWithStrategy loginWithStrategy;
  late _MockGoogle google;

  const user = User(id: 1, name: 'A', email: 'a@a.com');

  setUpAll(() => registerFallbackValue(_FakeStrategy()));

  setUp(() {
    loginWithStrategy = _MockLoginWithStrategy();
    google = _MockGoogle();
  });

  LoginCubit build() =>
      LoginCubit(loginWithStrategy: loginWithStrategy, googleStrategy: google);

  blocTest<LoginCubit, LoginState>(
    'toggleRememberMe updates the flag',
    build: build,
    act: (cubit) => cubit.toggleRememberMe(true),
    expect: () => [const LoginState(rememberMe: true)],
  );

  blocTest<LoginCubit, LoginState>(
    'loginWithEmail emits loading then success',
    setUp: () {
      when(() => loginWithStrategy(any(), rememberMe: false))
          .thenAnswer((_) async => const Success(user));
    },
    build: build,
    act: (cubit) => cubit.loginWithEmail(email: 'a@a.com', password: 'p'),
    expect: () => [
      const LoginState(status: LoginStatus.loading),
      const LoginState(status: LoginStatus.success, user: user),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'loginWithEmail emits failure with the failure object',
    setUp: () {
      when(() => loginWithStrategy(any(), rememberMe: false)).thenAnswer(
        (_) async => const FailureResult(AccountSuspendedFailure()),
      );
    },
    build: build,
    act: (cubit) => cubit.loginWithEmail(email: 'a@a.com', password: 'p'),
    expect: () => [
      const LoginState(status: LoginStatus.loading),
      const LoginState(
        status: LoginStatus.failure,
        failure: AccountSuspendedFailure(),
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'loginWithGoogle always remembers the user',
    setUp: () {
      when(() => loginWithStrategy(google, rememberMe: true))
          .thenAnswer((_) async => const Success(user));
    },
    build: build,
    act: (cubit) => cubit.loginWithGoogle(),
    verify: (_) =>
        verify(() => loginWithStrategy(google, rememberMe: true)).called(1),
  );
}
