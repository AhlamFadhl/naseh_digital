import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/network/app_config.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/advisors/presentation/widgets/advisor_cards.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/category_card.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.user,
    required this.hasNewNotification,
    required this.onNotificationsTap,
  });

  final User? user;
  final bool hasNewNotification;
  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _greeting(),
          IconButton(
            onPressed: onNotificationsTap,
            icon: SvgPicture.asset(
              hasNewNotification ? AppImages.notification1 : AppImages.bell,
            ),
          ),
        ],
      ),
    );
  }

  Widget _greeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            MyText('مرحبا , ', fontSize: 16, fontWeight: FontWeight.w900),
            if (user != null)
              MyText(
                '${user!.name}  ',
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            MyText('🖐'),
          ],
        ),
        if (user != null)
          MyText('${user!.project.name},,,', color: grayTextColor),
      ],
    );
  }
}

class UpdateBanner extends StatelessWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!sl<AppConfig>().isUpdateAvailable) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          MyText('الرجاء تحديث تطبيق ناصح'),
          Icon(Icons.info_outline, color: textColor),
        ],
      ),
    );
  }
}

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key, required this.consultants});

  final List<Consultant> consultants;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.pushNamed(RouteNames.advisors, extra: consultants),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
        decoration: BoxDecoration(
          color: seachColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: MyText('ابحث هنا ..', color: const Color(0xff818898)),
            ),
            const Icon(Icons.search, color: Color(0xffA4ACB9)),
          ],
        ),
      ),
    );
  }
}

class HomeBanner extends StatelessWidget {
  const HomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Image.asset(AppImages.bg3, fit: BoxFit.scaleDown),
        Positioned(
          top: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MyText(
                'ناصـح الرقمـي',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              const SizedBox(height: 8),
              MyText(' نحو مشروع أقوى وأكثر استقرارًا', color: Colors.white),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onMore});

  final String title;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          MyText(title, fontWeight: FontWeight.w800, fontSize: 15),
          if (onMore != null)
            IconButton(
              onPressed: onMore,
              icon: MyText('المزيد', fontSize: 13, fontWeight: FontWeight.w800),
            ),
        ],
      ),
    );
  }
}

class CategoriesSection extends StatelessWidget {
  const CategoriesSection({super.key, required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SectionHeader(
          title: 'المجموعات',
          onMore:
              () => context.pushNamed(RouteNames.categories, extra: categories),
        ),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder:
                (_, i) => SizedBox(
                  width: 95,
                  height: 89,
                  child: CategoryCard(category: categories[i], isSmall: true),
                ),
          ),
        ),
      ],
    );
  }
}

class FeaturedAdvisorsSection extends StatelessWidget {
  const FeaturedAdvisorsSection({
    super.key,
    required this.featured,
    required this.all,
    required this.hasMore,
  });

  final List<Consultant> featured;
  final List<Consultant> all;
  final bool hasMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SectionHeader(
          title: 'أبرز الاستشاريين',
          onMore:
              hasMore
                  ? () => context.pushNamed(RouteNames.advisors, extra: all)
                  : null,
        ),
        Container(
          height: featured.length == 1 ? 150 : 200,
          alignment: Alignment.centerRight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            itemCount: featured.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder:
                (_, i) =>
                    featured.length == 1
                        ? AdvisorWideCard(consultant: featured[i])
                        : AdvisorCard(consultant: featured[i]),
          ),
        ),
      ],
    );
  }
}
