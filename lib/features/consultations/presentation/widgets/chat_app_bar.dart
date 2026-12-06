import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

AppBar buildChatAppBar({
  required Consultation consultation,
  required VoidCallback onFavorite,
  required VoidCallback onRate,
  required VoidCallback onBack,
}) {
  return AppBar(
    surfaceTintColor: appColor,
    backgroundColor: appColor,
    automaticallyImplyLeading: false,
    titleSpacing: 20,
    title: _ChatTitle(consultation: consultation),
    actions: [
      IconButton(
        icon: SvgPicture.asset(
          AppImages.haret,
          colorFilter: ColorFilter.mode(
            consultation.isFavorite ? textErrorColor : textColor,
            BlendMode.srcIn,
          ),
        ),
        onPressed: onFavorite,
      ),
      if (consultation.hasConsultant)
        IconButton(
          icon: SvgPicture.asset(
            AppImages.starIcon,
            colorFilter: ColorFilter.mode(
              consultation.isReviewed ? rateSart : textColor,
              BlendMode.srcIn,
            ),
          ),
          onPressed: onRate,
        ),
      Padding(
        padding: const EdgeInsetsDirectional.only(end: 10),
        child: IconButton(
          icon: SvgPicture.asset(AppImages.left),
          onPressed: onBack,
        ),
      ),
    ],
  );
}

class _ChatTitle extends StatelessWidget {
  const _ChatTitle({required this.consultation});

  final Consultation consultation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: SvgPicture.asset(
              '${AppImages.path}cat${consultation.categoryId}.svg',
              fit: BoxFit.cover,
            ),
          ),
          Expanded(child: _titleText()),
        ],
      ),
    );
  }

  Widget _titleText() {
    final consultant = consultation.consultant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MyText(' استشارة ${consultation.categoryName}', fontSize: 14),
        const SizedBox(height: 4),
        consultant == null
            ? MyText(
                'لم يتم تعيين استشاري بعد',
                fontSize: 10,
                color: grayTextColor,
              )
            : MyText(
                consultant.name,
                fontWeight: FontWeight.normal,
                fontSize: 12,
              ),
      ],
    );
  }
}
