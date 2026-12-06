import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/gradiant.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Gradiant(),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () {
                            context.pop();
                          },
                          icon: SvgPicture.asset(AppImages.left),
                        ),
                      ],
                    ),

                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 0,
                        ),
                        child: Image.asset(width: 256, AppImages.logoNaseh),
                      ),
                    ),
                    const SizedBox(height: 20),
                    MyText(
                      'أول تطبيق في اليمن يقدم خدمة الاستشارات الرقمية للمشاريع الصغيرة والريادية',
                      textAlign: TextAlign.center,
                      color: grayTextColor2,
                      fontSize: 14,
                    ),
                    SizedBox(height: 12),
                    MyText(
                      'تعريف بالخدمة',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 8),
                    MyText(
                      'هي خدمة رقمية مخصصة لأصحاب المشاريع الصغيرة لزيادة فرص نجاحها ومساعدتها في التغلب على التحديات والمشاكل التي تواجهها من خلال توفير استشاريين متخصصين من ذوي الخبرات في مجالات الأعمال المتنوعة.',
                    ),
                    SizedBox(height: 20),
                    MyText(
                      'الأهداف',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 8),
                    MyText(
                      '1- تقديم الخدمات الاستشارية للمشاريع الصغيرة والأصغر والمتناهية في الصغر. 2- زيادة فرص نجاح المشاريع ومساعدتها في التغلب على التحديات التي تواجهها. 3 - الوصول للخدمات الاستشارية من أي مكان في الريف والحضر دون قيود.',
                    ),
                    SizedBox(height: 20),
                    MyText(
                      'الفئات المستهدفة',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 8),
                    MyText(
                      '- مالكي /ات المشاريع الصغيرة - رواد / رائدات الأعمال',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
