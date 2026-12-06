import 'package:flutter/material.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';


class MyText extends StatelessWidget {
  final String? text;
  final double? fontSize;
  final Color color;
  final TextAlign? textAlign;
  final Function()? onTap;
  final FontWeight? fontWeight;
  final String? fontFamily;
  final int? maxLines;
  final double? height;
  final bool? lineThrough;
  final TextOverflow? overflow;
  final TextDecoration textDecoration;
  const MyText(this.text,
      {super.key,
      this.fontSize,
      this.color = textColor,
      this.textAlign = TextAlign.start,
      this.onTap,
      this.fontWeight,
      this.fontFamily,
      this.maxLines,
      this.lineThrough,
      this.textDecoration = TextDecoration.lineThrough,
      this.overflow,
      this.height
      });

  @override
  Widget build(BuildContext context) {
    final fs = fontSize ?? 14;
    return Text(
      
      text ?? '',
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
      style: TextStyle(
          decoration: lineThrough != null ? textDecoration : null,
          color: color,
          fontSize: fs,
          overflow: overflow,
          fontWeight: fontWeight,
          fontFamily: fontFamily,
          height: height),
      maxLines: maxLines,
    );
  }
}
