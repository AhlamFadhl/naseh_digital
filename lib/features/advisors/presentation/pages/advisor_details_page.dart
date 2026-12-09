import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/network/image_url.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/advisors/presentation/widgets/advisor_stat_card.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/gradiant.dart';
import 'package:naseh_digital/core/widgets/my_image.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class AdvisorDetailsPage extends StatelessWidget {
  const AdvisorDetailsPage({super.key, required this.consultant});

  final Consultant consultant;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Gradiant(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BackButtonRow(onBack: context.pop),
                  _ProfileHeader(consultant: consultant),
                  const SizedBox(height: 30),
                  _StatsRow(consultant: consultant),
                  const SizedBox(height: 40),
                  _Section(title: 'نبذه مختصرة', body: consultant.description),
                  if (consultant.qualifications.isNotEmpty)
                    _QualificationsSection(items: consultant.qualifications),
                  if (consultant.categories.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _CategoriesSection(categories: consultant.categories),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButtonRow extends StatelessWidget {
  const _BackButtonRow({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          onPressed: onBack,
          icon: SvgPicture.asset(AppImages.left),
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.consultant});

  final Consultant consultant;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: SizedBox(
              height: 100,
              child: MyImage(
                fit: BoxFit.cover,
                url: resolveImageUrl(consultant.image),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              const SizedBox(height: 12),
              MyText(
                consultant.name,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              MyText(
                consultant.specialization,
                textAlign: TextAlign.center,
                fontSize: 12,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.consultant});

  final Consultant consultant;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AdvisorStatCard(
            color: const Color(0xffFEF6EC),
            iconSvg: AppImages.star,
            title: 'التقييم',
            value: '${consultant.rating}',
          ),
          AdvisorStatCard(
            color: const Color(0xffFDF1F3),
            iconSvg: AppImages.expr,
            title: 'الخبرة',
            value: 'Yrs ${consultant.experienceYears}',
          ),
          AdvisorStatCard(
            color: const Color(0xff7ACEFA).withValues(alpha: 0.15),
            iconSvg: AppImages.count,
            title: 'الاستشارات',
            value: '${consultant.consultationCount}+',
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyText(title, fontSize: 16, fontWeight: FontWeight.bold),
          const SizedBox(height: 8),
          MyText(body, color: profileTextColor),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _QualificationsSection extends StatelessWidget {
  const _QualificationsSection({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyText('المؤهلات', fontSize: 16, fontWeight: FontWeight.bold),
          const SizedBox(height: 8),
          for (final item in items) _QualificationRow(text: item),
        ],
      ),
    );
  }
}

class _QualificationRow extends StatelessWidget {
  const _QualificationRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          CircleAvatar(radius: 3, backgroundColor: textColor),
          const SizedBox(width: 8),
          Expanded(child: MyText(text, color: profileTextColor)),
        ],
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyText('مجالات الاستشارة', fontSize: 16, fontWeight: FontWeight.bold),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in categories)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selectColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: MyText(
                    category.name,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
