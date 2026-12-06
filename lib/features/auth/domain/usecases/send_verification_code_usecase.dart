import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/repositories/auth_repository.dart';

class SendVerificationCodeUseCase {
  SendVerificationCodeUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call(String email) =>
      _repository.sendVerificationCode(email);
}
