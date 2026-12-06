import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/repositories/auth_repository.dart';

class VerifyResetCodeUseCase {
  VerifyResetCodeUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call({required String email, required String code}) =>
      _repository.verifyResetCode(email: email, code: code);
}
