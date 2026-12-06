import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/gradiant.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class AboutUS extends StatelessWidget {
  const AboutUS({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Gradiant(),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: MyText(
                          'معلومات عنـــا',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 0),
                        child: IconButton(
                          onPressed: () {
                            context.pop();
                          },
                          icon: SvgPicture.asset(AppImages.left),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 109,
                    height: 109,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(AppImages.ibtikar),
                  ),
                  SizedBox(height: 20),
                  MyText(
                    'فرق الابتكار للاستشارات والدراسات',
                    textAlign: TextAlign.start,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: 8),
                  MyText(
                    'هي مؤسسة تجارية تأسست في العام 2023 وتحمل سجل تجاري رقم (21877) ومن أهدافها تعزيز ثقافة الابتكار في قطاعات التنمية الثلاثة (الحكومي,الخاص, منظمات المجتمع المدني) عن طريق تقديم الخدمات الاستشارية والدراسات, حيث يتم استخدام أحدث المنهجيات وادوات الابتكار والتفكير التصميمي في تطوير القطاعات الثلاثة.',
                    color: grayTextColor3,
                  ),
                  SizedBox(height: 20),
                  MyText(
                    'لمزيد من المعلومات وطلب الاستفسار عن خدماتنا:',
                    textAlign: TextAlign.start,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        SvgPicture.asset(AppImages.place),
                        const SizedBox(width: 10),
                        MyText(
                          'اليمن - عدن - مدينة انماء السكنية',
                          color: grayTextColor3,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        SvgPicture.asset(AppImages.call),
                        const SizedBox(width: 10),
                        MyText('+967-  778899525', color: grayTextColor3),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        SvgPicture.asset(AppImages.email1),
                        const SizedBox(width: 10),
                        MyText('info@ibtikarteams.com', color: grayTextColor3),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
