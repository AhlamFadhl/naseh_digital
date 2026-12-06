import 'package:flutter/material.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class MyCheckbox extends StatefulWidget {
  final bool value;
  final String label;
  final ValueChanged<bool?>? onChanged;
  const MyCheckbox({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  @override
  State<MyCheckbox> createState() => _MyCheckboxState();
}

class _MyCheckboxState extends State<MyCheckbox> {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Transform.scale(
          scale: 1.2,
          child: Checkbox(
            tristate: true, // Example with tristate
            value: widget.value,
            onChanged: widget.onChanged,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8.0)),
            ),
checkColor: Colors.white,
activeColor:primaryColor ,
fillColor:  WidgetStateProperty.resolveWith((states) {
    if (!states.contains(WidgetState.selected)) {
      return uncheckColor.withValues(alpha: 0.10);
    }
    return null;
  }),
            side: WidgetStateBorderSide.resolveWith(
              (states) => BorderSide(
                width: 1.0,
                color: uncheckColor.withValues(alpha: 0.10),
              ),
            ),
          ),
        ),
        MyText(widget.label, fontSize: 14),
      ],
    );
  }
}
