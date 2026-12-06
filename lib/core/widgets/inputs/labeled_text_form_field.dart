import 'package:flutter/material.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/widgets/inputs/my_text_form_field.dart';

/// A [MyTextFormField] with a bold label above it.
class MyTextFormFieldWithLabel extends StatelessWidget {
  const MyTextFormFieldWithLabel({
    super.key,
    required this.controller,
    required this.validator,
    required this.label,
    this.placeHolder = 'فارغ',
    this.suffexIcon,
    this.prefexIcon,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.mandatory = false,
    this.enabled = true,
    this.maxLines,
    this.backgroundColor = grayColor,
    this.smallLabel,
  });

  final String label;
  final String placeHolder;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final Widget? suffexIcon;
  final Widget? prefexIcon;
  final bool obscure;
  final TextInputType keyboardType;
  final bool mandatory;
  final bool enabled;
  final int? maxLines;
  final Color backgroundColor;
  final String? smallLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labels(),
        const SizedBox(height: 8),
        MyTextFormField(
          controller: controller,
          placeHolder: placeHolder,
          validator: validator,
          suffexIcon: suffexIcon,
          prefexIcon: prefexIcon,
          keyboardType: keyboardType,
          obscure: obscure,
          enabled: enabled,
          maxLines: maxLines,
          backgroundColor: backgroundColor,
        ),
      ],
    );
  }

  Widget _labels() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mandatory ? '$label *' : label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          if (smallLabel != null)
            Text(
              smallLabel!,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.normal,
              ),
            ),
        ],
      ),
    );
  }
}
