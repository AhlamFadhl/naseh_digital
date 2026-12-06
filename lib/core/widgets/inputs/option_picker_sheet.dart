import 'package:flutter/material.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';

/// Bottom sheet listing [values]; pops with the chosen string.
class OptionPickerSheet extends StatefulWidget {
  const OptionPickerSheet({
    super.key,
    required this.values,
    this.selectedValue,
    this.title,
  });

  final List<String> values;
  final String? selectedValue;
  final String? title;

  @override
  State<OptionPickerSheet> createState() => _OptionPickerSheetState();
}

class _OptionPickerSheetState extends State<OptionPickerSheet> {
  late int _selectedIndex = _initialIndex();

  int _initialIndex() {
    final index = widget.values.indexOf(widget.selectedValue ?? '');
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          bottom: 15,
          start: 15,
          end: 15,
          top: 8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _GrabHandle(),
            if (widget.title != null) _Title(text: widget.title!),
            for (var i = 0; i < widget.values.length; i++) _option(i),
            MyButton(title: 'اختيار', onTap: _confirm),
          ],
        ),
      ),
    );
  }

  Widget _option(int index) {
    return _OptionRow(
      label: widget.values[index],
      isSelected: index == _selectedIndex,
      onTap: () => setState(() => _selectedIndex = index),
    );
  }

  void _confirm() {
    if (widget.values.isEmpty) return Navigator.pop(context);
    Navigator.pop(context, widget.values[_selectedIndex]);
  }
}

class _GrabHandle extends StatelessWidget {
  const _GrabHandle();

  @override
  Widget build(BuildContext context) {
    return Align(
      child: Container(
        height: 3,
        width: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.grey.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? primaryColor
                  : Colors.grey.withValues(alpha: 0.1),
            ),
            color: isSelected
                ? primaryColor.withValues(alpha: 0.1)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _RadioDot(isSelected: isSelected),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? primaryColor : Colors.grey;
    return Container(
      height: 18,
      width: 18,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: color),
      ),
      child: CircleAvatar(
        radius: 8,
        backgroundColor: isSelected ? primaryColor : Colors.transparent,
      ),
    );
  }
}
