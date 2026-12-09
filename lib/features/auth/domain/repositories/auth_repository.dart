import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Result<User>> login(LoginCredentials credentials);

  Future<Result<String?>> checkEmailAvailability(String email);

  Future<Result<void>> verifyEmail({
    required String email,
    required String code,
  });

  Future<Result<User>> register(RegisterParams params);

  Future<Result<void>> sendVerificationCode(String email);

  Future<Result<void>> verifyResetCode({
    required String email,
    required String code,
  });

  Future<Result<void>> setNewPassword({
    required String email,
    required String newPassword,
  });
}
