import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';

enum CategoriesStatus { loading, loaded, failure }

class CategoriesState extends Equatable {
  const CategoriesState({
    this.status = CategoriesStatus.loading,
    this.categories = const [],
    this.failure,
  });

  final CategoriesStatus status;
  final List<Category> categories;
  final AppFailure? failure;

  @override
  List<Object?> get props => [status, categories, failure];
}
