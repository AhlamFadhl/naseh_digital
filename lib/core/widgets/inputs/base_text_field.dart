import 'package:flutter/material.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// Colors that differ between the text field variants.
class FieldPalette {
  const FieldPalette({
    required this.enabledBorder,
    required this.focusedBorder,
    required this.errorBorder,
    required this.hintColor,
  });

  /// Outlined field with a brand-colored focus border.
  static const FieldPalette form = FieldPalette(
    enabledBorder: grayColor,
    focusedBorder: primaryColor,
    errorBorder: Colors.red,
    hintColor: Color(0xff75818F),
  );

  /// Borderless field used inside the chat bar.
  static const FieldPalette message = FieldPalette(
    enabledBorder: Colors.white,
    focusedBorder: Colors.white,
    errorBorder: Colors.white,
    hintColor: Color(0xff6B779A),
  );

  final Color enabledBorder;
  final Color focusedBorder;
  final Color errorBorder;
  final Color hintColor;
}

/// The single text field implementation behind all the app's text inputs.
/// A suffix icon on an obscured field toggles password visibility.
class BaseTextField extends StatefulWidget {
  const BaseTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.palette,
    required this.backgroundColor,
    this.validator,
    this.prefix,
    this.suffix,
    this.onSuffixTap,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.enabled = true,
    this.maxLines,
    this.maxLength,
    this.onChanged,
    this.onSubmit,
    this.textDirection = TextDirection.rtl,
    this.hintDirection = TextDirection.rtl,
    this.textAlign = TextAlign.start,
    this.fontSize = 14,
    this.autofocus = false,
    this.focusNode,
    this.hideCounter = false,
  });

  final TextEditingController controller;
  final String hint;
  final FieldPalette palette;
  final Color backgroundColor;
  final FormFieldValidator<String>? validator;
  final Widget? prefix;
  final Widget? suffix;
  final VoidCallback? onSuffixTap;
  final bool obscure;
  final TextInputType keyboardType;
  final bool enabled;
  final int? maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmit;
  final TextDirection textDirection;
  final TextDirection hintDirection;
  final TextAlign textAlign;
  final double fontSize;
  final bool autofocus;
  final FocusNode? focusNode;
  final bool hideCounter;

  @override
  State<BaseTextField> createState() => _BaseTextFieldState();
}

class _BaseTextFieldState extends State<BaseTextField> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: TextFormField(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        maxLength: widget.maxLength,
        textDirection: widget.textDirection,
        controller: widget.controller,
        cursorColor: primaryColor,
        textAlign: widget.textAlign,
        style: TextStyle(color: Colors.black, fontSize: widget.fontSize),
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onSubmit,
        enabled: widget.enabled,
        obscureText: widget.obscure && !_showPassword,
        validator: widget.validator,
        keyboardType: widget.keyboardType,
        maxLines: widget.obscure ? 1 : widget.maxLines,
        decoration: _decoration(),
      ),
    );
  }

  InputDecoration _decoration() {
    final palette = widget.palette;
    return InputDecoration(
      counterText: widget.hideCounter ? '' : null,
      border: _border(palette.focusedBorder),
      enabledBorder: _border(palette.enabledBorder),
      focusedBorder: _border(palette.focusedBorder),
      disabledBorder: _border(palette.enabledBorder),
      errorBorder: _border(palette.errorBorder),
      filled: true,
      fillColor: widget.backgroundColor,
      hintText: widget.hint,
      hintStyle: TextStyle(
        color: palette.hintColor,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
      hintTextDirection: widget.hintDirection,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      suffixIcon: _suffixIcon(),
      prefixIcon: widget.prefix,
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color),
    );
  }

  Widget? _suffixIcon() {
    final suffix = widget.suffix;
    if (suffix == null) return null;
    return IconButton(
      padding: const EdgeInsets.all(8),
      onPressed: widget.obscure ? _togglePassword : widget.onSuffixTap,
      icon: suffix,
    );
  }

  void _togglePassword() => setState(() => _showPassword = !_showPassword);
}
