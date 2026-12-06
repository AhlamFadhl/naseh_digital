import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.asset, required this.message});

  final String asset;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(asset),
          const SizedBox(height: 8),
          MyText(
            message,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class NoUnreadChats extends StatelessWidget {
  const NoUnreadChats({super.key});

  @override
  Widget build(BuildContext context) {
    return const _EmptyState(
      asset: AppImages.noMessages,
      message: 'لا توجد لديك \n استشارات غير مقروءة',
    );
  }
}

class NoFavoriteChats extends StatelessWidget {
  const NoFavoriteChats({super.key});

  @override
  Widget build(BuildContext context) {
    return const _EmptyState(
      asset: AppImages.noFav,
      message: 'لا توجد لديك استشارات \n في قائمة المفضلة',
    );
  }
}

class NoChats extends StatelessWidget {
  const NoChats({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(AppImages.consltsEmpty),
          MyText(
            'لم تقم بعد بطلب اي استشارة ',
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: uncheckColor,
          ),
          const SizedBox(height: 8),
          MyText(
            'اطلب استشارتك الآن',
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: MyButton(
              title: 'التقديم على استشارة',
              onTap: () => context.pushNamed(RouteNames.categories),
            ),
          ),
        ],
      ),
    );
  }
}
