import 'package:flutter/material.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/widgets/inputs/base_text_field.dart';

/// Borderless text field used in the chat input bar.
class MyTextFormFieldMessage extends StatelessWidget {
  const MyTextFormFieldMessage({
    super.key,
    required this.controller,
    required this.validator,
    required this.placeHolder,
    this.backgroundColor = lightColor,
    this.maxLines,
    this.onChanged,
    this.onSubmit,
  });

  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final String placeHolder;
  final Color backgroundColor;
  final int? maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmit;

  @override
  Widget build(BuildContext context) {
    return BaseTextField(
      controller: controller,
      validator: validator,
      hint: placeHolder,
      palette: FieldPalette.message,
      backgroundColor: backgroundColor,
      maxLines: maxLines,
      onChanged: onChanged,
      onSubmit: onSubmit,
    );
  }
}
