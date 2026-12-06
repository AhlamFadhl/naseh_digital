import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// Bottom bar: attachment menu + message field.
class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onPickCamera,
    required this.onPickGallery,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onPickCamera;
  final VoidCallback onPickGallery;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: chatColor,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          SpeedDial(
            elevation: 0,
            activeIcon: Icons.close,
            backgroundColor: chatColor,
            icon: Icons.add_rounded,
            children: [
              SpeedDialChild(
                child: const Icon(Icons.camera_alt),
                label: 'التقاط صورة',
                onTap: onPickCamera,
              ),
              SpeedDialChild(
                child: const Icon(Icons.photo),
                label: 'المعرض',
                onTap: onPickGallery,
              ),
            ],
          ),
          Expanded(
            child: MyTextFormFieldMessage(
              controller: controller,
              validator: (value) =>
                  Validators.required(value, 'اكتب رد اولاً'),
              placeHolder: 'اكتب رسالتك هنا ..',
              backgroundColor: Colors.white,
              onSubmit: (_) => onSend(),
            ),
          ),
        ],
      ),
    );
  }
}
