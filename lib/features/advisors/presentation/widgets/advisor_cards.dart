import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/network/image_url.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_image.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';


BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        blurRadius: 25,
        color: shadowColor.withValues(alpha: 0.06),
        offset: const Offset(0, 13),
      ),
    ],
  );
}

/// "(count) rating â˜…" row shared by the advisor cards.
class AdvisorRatingRow extends StatelessWidget {
  const AdvisorRatingRow({
    super.key,
    required this.consultant,
    this.alignment = MainAxisAlignment.start,
  });

  final Consultant consultant;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignment,
      children: [
        MyText(
          '(${consultant.consultationCount})',
          fontSize: 12,
          fontWeight: FontWeight.normal,
        ),
        const SizedBox(width: 4),
        MyText(
          '${consultant.rating}',
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
        const SizedBox(width: 4),
        SvgPicture.asset(AppImages.starFill),
      ],
    );
  }
}

/// Compact vertical card used in grids and the home carousel.
class AdvisorCard extends StatelessWidget {
  const AdvisorCard({super.key, required this.consultant, this.isGrid = false});

  final Consultant consultant;
  final bool isGrid;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 153,
      width: 156,
      margin: EdgeInsets.only(bottom: isGrid ? 0 : 20, top: isGrid ? 0 : 8),
      constraints: const BoxConstraints(maxHeight: 153),
      decoration: _cardDecoration(),
      child: InkWell(
        onTap: () =>
            context.pushNamed(RouteNames.advisorDetails, extra: consultant),
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: _content(),
      ),
    );
  }

  Widget _content() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: MyImage(
            height: 80,
            width: 115,
            url: resolveImageUrl(consultant.image),
            fit: BoxFit.fill,
          ),
        ),
        const SizedBox(height: 8),
        MyText(
          consultant.name,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        AdvisorRatingRow(
          consultant: consultant,
          alignment: MainAxisAlignment.center,
        ),
      ],
    );
  }
}

/// Wide horizontal card shown when there is a single advisor.
class AdvisorWideCard extends StatelessWidget {
  const AdvisorWideCard({super.key, required this.consultant});

  final Consultant consultant;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 119,
      width: MediaQuery.of(context).size.width * 0.8,
      margin: const EdgeInsets.all(20),
      constraints: const BoxConstraints(maxHeight: 119),
      decoration: _cardDecoration(),
      child: InkWell(
        onTap: () =>
            context.pushNamed(RouteNames.advisorDetails, extra: consultant),
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: MyImage(
                height: 83,
                width: 134,
                url: resolveImageUrl(consultant.image),
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 20),
            _info(),
          ],
        ),
      ),
    );
  }

  Widget _info() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MyText(
          consultant.name,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        AdvisorRatingRow(consultant: consultant),
      ],
    );
  }
}
