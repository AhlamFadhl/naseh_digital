import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_categories_usecase.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/categories_state.dart';

/// Shows categories: uses [initial] when given, otherwise loads them.
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit({
    required GetCategoriesUseCase getCategories,
    List<Category>? initial,
  }) : _getCategories = getCategories,
       super(
         initial == null || initial.isEmpty
             ? const CategoriesState()
             : CategoriesState(
               status: CategoriesStatus.loaded,
               categories: initial,
             ),
       );

  final GetCategoriesUseCase _getCategories;

  Future<void> load() async {
    if (state.status == CategoriesStatus.loaded) return;
    emit(const CategoriesState());
    final result = await _getCategories();
    emit(
      result.fold(
        onSuccess:
            (list) => CategoriesState(
              status: CategoriesStatus.loaded,
              categories: list,
            ),
        onFailure:
            (failure) => CategoriesState(
              status: CategoriesStatus.failure,
              failure: failure,
            ),
      ),
    );
  }
}
