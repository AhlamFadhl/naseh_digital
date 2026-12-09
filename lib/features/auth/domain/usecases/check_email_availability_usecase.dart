import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/repositories/auth_repository.dart';

class CheckEmailAvailabilityUseCase {
  CheckEmailAvailabilityUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<String?>> call(String email) =>
      _repository.checkEmailAvailability(email);
}
