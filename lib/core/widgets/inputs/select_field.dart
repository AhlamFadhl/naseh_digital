import 'package:flutter/material.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/widgets/inputs/option_picker_sheet.dart';

/// Read-only field that opens a bottom sheet to pick one of [values].
class SelectField extends StatefulWidget {
  const SelectField({
    super.key,
    required this.values,
    required this.controller,
    required this.onChanged,
    this.placeholder,
    this.validator,
    this.initialValue,
    this.sheetTitle,
    this.backgroundColor = grayColor,
  });

  final List<String> values;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? placeholder;
  final FormFieldValidator<String>? validator;
  final String? initialValue;
  final String? sheetTitle;
  final Color backgroundColor;

  @override
  State<SelectField> createState() => _SelectFieldState();
}

class _SelectFieldState extends State<SelectField> {
  @override
  void initState() {
    super.initState();
    final initial = widget.initialValue;
    if (initial != null && widget.controller.text != initial) {
      widget.controller.text = initial;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: TextFormField(
        controller: widget.controller,
        readOnly: true,
        validator: widget.validator,
        style: const TextStyle(color: Colors.black, fontSize: 14),
        onTap: _pick,
        decoration: _decoration(),
      ),
    );
  }

  InputDecoration _decoration() {
    return InputDecoration(
      filled: true,
      fillColor: widget.backgroundColor,
      hintText: widget.placeholder,
      hintStyle: const TextStyle(
        color: Color(0xff75818F),
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
      enabledBorder: _border(grayColor),
      border: _border(null),
      suffixIconConstraints: const BoxConstraints(maxWidth: 30),
      suffixIcon: const _ArrowIcon(),
    );
  }

  OutlineInputBorder _border(Color? color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: color == null ? const BorderSide() : BorderSide(color: color),
    );
  }

  Future<void> _pick() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => OptionPickerSheet(
        values: widget.values,
        selectedValue: widget.controller.text,
        title: widget.sheetTitle,
      ),
    );
    if (picked == null) return;
    widget.controller.text = picked;
    widget.onChanged(picked);
  }
}

class _ArrowIcon extends StatelessWidget {
  const _ArrowIcon();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.keyboard_arrow_down_rounded,
      size: 20,
      color: Color(0xff6B7280),
    );
  }
}
