import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/repositories/auth_repository.dart';

class SetNewPasswordUseCase {
  SetNewPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call({
    required String email,
    required String newPassword,
  }) =>
      _repository.setNewPassword(email: email, newPassword: newPassword);
}
