import 'package:flutter/material.dart';
import 'package:naseh_digital/core/widgets/custom_button_icon.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class GoogleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool loading;
  const GoogleButton({super.key,required this.onPressed,this.loading=false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Row(
          children: [
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: MyText(
                'او تسجيل دخول باستخدام جوجل',
                color: grayTextColor,
              ),
            ),
            Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 10),
        CustomButtonIconWidget(
          loading: loading,
          title: 'حساب جوجل',
          onPressed: onPressed,
          color: Colors.white,
          icon: Image.asset('assets/images/google.png'),
          textColor: textColor,
          widthBorder: 0,
        ),
      ],
    );
  }
}
