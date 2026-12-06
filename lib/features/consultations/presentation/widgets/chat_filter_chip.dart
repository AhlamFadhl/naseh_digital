import 'package:flutter/material.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class ChatFilterChip extends StatelessWidget {
  const ChatFilterChip({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        width: 85,
        height: 29,
        decoration: BoxDecoration(
          color: isSelected ? selectColor : unselectColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: MyText(
          title,
          textAlign: TextAlign.center,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    );
  }
}
