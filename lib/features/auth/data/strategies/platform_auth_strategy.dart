import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/strategies/auth_credential_strategy.dart';

/// Credentials typed in by the user on the login form.
class PlatformAuthStrategy implements AuthCredentialStrategy {
  const PlatformAuthStrategy({required this.email, required this.password});

  final String email;
  final String password;

  @override
  Future<Result<LoginCredentials>> acquireCredentials() async {
    return Success(LoginCredentials(email: email, password: password));
  }
}
