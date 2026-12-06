import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/gradiant.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        
        children: [
          Gradiant(),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 0,
                      ),
                      child: Image.asset(width: 256, AppImages.logoNaseh),
                    ),
                    SizedBox(height: 10),
                    MyText(
                      'نوجّهك نحو قرارات أفضل ومشروع أقوى',
                      textAlign: TextAlign.center,
                      fontSize: 15,
                    ),
                    SizedBox(height: 40),
                    InkWell(
                      onTap: () {
                        context.pushNamed('services');
                      },
                      child: SizedBox(
                        height: 56,
                        child: ListTile(
                          leading: Container(
                            height: 40,
                            width: 40,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: lightColor2,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Image.asset(
                              AppImages.nasehIcon,
                              width: 15,
                              height: 15,
                              fit: BoxFit.fitHeight,
                            ),
                          ),
                          title: MyText(
                            'خدمـات نـاصح الرقمي',
                            fontWeight: FontWeight.w700,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: grayLeftColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                 /*   InkWell(
                      onTap: () {
                        context.pushNamed('about');
                      },
                      child: SizedBox(
                        height: 56,
                        child: ListTile(
                          leading: Container(
                            height: 40,
                            width: 40,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: lightColor2,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 10,
                                backgroundColor: Color(0xffD3E1FB),
                                child: SvgPicture.asset(
                                  AppImages.info,
                                  width: 10,
                                  height: 10,
                                ),
                              ),
                            ),
                          ),
                          title: MyText(
                            'معلومات عنـــا',
                            fontWeight: FontWeight.w700,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: grayLeftColor,
                          ),
                        ),
                      ),
                    ),*/
                 //   SizedBox(height: 11),
                    InkWell(
                      onTap: () {
                        context.pushNamed('FAQ');
                      },
                      child: SizedBox(
                        height: 56,
                        child: ListTile(
                          leading: Container(
                            height: 40,
                            width: 40,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: lightColor2,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor:lightColor2,
                              child: Icon(
                                Icons.question_mark_rounded,
                                color: Color(0xff55BBC5),
                              ),
                            ),
                          ),
                          title: MyText(
                            'الاسئلة الشائعـــة',
                            fontWeight: FontWeight.w700,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: grayLeftColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    InkWell(
                      onTap: () {
                        context.pushNamed('contact');
                      },
                      child: SizedBox(
                        height: 56,
                        child: ListTile(
                          leading: Container(
                            height: 40,
                            width: 40,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: lightColor2,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: lightColor2,
                              child: Icon(
                                Icons.call_rounded,
                                size: 20,
                                color: Color(0xff55BBC5),
                              ),
                            ),
                          ),
                          title: MyText(
                            'تواصل معنــــا',
                            fontWeight: FontWeight.w700,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: grayLeftColor,
                          ),
                        ),
                      ),
                    ),
                    Divider(color: dividerColor.withValues(alpha: 0.22)),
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
