import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/entities/reference_options.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';

enum RegisterStatus {
  initial,
  checkingEmail,
  emailAvailable,
  verificationCodeSent,
  verifyingCode,
  emailVerified,
  resendingCode,
  codeResent,
  submitting,
  success,
  failure,
}

class RegisterState extends Equatable {
  const RegisterState({
    this.status = RegisterStatus.initial,
    this.email = '',
    this.username = '',
    this.password = '',
    this.provider = platformProvider,
    this.ownerName = '',
    this.projectName = '',
    this.projectIdea = '',
    this.location,
    this.city,
    this.directorate,
    this.age,
    this.type,
    this.directorates = const [],
    this.message,
    this.failure,
  });

  final RegisterStatus status;
  final String email;
  final String username;
  final String password;
  final String provider;
  final String ownerName;
  final String projectName;
  final String projectIdea;
  final LocationOption? location;
  final CityOption? city;
  final DirectorateOption? directorate;
  final ProjectAgeOption? age;
  final ProjectTypeOption? type;
  final List<DirectorateOption> directorates;
  final String? message;
  final AppFailure? failure;

  bool get isCheckingEmail => status == RegisterStatus.checkingEmail;
  bool get isVerifyingCode => status == RegisterStatus.verifyingCode;
  bool get isResendingCode => status == RegisterStatus.resendingCode;
  bool get isSubmitting => status == RegisterStatus.submitting;

  bool get hasCompleteProjectSelection =>
      location != null &&
      city != null &&
      directorate != null &&
      age != null &&
      type != null;

  RegisterState copyWith({
    RegisterStatus? status,
    String? email,
    String? username,
    String? password,
    String? provider,
    String? ownerName,
    String? projectName,
    String? projectIdea,
    LocationOption? location,
    CityOption? city,
    DirectorateOption? directorate,
    bool clearDirectorate = false,
    ProjectAgeOption? age,
    ProjectTypeOption? type,
    List<DirectorateOption>? directorates,
    String? message,
    AppFailure? failure,
  }) {
    return RegisterState(
      status: status ?? this.status,
      email: email ?? this.email,
      username: username ?? this.username,
      password: password ?? this.password,
      provider: provider ?? this.provider,
      ownerName: ownerName ?? this.ownerName,
      projectName: projectName ?? this.projectName,
      projectIdea: projectIdea ?? this.projectIdea,
      location: location ?? this.location,
      city: city ?? this.city,
      directorate: clearDirectorate ? null : directorate ?? this.directorate,
      age: age ?? this.age,
      type: type ?? this.type,
      directorates: directorates ?? this.directorates,
      message: message,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
        status,
        email,
        username,
        password,
        provider,
        ownerName,
        projectName,
        projectIdea,
        location,
        city,
        directorate,
        age,
        type,
        directorates,
        message,
        failure,
      ];
}
