import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';

/// Strategy for obtaining login credentials (platform form, Google, ...).
abstract class AuthCredentialStrategy {
  Future<Result<LoginCredentials>> acquireCredentials();
}
