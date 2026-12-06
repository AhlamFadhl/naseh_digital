import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class NoConnection extends StatelessWidget {
  const NoConnection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(AppImages.notconnect),
        SizedBox(height: 10,),
        MyText(
          'انت غير متصل بالانترنت',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        SizedBox(height: 8,),
        MyText(
          'أعد محاولة الاتصال بالانترنت !',
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: uncheckColor,
        ),
      ],
    );
  }
}
