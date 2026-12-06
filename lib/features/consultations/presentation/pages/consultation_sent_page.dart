import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class ConsultationSentPage extends StatelessWidget {
  const ConsultationSentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const _SuccessIllustration(),
            const SizedBox(height: 20),
            MyText(
              'تم إرسال مشكلتك بنجاح ',
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
            const SizedBox(height: 8),
            MyText(
              'مشكلتك في أيدٍ خبيرة',
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: MyText(
                'سيقوم أحد مستشارينا المختصين بمراجعتها والرد عليك  في أقرب وقت لمساعدتك بخطوات عملية',
                fontSize: 16,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 40),
            MyButton(
              title: 'موافق',
              onTap: () => context.goNamed(RouteNames.home),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessIllustration extends StatelessWidget {
  const _SuccessIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(AppImages.stars),
          Positioned(
            bottom: 0,
            child: SvgPicture.asset(AppImages.done, width: 69, height: 69),
          ),
        ],
      ),
    );
  }
}
