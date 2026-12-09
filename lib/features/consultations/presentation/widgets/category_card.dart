import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';

/// Category tile. Opens the question form when its linked evaluation group
/// (or the full evaluation) is uploaded; otherwise prompts to complete it.
class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, this.isSmall = false});

  final Category category;
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      onTap: () => _open(context),
      child: Container(
        decoration: _decoration(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              '${AppImages.path}cat${category.id}.svg',
              height: 60,
              width: 60,
              fit: BoxFit.scaleDown,
            ),
            MyText(
              category.name,
              fontSize: isSmall ? 12 : 18,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    final isFullyEvaluated =
        sl.isRegistered<SessionManager>() && sl<SessionManager>().isEvaluated;
    final evaluationCubit = _maybeEvaluationCubit(context);
    if (_isUnlocked(
      evaluationCubit: evaluationCubit,
      isFullyEvaluated: isFullyEvaluated,
    )) {
      final route = category.consultants.isNotEmpty
          ? RouteNames.categoryConsultants
          : RouteNames.askConsultation;
      context.pushNamed(route, extra: category);
      return;
    }

    final groupId = category.groupId;
    if (groupId == null) {
      context.pushNamed(RouteNames.evaluation);
      return;
    }

    final groupName = evaluationCubit?.state.groupNameFor(groupId);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _EvaluationRequiredDialog(
        category: category,
        groupName: groupName,
        onStart: () {
          Navigator.of(dialogContext).pop();
          if (evaluationCubit != null) {
            evaluationCubit.openGroupForCategory(category);
            context.pushNamed(RouteNames.evaluationQuestion);
          } else {
            context.pushNamed(RouteNames.evaluation);
          }
        },
      ),
    );
  }

  bool _isUnlocked({
    required EvaluationCubit? evaluationCubit,
    required bool isFullyEvaluated,
  }) {
    final groupId = category.groupId;
    if (groupId == null) return isFullyEvaluated;
    if (evaluationCubit != null) {
      return evaluationCubit.isCategoryUnlocked(
        category,
        isFullyEvaluated: isFullyEvaluated,
      );
    }
    if (sl.isRegistered<EvaluationDraftStore>()) {
      return sl<EvaluationDraftStore>().readUploadedGroups().containsKey(
            groupId,
          );
    }
    return false;
  }

  EvaluationCubit? _maybeEvaluationCubit(BuildContext context) {
    try {
      return BlocProvider.of<EvaluationCubit>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  BoxDecoration _decoration() {
    return BoxDecoration(
      color: isSmall ? profileTextColor.withValues(alpha: 0.05) : Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: isSmall
          ? []
          : [
              BoxShadow(
                color: shadowColor.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 13),
              ),
            ],
    );
  }
}

class _EvaluationRequiredDialog extends StatelessWidget {
  const _EvaluationRequiredDialog({
    required this.category,
    required this.groupName,
    required this.onStart,
  });

  final Category category;
  final String? groupName;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final description = groupName != null && groupName!.isNotEmpty
        ? 'لبدء استشارة في "${category.name}"، يجب أولاً إكمال ورفع أسئلة مجموعة التقييم ($groupName).'
        : 'لبدء استشارة في "${category.name}"، يجب أولاً إكمال ورفع أسئلة مجموعة التقييم المرتبطة بها.';

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            '${AppImages.path}cat${category.id}.svg',
            height: 60,
            width: 60,
            fit: BoxFit.scaleDown,
          ),
          const SizedBox(height: 16),
          const MyText(
            'التقييم مطلوب قبل الاستشارة',
            fontSize: 17,
            fontWeight: FontWeight.bold,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          MyText(
            description,
            fontSize: 14,
            color: grayTextColor,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          MyButton(
            title: 'البدء في التقييم',
            height: 46,
            onTap: onStart,
          ),
          const SizedBox(height: 8),
          InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onTap: () => Navigator.of(context).pop(),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
              child: MyText('إلغاء', color: grayRateColor),
            ),
          ),
        ],
      ),
    );
  }
}
