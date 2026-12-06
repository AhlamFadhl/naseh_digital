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
import 'package:naseh_digital/features/auth/presentation/cubits/register_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_state.dart';

class _MockCheckEmail extends Mock implements CheckEmailAvailabilityUseCase {}

class _MockRegister extends Mock implements RegisterUserUseCase {}

class _MockGoogle extends Mock implements GoogleAuthStrategy {}

class _FakeParams extends Fake implements RegisterParams {}

void main() {
  const lookup = LocationLookupService();
  late _MockCheckEmail checkEmail;
  late _MockRegister register;
  late _MockGoogle google;

  setUpAll(() => registerFallbackValue(_FakeParams()));

  setUp(() {
    checkEmail = _MockCheckEmail();
    register = _MockRegister();
    google = _MockGoogle();
  });

  RegisterCubit build() => RegisterCubit(
        checkEmailAvailability: checkEmail,
        registerUser: register,
        googleStrategy: google,
        lookup: lookup,
      );

  blocTest<RegisterCubit, RegisterState>(
    'selectCity loads directorates and clears a stale directorate',
    build: build,
    act: (cubit) {
      cubit.selectCity('عدن');
      final first = lookup.directoratesForCity(lookup.findCityByName('عدن')!.id).first;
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
    'submitAccountStep succeeds when the email is available',
    setUp: () {
      when(() => checkEmail('a@a.com'))
          .thenAnswer((_) async => const Success(null));
    },
    build: build,
    act: (cubit) => cubit.submitAccountStep(
      email: 'a@a.com',
      username: 'u',
      password: 'p',
    ),
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.emailAvailable);
      expect(cubit.state.email, 'a@a.com');
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'submitAccountStep fails when the email is taken',
    setUp: () {
      when(() => checkEmail(any())).thenAnswer(
        (_) async => const FailureResult(ServerFailure('taken')),
      );
    },
    build: build,
    act: (cubit) => cubit.submitAccountStep(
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
    'submitProjectStep rejects incomplete selections',
    build: build,
    act: (cubit) => cubit.submitProjectStep(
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
    'submitProjectStep registers and succeeds with a full selection',
    setUp: () {
      when(() => register(any())).thenAnswer(
        (_) async => const Success(User(id: 1, name: 'u', email: 'a@a.com')),
      );
    },
    build: build,
    act: (cubit) {
      final city = lookup.findCityByName('عدن')!;
      cubit.selectLocation('من المنزل');
      cubit.selectProjectType('زراعي');
      cubit.selectProjectAge('فكره مشروع');
      cubit.selectCity(city.name);
      cubit.selectDirectorate(lookup.directoratesForCity(city.id).first.name);
      return cubit.submitProjectStep(
        ownerName: 'o',
        projectName: 'p',
        projectIdea: 'i',
      );
    },
    verify: (cubit) {
      expect(cubit.state.status, RegisterStatus.success);
      final params = verify(() => register(captureAny())).captured.single
          as RegisterParams;
      expect(params.project.ownerName, 'o');
      expect(params.project.cityId, 1);
    },
  );

  blocTest<RegisterCubit, RegisterState>(
    'submitProjectStep surfaces registration failures',
    setUp: () {
      when(() => register(any())).thenAnswer(
        (_) async => const FailureResult(NetworkFailure()),
      );
    },
    build: build,
    act: (cubit) {
      final city = lookup.findCityByName('عدن')!;
      cubit.selectLocation('من المنزل');
      cubit.selectProjectType('زراعي');
      cubit.selectProjectAge('فكره مشروع');
      cubit.selectCity(city.name);
      cubit.selectDirectorate(lookup.directoratesForCity(city.id).first.name);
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
