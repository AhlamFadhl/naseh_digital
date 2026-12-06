import 'dart:io';

import 'package:flutter/material.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// Thumbnails of images picked for the next reply, with a remove button.
class ChatAttachmentsGrid extends StatelessWidget {
  const ChatAttachmentsGrid({
    super.key,
    required this.filePaths,
    required this.onRemove,
  });

  final List<String> filePaths;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: filePaths.length,
        itemBuilder: (context, index) => _thumbnail(index),
      ),
    );
  }

  Widget _thumbnail(int index) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: lightColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Image.file(File(filePaths[index]), fit: BoxFit.contain),
        ),
        PositionedDirectional(
          top: 0,
          end: 0,
          child: GestureDetector(
            onTap: () => onRemove(index),
            child: CircleAvatar(
              radius: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              child: MyText('x', fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}
