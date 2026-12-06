import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/categories_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/categories_state.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/category_card.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/widgets/no_connection.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key, this.categories});

  /// Pre-loaded categories; when `null` they are fetched.
  final List<Category>? categories;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CategoriesCubit(
        getCategories: sl(),
        initial: categories,
      )..load(),
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: BlocBuilder<CategoriesCubit, CategoriesState>(
          builder: (context, state) => _body(state),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('التقديم على استشارة'),
      automaticallyImplyLeading: false,
      titleSpacing: 20,
      backgroundColor: appColor,
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 20),
          child: IconButton(
            onPressed: context.pop,
            icon: SvgPicture.asset(AppImages.left),
          ),
        ),
      ],
    );
  }

  Widget _body(CategoriesState state) {
    return switch (state.status) {
      CategoriesStatus.loading =>
        const Center(child: CircularProgressIndicator()),
      CategoriesStatus.failure => const Center(child: NoConnection()),
      CategoriesStatus.loaded => _CategoriesGrid(categories: state.categories),
    };
  }
}

class _CategoriesGrid extends StatelessWidget {
  const _CategoriesGrid({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          MyText(
            'حدد المجموعة التي تود تقديم الاستشارة بها ',
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          const SizedBox(height: 20),
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 18,
              crossAxisSpacing: 18,
              childAspectRatio: 1.2,
            ),
            itemCount: categories.length,
            itemBuilder: (_, i) => CategoryCard(category: categories[i]),
          ),
        ],
      ),
    );
  }
}
