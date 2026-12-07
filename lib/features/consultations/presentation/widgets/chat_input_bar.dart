import 'dart:io';

import 'package:flutter/material.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/utils/attachment_utils.dart';

/// WhatsApp-style bottom input bar with attachment picker, inline attachment
/// preview strip, pill text field, quick camera button, and morphing mic/send
/// action button.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onPickCamera,
    required this.onPickGallery,
    this.onPickFile,
    this.attachments = const [],
    this.onRemoveAttachment,
    this.onVoice,
    this.isSending = false,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onPickCamera;
  final VoidCallback onPickGallery;
  final VoidCallback? onPickFile;
  final List<String> attachments;
  final ValueChanged<int>? onRemoveAttachment;
  final VoidCallback? onVoice;
  final bool isSending;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  static const double _buttonSize = 44;

  late bool _hasText;

  bool get _canSend => _hasText || widget.attachments.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.trim().isNotEmpty;
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant ChatInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      _hasText = widget.controller.text.trim().isNotEmpty;
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: chatColor,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              child:
                  widget.attachments.isEmpty
                      ? const SizedBox.shrink()
                      : _buildAttachmentsStrip(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _CircleActionButton(
                    size: _buttonSize,
                    icon: Icons.add_rounded,
                    iconSize: 24,
                    tooltip: 'إرفاق',
                    onTap: () => _showAttachmentSheet(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _buildTextPill()),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    child:
                        _hasText
                            ? const SizedBox.shrink()
                            : Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 8,
                              ),
                              child: _CircleActionButton(
                                size: _buttonSize,
                                icon: Icons.camera_alt_outlined,
                                iconSize: 22,
                                tooltip: 'التقاط صورة',
                                onTap: widget.onPickCamera,
                              ),
                            ),
                  ),
                  const SizedBox(width: 8),
                  _buildPrimaryButton(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentsStrip() {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
        itemCount: widget.attachments.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final path = widget.attachments[index];
          return _AttachmentPreviewTile(
            path: path,
            onRemove:
                widget.onRemoveAttachment == null
                    ? null
                    : () => widget.onRemoveAttachment!(index),
          );
        },
      ),
    );
  }

  Widget _buildTextPill() {
    return Container(
      constraints: const BoxConstraints(minHeight: _buttonSize),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: widget.controller,
              minLines: 1,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              style: const TextStyle(
                fontSize: 14,
                color: textColor,
                height: 1.35,
              ),
              decoration: const InputDecoration(
                hintText: 'اكتب رسالتك هنا ..',
                hintStyle: TextStyle(color: grayDateColor, fontSize: 13),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsetsDirectional.only(
                  start: 16,
                  end: 6,
                  top: 11,
                  bottom: 11,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            height: _buttonSize,
            child: IconButton(
              onPressed: widget.onPickGallery,
              padding: EdgeInsets.zero,
              tooltip: 'المعرض',
              icon: const Icon(
                Icons.photo_outlined,
                size: 22,
                color: darkColor,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton(BuildContext context) {
    return Material(
      color: primaryColor,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap:
            widget.isSending
                ? null
                : () {
                  if (_canSend) {
                    widget.onSend();
                  } else if (widget.onVoice != null) {
                    widget.onVoice!();
                  } else {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('الرسائل الصوتية غير متاحة حالياً'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                  }
                },
        child: Container(
          width: _buttonSize,
          height: _buttonSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder:
                (child, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
            child:
                widget.isSending
                    ? const SizedBox(
                      key: ValueKey('sending'),
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                    : _canSend
                    ? const Icon(
                      Icons.send_rounded,
                      key: ValueKey('send'),
                      color: Colors.white,
                      size: 20,
                    )
                    : const Icon(
                      Icons.mic_rounded,
                      key: ValueKey('mic'),
                      color: Colors.white,
                      size: 22,
                    ),
          ),
        ),
      ),
    );
  }

  void _showAttachmentSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (sheetContext) => SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _AttachmentOption(
                    icon: Icons.camera_alt_rounded,
                    label: 'التقاط صورة',
                    color: primaryColor,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      widget.onPickCamera();
                    },
                  ),
                  _AttachmentOption(
                    icon: Icons.photo_library_rounded,
                    label: 'المعرض',
                    color: secondColor,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      widget.onPickGallery();
                    },
                  ),
                  if (widget.onPickFile != null)
                    _AttachmentOption(
                      icon: Icons.insert_drive_file_rounded,
                      label: 'ملف',
                      color: doneColor,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        widget.onPickFile!();
                      },
                    ),
                ],
              ),
            ),
          ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.size,
    required this.icon,
    required this.iconSize,
    required this.onTap,
    this.tooltip,
  });

  final double size;
  final IconData icon;
  final double iconSize;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Center(child: Icon(icon, size: iconSize, color: darkColor)),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class _AttachmentPreviewTile extends StatelessWidget {
  const _AttachmentPreviewTile({
    required this.path,
    required this.onRemove,
  });

  final String path;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final isImage = isImageFilePath(path);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        isImage ? _buildImageCard() : _buildFileCard(),
        if (onRemove != null)
          PositionedDirectional(
            top: -4,
            end: -4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: darkColor.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.close_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImageCard() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder:
            (_, __, ___) => const Center(
              child: Icon(
                Icons.image_outlined,
                color: grayDateColor,
                size: 26,
              ),
            ),
      ),
    );
  }

  Widget _buildFileCard() {
    final name = attachmentFileName(path);
    final ext = attachmentExtension(path);
    final (icon, color) = _fileVisuals(ext);
    return Container(
      height: 64,
      constraints: const BoxConstraints(minWidth: 120, maxWidth: 190),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                if (ext.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    ext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: grayDateColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  (IconData, Color) _fileVisuals(String ext) {
    return switch (ext) {
      'PDF' => (Icons.picture_as_pdf_rounded, textErrorColor),
      'DOC' || 'DOCX' => (Icons.description_rounded, doneColor),
      'PPT' || 'PPTX' => (Icons.slideshow_rounded, secondColor),
      'TXT' => (Icons.article_rounded, primaryColor),
      _ => (Icons.insert_drive_file_rounded, primaryColor),
    };
  }
}

class _AttachmentOption extends StatelessWidget {
  const _AttachmentOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
