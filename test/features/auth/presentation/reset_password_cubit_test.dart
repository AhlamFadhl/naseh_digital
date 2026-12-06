import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/usecases/send_verification_code_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/set_new_password_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/reset_password_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/reset_password_state.dart';

class _MockSend extends Mock implements SendVerificationCodeUseCase {}

class _MockVerify extends Mock implements VerifyResetCodeUseCase {}

class _MockSet extends Mock implements SetNewPasswordUseCase {}

void main() {
  late _MockSend send;
  late _MockVerify verifyUseCase;
  late _MockSet setPassword;

  const failure = ServerFailure('bad');

  setUp(() {
    send = _MockSend();
    verifyUseCase = _MockVerify();
    setPassword = _MockSet();
  });

  ResetPasswordCubit build() => ResetPasswordCubit(
        sendVerificationCode: send,
        verifyResetCode: verifyUseCase,
        setNewPassword: setPassword,
      );

  const sendLoading = ResetPasswordState(
    step: ResetPasswordStep.sendCode,
    status: ResetPasswordStatus.loading,
  );

  blocTest<ResetPasswordCubit, ResetPasswordState>(
    'sendCode success',
    setUp: () => when(() => send('a@a.com'))
        .thenAnswer((_) async => const Success(null)),
    build: build,
    act: (cubit) => cubit.sendCode('a@a.com'),
    expect: () => [
      sendLoading,
      const ResetPasswordState(
        step: ResetPasswordStep.sendCode,
        status: ResetPasswordStatus.success,
      ),
    ],
  );

  blocTest<ResetPasswordCubit, ResetPasswordState>(
    'sendCode failure',
    setUp: () => when(() => send(any()))
        .thenAnswer((_) async => const FailureResult(failure)),
    build: build,
    act: (cubit) => cubit.sendCode('a@a.com'),
    expect: () => [
      sendLoading,
      const ResetPasswordState(
        step: ResetPasswordStep.sendCode,
        status: ResetPasswordStatus.failure,
        failure: failure,
      ),
    ],
  );

  blocTest<ResetPasswordCubit, ResetPasswordState>(
    'verifyCode success',
    setUp: () => when(() => verifyUseCase(email: 'a@a.com', code: '1234'))
        .thenAnswer((_) async => const Success(null)),
    build: build,
    act: (cubit) => cubit.verifyCode(email: 'a@a.com', code: '1234'),
    expect: () => [
      const ResetPasswordState(
        step: ResetPasswordStep.verifyCode,
        status: ResetPasswordStatus.loading,
      ),
      const ResetPasswordState(
        step: ResetPasswordStep.verifyCode,
        status: ResetPasswordStatus.success,
      ),
    ],
  );

  blocTest<ResetPasswordCubit, ResetPasswordState>(
    'verifyCode failure',
    setUp: () => when(() => verifyUseCase(
          email: any(named: 'email'),
          code: any(named: 'code'),
        )).thenAnswer((_) async => const FailureResult(failure)),
    build: build,
    act: (cubit) => cubit.verifyCode(email: 'a@a.com', code: '0'),
    verify: (cubit) {
      expect(cubit.state.status, ResetPasswordStatus.failure);
      expect(cubit.state.failure, failure);
    },
  );

  blocTest<ResetPasswordCubit, ResetPasswordState>(
    'submitNewPassword success',
    setUp: () => when(() => setPassword(email: 'a@a.com', newPassword: 'pw'))
        .thenAnswer((_) async => const Success(null)),
    build: build,
    act: (cubit) =>
        cubit.submitNewPassword(email: 'a@a.com', newPassword: 'pw'),
    verify: (cubit) {
      expect(cubit.state.step, ResetPasswordStep.setPassword);
      expect(cubit.state.status, ResetPasswordStatus.success);
    },
  );

  blocTest<ResetPasswordCubit, ResetPasswordState>(
    'submitNewPassword failure',
    setUp: () => when(() => setPassword(
          email: any(named: 'email'),
          newPassword: any(named: 'newPassword'),
        )).thenAnswer((_) async => const FailureResult(failure)),
    build: build,
    act: (cubit) =>
        cubit.submitNewPassword(email: 'a@a.com', newPassword: 'pw'),
    verify: (cubit) {
      expect(cubit.state.status, ResetPasswordStatus.failure);
      expect(cubit.state.failure, failure);
    },
  );
}
