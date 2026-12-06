import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// Category tile. Opens the question form, or the evaluation if not done yet.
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
    if (sl<SessionManager>().isEvaluated) {
      context.pushNamed(RouteNames.askConsultation, extra: category);
    } else {
      context.pushNamed(RouteNames.evaluation);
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
