import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class MyHeader extends StatelessWidget {
  final String title;
  final String subtitle;
final String image;
   const MyHeader({super.key,required this.title,required this.subtitle,required this.image,});

  @override
  Widget build(BuildContext context) {
    return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      AppImages.nasehIcon,
                      width: 95,
                      height: 95,
                      fit: BoxFit.scaleDown,
                    ),
                    SizedBox(height: 16),
                    MyText(
                     title,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.03),
                    Padding(
                      padding: const EdgeInsets.all(0.0),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              color: grayColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          SvgPicture.asset(
                           image,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: MyText(
                        subtitle,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.02),
                    // cubit.registerStep == 1 ? PersonalForm(cubit: cubit,) : 
             
                  ],
                );
             
  }
}