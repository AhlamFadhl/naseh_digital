import 'package:equatable/equatable.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';

const String platformProvider = 'platform';
const String googleProvider = 'google';

class LoginCredentials extends Equatable {
  const LoginCredentials({
    required this.email,
    this.password = '',
    this.provider = platformProvider,
  });

  final String email;
  final String password;
  final String provider;

  @override
  List<Object?> get props => [email, password, provider];
}

class GoogleAccountData extends Equatable {
  const GoogleAccountData({required this.email, required this.displayName});

  final String email;
  final String displayName;

  @override
  List<Object?> get props => [email, displayName];
}

class RegisterParams extends Equatable {
  const RegisterParams({
    required this.email,
    required this.username,
    required this.password,
    required this.project,
    this.provider = platformProvider,
  });

  final String email;
  final String username;
  final String password;
  final String provider;
  final ProjectInfo project;

  @override
  List<Object?> get props => [email, username, password, provider, project];
}
