import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/widgets/plain_app_bar.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class FirstPage extends StatelessWidget {
  const FirstPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildPlainAppBar(),
      body: Stack(
        alignment: AlignmentDirectional.bottomCenter,
        children: [
          Image.asset(
            AppImages.firstImage,
            width: double.infinity,
            fit: BoxFit.contain,
            color: primaryColor.withValues(alpha: 0.2),
            colorBlendMode: BlendMode.softLight,
          ),
          Container(
            padding: const EdgeInsets.all(0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [primaryColor.withValues(alpha: 0.15), Colors.white],
                stops: [0.1, 0.58],
                tileMode: TileMode.repeated,
              ),
            ),
          ),
          ListView(
            shrinkWrap: false,
            // mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),
              Image.asset(
                AppImages.logoNaseh,
                width: 256,
                height: 140,
                fit: BoxFit.scaleDown,
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),
              MyText(
                'نساعــــــــــــــــدك',
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: primaryColor,
                textAlign: TextAlign.center,
              ),
              MyText(
                'لتبدء أول خطـــوة ',
                fontSize: 32,
                fontWeight: FontWeight.normal,
                color: primaryColor,
                textAlign: TextAlign.center,
              ),
              MyText(
                'نحو تطوير مشروعـــــــــك ...',
                fontSize: 20,
                fontWeight: FontWeight.normal,
                color: primaryColor,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.2),
              /*     Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: MyButton(
                  title: 'Ã˜ÂªÃ˜Â³Ã˜Â¬Ã™Å Ã™â€ž Ã˜Â§Ã™â€žÃ˜Â¯Ã˜Â®Ã™Ë†Ã™â€ž',
                  onTap: () {
                    _continueToLogin(context);
                  },
                ),
              ),
              const SizedBox(height: 20),*/
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: MyButton(
                  title: 'انشاء حساب جديد',
                  // textColor: primaryColor,
                  onTap: () {
                    context.pushNamed(RouteNames.register);
                  },
                  // color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
              //   const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MyText('هل لديك حساب بالفعل ؟ ', fontSize: 14),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      minimumSize: Size(50, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      alignment: Alignment.centerLeft,
                    ),
                    onPressed: () {
                      _continueToLogin(context);
                    },
                    child: MyText(
                      'تسجيل الدخول',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      textDecoration: TextDecoration.underline,
                      lineThrough: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Signed-in users skip the login form.
void _continueToLogin(BuildContext context) {
  final session = sl<SessionManager>();
  if (session.currentUser == null) {
    context.pushNamed(RouteNames.login);
  } else if (session.isEvaluated) {
    context.goNamed(RouteNames.home);
  } else {
    context.pushNamed(RouteNames.evaluation);
  }
}
