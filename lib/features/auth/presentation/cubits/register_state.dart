import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/entities/reference_options.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';

enum RegisterStatus {
  initial,
  checkingEmail,
  emailAvailable,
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
    this.location,
    this.city,
    this.directorate,
    this.age,
    this.type,
    this.directorates = const [],
    this.failure,
  });

  final RegisterStatus status;
  final String email;
  final String username;
  final String password;
  final String provider;
  final LocationOption? location;
  final CityOption? city;
  final DirectorateOption? directorate;
  final ProjectAgeOption? age;
  final ProjectTypeOption? type;
  final List<DirectorateOption> directorates;
  final AppFailure? failure;

  bool get isCheckingEmail => status == RegisterStatus.checkingEmail;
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
    LocationOption? location,
    CityOption? city,
    DirectorateOption? directorate,
    bool clearDirectorate = false,
    ProjectAgeOption? age,
    ProjectTypeOption? type,
    List<DirectorateOption>? directorates,
    AppFailure? failure,
  }) {
    return RegisterState(
      status: status ?? this.status,
      email: email ?? this.email,
      username: username ?? this.username,
      password: password ?? this.password,
      provider: provider ?? this.provider,
      location: location ?? this.location,
      city: city ?? this.city,
      directorate: clearDirectorate ? null : directorate ?? this.directorate,
      age: age ?? this.age,
      type: type ?? this.type,
      directorates: directorates ?? this.directorates,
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
        location,
        city,
        directorate,
        age,
        type,
        directorates,
        failure,
      ];
}
