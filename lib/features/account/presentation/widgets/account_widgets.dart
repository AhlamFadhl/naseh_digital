import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// App bar with a title and optional back button, shared by the account pages.
AppBar buildAccountAppBar(
  BuildContext context,
  String title, {
  bool showBackButton = true,
}) {
  return AppBar(
    backgroundColor: appColor,
    surfaceTintColor: appColor,
    automaticallyImplyLeading: false,
    titleSpacing: 20,
    title: Text(title),
    actions: [
      if (showBackButton)
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: IconButton(
            onPressed: context.pop,
            icon: SvgPicture.asset(AppImages.left),
          ),
        ),
    ],
  );
}

/// Grey rounded square holding the header icon of a form page.
class FormHeaderIcon extends StatelessWidget {
  const FormHeaderIcon({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 61,
          width: 69,
          decoration: BoxDecoration(
            color: grayColor,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child,
      ],
    );
  }
}

class AccountMenuItem extends StatelessWidget {
  const AccountMenuItem({
    super.key,
    required this.title,
    required this.svgImage,
    required this.onTap,
  });

  final String title;
  final String svgImage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ListTile(
        leading: Container(
          height: 40,
          width: 40,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: lightColor2,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SvgPicture.asset(svgImage),
        ),
        title: MyText(title, fontWeight: FontWeight.w700),
        trailing: Icon(Icons.chevron_right_rounded, color: grayLeftColor),
      ),
    );
  }
}

/// Asks for confirmation; resolves to `true` when the user chose to log out.
Future<bool> confirmLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.white,
      title: MyText(
        'تأكيد تسجيل الخروج',
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: MyText('الغاء', color: grayTextColor2),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: MyText('خروج', color: textErrorColor),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
