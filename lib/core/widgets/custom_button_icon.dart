import 'package:flutter/material.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class CustomButtonIconWidget extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final bool loading;
  final Color? color;
  final Color textColor;
  final double padding;
  final double margin;
  final double height;
  final double width;
  final double? widthBorder;
  final double elevation;
  final double radius;
  final double textSize;
  final FontWeight? fontWeight;
  final Widget icon;

  const CustomButtonIconWidget(
      {super.key,
      required this.title,
      required this.onPressed,
      this.loading = false,
      this.color = primaryColor,
      this.fontWeight,
      this.textColor = Colors.white,
      this.width = double.infinity,
      this.widthBorder,
      this.height = 56,
      this.textSize = 16,
      this.radius = 10,
      this.elevation = 0,
      this.padding = 0,
      this.margin = 0,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.symmetric(horizontal: padding),
      margin: EdgeInsets.symmetric(horizontal: margin),
      alignment: Alignment.center,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
         // border: Border.all(color: primaryColor.withOpacity(0.5)),
          ),
      child: TextButton(
        onPressed: onPressed,
        child: loading
            ? CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade100))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(
                    width: 5,
                  ),
                  MyText(
                    title,
                    textAlign: TextAlign.center,
                    color: textColor,
                  ),
                ],
              ),
      ),
    );
  }
}
