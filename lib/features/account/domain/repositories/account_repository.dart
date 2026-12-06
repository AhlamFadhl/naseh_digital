import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';

abstract class AccountRepository {
  Future<Result<User>> updatePersonalData({
    required int userId,
    required String name,
    required String email,
    required String phone,
    required String dialCode,
  });

  Future<Result<User>> updateProject({
    required int userId,
    required ProjectInfo project,
  });

  Future<Result<void>> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  });
}
