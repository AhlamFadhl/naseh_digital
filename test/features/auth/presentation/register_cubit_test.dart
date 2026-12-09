import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/services/location_lookup_service.dart';
import 'package:naseh_digital/features/auth/data/strategies/google_auth_strategy.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/usecases/check_email_availability_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/register_user_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/verify_email_usecase.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_state.dart';

class _MockCheckEmail extends Mock implements CheckEmailAvailabilityUseCase {}

class _MockVerifyEmail extends Mock implements VerifyEmailUseCase {}

class _MockRegister extends Mock implements RegisterUserUseCase {}

class _MockGoogle extends Mock implements GoogleAuthStrategy {}

class _FakeParams extends Fake implements RegisterParams {}

void main() {
  const lookup = LocationLookupService();
  late _MockCheckEmail checkEmail;
  late _MockVerifyEmail verifyEmail;
  late _MockRegister register;
  late _MockGoogle google;

  setUpAll(() => registerFallbackValue(_FakeParams()));

  setUp(() {
    checkEmail = _MockCheckEmail();
    verifyEmail = _MockVerifyEmail();
    register = _MockRegister();
    google = _MockGoogle();
  });

  RegisterCubit build() => RegisterCubit(
    checkEmailAvailability: checkEmail,
    verifyEmail: verifyEmail,
    registerUser: register,
    googleStrategy: google,
    lookup: lookup,
  );

  void selectAllProjectFields(RegisterCubit cubit) {
    final city = lookup.findCityByName('عدن')!;
    cubit.selectLocation('من المنزل');
    cubit.selectProjectType('زراعي');
    cubit.selectProjectAge('فكره مشروع');
    cubit.selectCity(city.name);
    cubit.selectDirectorate(lookup.directoratesForCity(city.id).first.name);
  }

  blocTest<RegisterCubit, RegisterState>(
    'selectCity loads directorates and clears a stale directorate',
    build: build,
    act: (cubit) {
      cubit.selectCity('عدن');
      final first =
          lookup.directoratesForCity(lookup.findCityByName('عدن')!.id).first;
      cubit.selectDirectorate(first.name);
      cubit.selectCity('صنعاء');
    },
    verify: (cubit) {
      final sanaa = lookup.findCityByName('صنعاء')!;
      expect(cubit.state.city, sanaa);
      expect(cubit.state.directorate, isNull);
      expect(cubit.state.directorates, lookup.directoratesForCity(sanaa.id));
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'submitAccountStep checks email via email/check and emits emailAvailable',
    setUp: () {
      when(() => checkEmail('a@a.com')).thenAnswer(
        (_) async => const Success('تم إرسال كود التحقق إلى بريدك الإلكتروني'),
      );
    },
    build: build,
    act:
        (cubit) => cubit.submitAccountStep(
          email: 'a@a.com',
          username: 'u',
          password: 'p',
        ),
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.emailAvailable);
      expect(cubit.state.email, 'a@a.com');
      expect(cubit.state.message, 'تم إرسال كود التحقق إلى بريدك الإلكتروني');
      verify(() => checkEmail('a@a.com')).called(1);
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'submitAccountStep fails when email/check fails',
    setUp: () {
      when(() => checkEmail(any())).thenAnswer(
        (_) async => const FailureResult(ServerFailure('taken')),
      );
    },
    build: build,
    act:
        (cubit) => cubit.submitAccountStep(
          email: 'a@a.com',
          username: 'u',
          password: 'p',
        ),
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.failure);
      expect(cubit.state.failure, const ServerFailure('taken'));
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'signUpWithGoogle checks email and emits emailAvailable',
    setUp: () {
      when(() => google.acquireGoogleAccount()).thenAnswer(
        (_) async => const Success(
          GoogleAccountData(email: 'g@a.com', displayName: 'Google User'),
        ),
      );
      when(
        () => checkEmail('g@a.com'),
      ).thenAnswer((_) async => const Success(null));
    },
    build: build,
    act: (cubit) => cubit.signUpWithGoogle(),
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.emailAvailable);
      expect(cubit.state.provider, googleProvider);
      verify(() => checkEmail('g@a.com')).called(1);
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'submitProjectStep rejects incomplete selections',
    build: build,
    act:
        (cubit) => cubit.submitProjectStep(
          ownerName: 'o',
          projectName: 'p',
          projectIdea: 'i',
        ),
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.failure);
      expect(cubit.state.failure, isA<ValidationFailure>());
      verifyNever(() => register(any()));
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'submitProjectStep for email registration stores project data and requests verification',
    build: build,
    act: (cubit) {
      selectAllProjectFields(cubit);
      return cubit.submitProjectStep(
        ownerName: 'o',
        projectName: 'p',
        projectIdea: 'i',
      );
    },
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.verificationCodeSent);
      expect(cubit.state.ownerName, 'o');
      expect(cubit.state.projectName, 'p');
      expect(cubit.state.projectIdea, 'i');
      verifyNever(() => register(any()));
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'verifyEmailCode verifies via email/verify and then registers user to server',
    seed: () {
      final city = lookup.findCityByName('عدن')!;
      return RegisterState(
        email: 'a@a.com',
        username: 'u',
        password: 'p',
        provider: platformProvider,
        ownerName: 'o',
        projectName: 'p',
        projectIdea: 'i',
        location: lookup.findLocationByName('من المنزل'),
        type: lookup.findTypeByName('زراعي'),
        age: lookup.findAgeByTitle('فكره مشروع'),
        city: city,
        directorate: lookup.directoratesForCity(city.id).first,
        status: RegisterStatus.verificationCodeSent,
      );
    },
    setUp: () {
      when(
        () => verifyEmail(email: 'a@a.com', code: '123456'),
      ).thenAnswer((_) async => const Success(null));
      when(() => register(any())).thenAnswer(
        (_) async => const Success(User(id: 1, name: 'u', email: 'a@a.com')),
      );
    },
    build: build,
    act: (cubit) => cubit.verifyEmailCode('123456'),
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.success);
      verify(() => verifyEmail(email: 'a@a.com', code: '123456')).called(1);
      final params =
          verify(() => register(captureAny())).captured.single
              as RegisterParams;
      expect(params.email, 'a@a.com');
      expect(params.project.ownerName, 'o');
      expect(params.project.name, 'p');
      expect(params.project.idea, 'i');
      expect(params.project.cityId, 1);
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'verifyEmailCode fails with invalid code without registering user',
    seed: () => const RegisterState(
      email: 'a@a.com',
      status: RegisterStatus.verificationCodeSent,
    ),
    setUp: () {
      when(
        () => verifyEmail(email: 'a@a.com', code: '000000'),
      ).thenAnswer((_) async => const FailureResult(ServerFailure('invalid')));
    },
    build: build,
    act: (cubit) => cubit.verifyEmailCode('000000'),
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.failure);
      expect(cubit.state.failure, const ServerFailure('invalid'));
      verifyNever(() => register(any()));
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'resendVerificationCode resends code via email/check',
    seed: () => const RegisterState(
      email: 'a@a.com',
      status: RegisterStatus.verificationCodeSent,
    ),
    setUp: () {
      when(() => checkEmail('a@a.com')).thenAnswer(
        (_) async => const Success('تم إرسال كود التحقق إلى بريدك الإلكتروني'),
      );
    },
    build: build,
    act: (cubit) => cubit.resendVerificationCode(),
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.codeResent);
      expect(cubit.state.message, 'تم إرسال كود التحقق إلى بريدك الإلكتروني');
      verify(() => checkEmail('a@a.com')).called(1);
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'resendVerificationCode surfaces failure',
    seed: () => const RegisterState(
      email: 'a@a.com',
      status: RegisterStatus.verificationCodeSent,
    ),
    setUp: () {
      when(
        () => checkEmail('a@a.com'),
      ).thenAnswer((_) async => const FailureResult(NetworkFailure()));
    },
    build: build,
    act: (cubit) => cubit.resendVerificationCode(),
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.failure);
      expect(cubit.state.failure, const NetworkFailure());
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'submitProjectStep registers immediately for Google sign-up',
    seed: () => const RegisterState(
      email: 'g@a.com',
      username: 'Google User',
      provider: googleProvider,
    ),
    setUp: () {
      when(() => register(any())).thenAnswer(
        (_) async => const Success(User(id: 1, name: 'u', email: 'g@a.com')),
      );
    },
    build: build,
    act: (cubit) {
      selectAllProjectFields(cubit);
      return cubit.submitProjectStep(
        ownerName: 'o',
        projectName: 'p',
        projectIdea: 'i',
      );
    },
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.success);
      final params =
          verify(() => register(captureAny())).captured.single
              as RegisterParams;
      expect(params.provider, googleProvider);
      expect(params.project.ownerName, 'o');
      expect(params.project.cityId, 1);
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'submitProjectStep surfaces registration failures for Google sign-up',
    seed: () => const RegisterState(
      email: 'g@a.com',
      username: 'Google User',
      provider: googleProvider,
    ),
    setUp: () {
      when(
        () => register(any()),
      ).thenAnswer((_) async => const FailureResult(NetworkFailure()));
    },
    build: build,
    act: (cubit) {
      selectAllProjectFields(cubit);
      return cubit.submitProjectStep(
        ownerName: 'o',
        projectName: 'p',
        projectIdea: 'i',
      );
    },
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.failure);
      expect(cubit.state.failure, const NetworkFailure());
    },
  );
}
