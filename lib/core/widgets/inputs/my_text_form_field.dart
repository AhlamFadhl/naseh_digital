import 'package:flutter/material.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/widgets/inputs/base_text_field.dart';

/// Standard outlined form field.
class MyTextFormField extends StatelessWidget {
  const MyTextFormField({
    super.key,
    required this.controller,
    required this.validator,
    required this.placeHolder,
    this.suffexIcon,
    this.prefexIcon,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.enabled = true,
    this.textDirection = TextDirection.rtl,
    this.placeholderDirection = TextDirection.rtl,
    this.suffexIconFunction,
    this.maxLines,
    this.backgroundColor = grayColor,
    this.onChanged,
    this.onSubmit,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
    this.fontSize = 14,
    this.focusNode,
    this.maxLength,
  });

  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final String placeHolder;
  final Widget? suffexIcon;
  final Widget? prefexIcon;
  final bool obscure;
  final TextInputType keyboardType;
  final bool enabled;
  final TextDirection textDirection;
  final TextDirection placeholderDirection;
  final VoidCallback? suffexIconFunction;
  final int? maxLines;
  final Color backgroundColor;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmit;
  final bool autofocus;
  final TextAlign textAlign;
  final double fontSize;
  final FocusNode? focusNode;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return BaseTextField(
      controller: controller,
      validator: validator,
      hint: placeHolder,
      palette: FieldPalette.form,
      backgroundColor: backgroundColor,
      prefix: prefexIcon,
      suffix: suffexIcon,
      onSuffixTap: suffexIconFunction,
      obscure: obscure,
      keyboardType: keyboardType,
      enabled: enabled,
      maxLines: maxLines,
      maxLength: maxLength,
      onChanged: onChanged,
      onSubmit: onSubmit,
      textDirection: textDirection,
      hintDirection: placeholderDirection,
      textAlign: textAlign,
      fontSize: fontSize,
      // Kept from the original widget: the form field always auto-focuses.
      autofocus: true,
      focusNode: autofocus ? focusNode : null,
      hideCounter: true,
    );
  }
}
