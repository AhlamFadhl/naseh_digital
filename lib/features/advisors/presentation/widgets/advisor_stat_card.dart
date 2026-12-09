import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// Small stat tile (rating, experience, consultation count).
class AdvisorStatCard extends StatelessWidget {
  const AdvisorStatCard({
    super.key,
    required this.iconSvg,
    required this.color,
    required this.title,
    required this.value,
  });

  final String iconSvg;
  final Color color;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 118),
      width: 100,
      padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: profileTextColor.withValues(alpha: 0.13),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _iconBox(),
          const SizedBox(height: 10),
          MyText(value, fontSize: 17, fontWeight: FontWeight.bold),
          MyText(title, color: grayTextColor, fontSize: 12),
        ],
      ),
    );
  }

  Widget _iconBox() {
    return Container(
      height: 54,
      width: 42,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(15),
          bottomRight: Radius.circular(15),
        ),
      ),
      child: SvgPicture.asset(
        iconSvg,
        width: 20,
        height: 20,
        fit: BoxFit.scaleDown,
        colorFilter: ColorFilter.mode(rateSart, BlendMode.dst),
      ),
    );
  }
}
