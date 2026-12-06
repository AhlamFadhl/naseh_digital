import 'package:flutter/material.dart';
import 'package:naseh_digital/core/constants/country_codes.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';

/// Phone number input with a country dial-code picker.
class PhoneNumberField extends StatefulWidget {
  const PhoneNumberField({
    super.key,
    required this.controller,
    required this.validator,
    required this.initialDialCode,
    required this.onDialCodeChanged,
  });

  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final String initialDialCode;
  final ValueChanged<String> onDialCodeChanged;

  @override
  State<PhoneNumberField> createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  late String _dialCode = widget.initialDialCode;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _dialCodePicker(),
        const SizedBox(width: 8),
        Expanded(
          child: MyTextFormField(
            controller: widget.controller,
            validator: widget.validator,
            placeHolder: 'رقم الجوال',
            keyboardType: TextInputType.phone,
          ),
        ),
      ],
    );
  }

  Widget _dialCodePicker() {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: grayColor,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _dialCode,
          dropdownColor: Colors.white,
          items: countryList.map(_menuItem).toList(),
          onChanged: _onSelected,
        ),
      ),
    );
  }

  DropdownMenuItem<String> _menuItem(Map<String, dynamic> country) {
    return DropdownMenuItem<String>(
      value: country['dial_code'] as String?,
      child: Row(
        children: [
          Text(
            (country['flag'] as String?) ?? '',
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(width: 6),
          Text(
            (country['dial_code'] as String?) ?? '',
            textDirection: TextDirection.ltr,
          ),
        ],
      ),
    );
  }

  void _onSelected(String? dialCode) {
    if (dialCode == null) return;
    setState(() => _dialCode = dialCode);
    widget.onDialCodeChanged(dialCode);
  }
}
