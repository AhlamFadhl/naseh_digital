import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/network/image_url.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_image.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/ask_consultation_page.dart';

/// Lets the user select which consultant in [category] to direct a question to
/// before opening [AskConsultationPage].
class CategoryConsultantsPage extends StatelessWidget {
  const CategoryConsultantsPage({super.key, required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final consultants = category.consultants;
    return Scaffold(
      appBar: _buildAppBar(context),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MyText(
              'اختر المستشار الذي تود توجيه استشارتك إليه في ${category.name}',
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: consultants.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder:
                    (_, index) => _ConsultantSelectionCard(
                      consultant: consultants[index],
                      onSelect: () => _openAsk(context, consultants[index]),
                      onOpenProfile:
                          () => _openProfile(context, consultants[index]),
                    ),
              ),
            ),
            const SizedBox(height: 12),
            MyButton(
              title: 'أي مستشار متاح',
              color: Colors.white,
              textColor: primaryColor,
              widthBorder: 1,
              onTap: () => _openAsk(context, null),
            ),
          ],
        ),
      ),
    );
  }

  void _openAsk(BuildContext context, Consultant? consultant) {
    context.pushNamed(
      RouteNames.askConsultation,
      extra: AskConsultationArgs(category: category, consultant: consultant),
    );
  }

  void _openProfile(BuildContext context, Consultant consultant) {
    context.pushNamed(RouteNames.advisorDetails, extra: consultant);
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('اختيار المستشار'),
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
}

class _ConsultantSelectionCard extends StatelessWidget {
  const _ConsultantSelectionCard({
    required this.consultant,
    required this.onSelect,
    required this.onOpenProfile,
  });

  final Consultant consultant;
  final VoidCallback onSelect;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            color: shadowColor.withValues(alpha: 0.06),
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: MyImage(
                      height: 70,
                      width: 70,
                      url: resolveImageUrl(consultant.image),
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MyText(
                          consultant.name,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        if (consultant.specialization.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          MyText(
                            consultant.specialization,
                            fontSize: 12,
                            color: profileTextColor,
                          ),
                        ],
                        if (consultant.experienceYears.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: selectColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: MyText(
                              '${consultant.experienceYears} سنوات خبرة',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: grayLeftColor,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1, color: lightColor),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: onOpenProfile,
                    borderRadius: BorderRadius.circular(10),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 16,
                            color: primaryColor,
                          ),
                          SizedBox(width: 6),
                          MyText(
                            'عرض الملف الشخصي',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: onSelect,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const MyText(
                        'اختيار',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
