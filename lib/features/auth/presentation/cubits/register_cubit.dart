import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/services/location_lookup_service.dart';
import 'package:naseh_digital/features/auth/data/strategies/google_auth_strategy.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/usecases/check_email_availability_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/register_user_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/verify_email_usecase.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_state.dart';

/// Drives the registration wizard (account, email verification, then project).
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit({
    required CheckEmailAvailabilityUseCase checkEmailAvailability,
    required VerifyEmailUseCase verifyEmail,
    required RegisterUserUseCase registerUser,
    required GoogleAuthStrategy googleStrategy,
    required LocationLookupService lookup,
  }) : _checkEmailAvailability = checkEmailAvailability,
       _verifyEmailUseCase = verifyEmail,
       _registerUser = registerUser,
       _googleStrategy = googleStrategy,
       _lookup = lookup,
       super(const RegisterState());

  final CheckEmailAvailabilityUseCase _checkEmailAvailability;
  final VerifyEmailUseCase _verifyEmailUseCase;
  final RegisterUserUseCase _registerUser;
  final GoogleAuthStrategy _googleStrategy;
  final LocationLookupService _lookup;

  Future<void> submitAccountStep({
    required String email,
    required String username,
    required String password,
  }) async {
    if (state.isCheckingEmail) return;
    emit(
      state.copyWith(
        email: email,
        username: username,
        password: password,
        provider: platformProvider,
        status: RegisterStatus.checkingEmail,
      ),
    );
    final result = await _checkEmailAvailability(email);
    emit(
      result.fold(
        onSuccess:
            (message) => state.copyWith(
              status: RegisterStatus.emailAvailable,
              message: message,
            ),
        onFailure:
            (failure) => state.copyWith(
              status: RegisterStatus.failure,
              failure: failure,
            ),
      ),
    );
  }

  Future<void> verifyEmailCode(String code) async {
    if (state.isVerifyingCode || state.isSubmitting) return;
    emit(state.copyWith(status: RegisterStatus.verifyingCode));
    final verifyResult = await _verifyEmailUseCase(
      email: state.email,
      code: code,
    );
    switch (verifyResult) {
      case FailureResult(:final failure):
        emit(state.copyWith(status: RegisterStatus.failure, failure: failure));
        return;
      case Success():
        break;
    }
    emit(state.copyWith(status: RegisterStatus.submitting));
    final params = _buildParams(
      state.ownerName,
      state.projectName,
      state.projectIdea,
    );
    emit(_stateFromResult(await _registerUser(params)));
  }

  Future<void> resendVerificationCode() async {
    if (state.isResendingCode || state.email.isEmpty) return;
    emit(state.copyWith(status: RegisterStatus.resendingCode));
    final result = await _checkEmailAvailability(state.email);
    emit(
      result.fold(
        onSuccess:
            (message) => state.copyWith(
              status: RegisterStatus.codeResent,
              message: message,
            ),
        onFailure:
            (failure) => state.copyWith(
              status: RegisterStatus.failure,
              failure: failure,
            ),
      ),
    );
  }

  Future<void> signUpWithGoogle() async {
    if (state.isCheckingEmail) return;
    final account = await _googleStrategy.acquireGoogleAccount();
    switch (account) {
      case Success(:final data):
        emit(
          state.copyWith(
            email: data.email,
            username: data.displayName,
            password: '',
            provider: googleProvider,
          ),
        );
        await _verifyEmail(data.email);
      case FailureResult(:final failure):
        emit(state.copyWith(status: RegisterStatus.failure, failure: failure));
    }
  }

  void selectLocation(String name) {
    emit(state.copyWith(location: _lookup.findLocationByName(name)));
  }

  void selectCity(String name) {
    final city = _lookup.findCityByName(name);
    if (city == null || city == state.city) return;
    emit(
      state.copyWith(
        city: city,
        directorates: _lookup.directoratesForCity(city.id),
        clearDirectorate: true,
      ),
    );
  }

  void selectDirectorate(String name) {
    final cityId = state.city?.id;
    emit(
      state.copyWith(
        directorate: _lookup.findDirectorateByName(name, cityId: cityId),
      ),
    );
  }

  void selectProjectAge(String title) {
    emit(state.copyWith(age: _lookup.findAgeByTitle(title)));
  }

  void selectProjectType(String name) {
    emit(state.copyWith(type: _lookup.findTypeByName(name)));
  }

  Future<void> submitProjectStep({
    required String ownerName,
    required String projectName,
    required String projectIdea,
  }) async {
    if (state.isSubmitting) return;
    if (!state.hasCompleteProjectSelection) {
      emit(
        state.copyWith(
          status: RegisterStatus.failure,
          failure: const ValidationFailure('أكمل بيانات المشروع'),
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        ownerName: ownerName,
        projectName: projectName,
        projectIdea: projectIdea,
        status: RegisterStatus.initial,
      ),
    );
    if (state.provider == platformProvider) {
      emit(state.copyWith(status: RegisterStatus.verificationCodeSent));
      return;
    }
    emit(state.copyWith(status: RegisterStatus.submitting));
    final params = _buildParams(ownerName, projectName, projectIdea);
    emit(_stateFromResult(await _registerUser(params)));
  }

  void reset() => emit(const RegisterState());

  Future<void> _verifyEmail(String email) async {
    emit(state.copyWith(status: RegisterStatus.checkingEmail));
    final result = await _checkEmailAvailability(email);
    emit(
      result.fold(
        onSuccess: (_) => state.copyWith(status: RegisterStatus.emailAvailable),
        onFailure:
            (failure) => state.copyWith(
              status: RegisterStatus.failure,
              failure: failure,
            ),
      ),
    );
  }

  RegisterParams _buildParams(String owner, String name, String idea) {
    return RegisterParams(
      email: state.email,
      username: state.username,
      password: state.password,
      provider: state.provider,
      project: ProjectInfo(
        ownerName: owner,
        name: name,
        idea: idea,
        cityId: state.city!.id,
        directorateId: state.directorate!.id,
        locationId: state.location!.id,
        ageId: state.age!.id,
        typeId: state.type!.id,
      ),
    );
  }

  RegisterState _stateFromResult(Result<User> result) {
    return result.fold(
      onSuccess: (_) => state.copyWith(status: RegisterStatus.success),
      onFailure:
          (failure) =>
              state.copyWith(status: RegisterStatus.failure, failure: failure),
    );
  }
}
