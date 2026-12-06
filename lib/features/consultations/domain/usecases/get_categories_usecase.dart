import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/repositories/consultation_repository.dart';

/// Loads categories, falling back to the built-in list when empty.
class GetCategoriesUseCase {
  GetCategoriesUseCase(this._repository);

  final ConsultationRepository _repository;

  Future<Result<List<Category>>> call() async {
    final result = await _repository.getCategories();
    return switch (result) {
      Success(:final data) when data.isEmpty => const Success(defaultCategories),
      _ => result,
    };
  }
}
