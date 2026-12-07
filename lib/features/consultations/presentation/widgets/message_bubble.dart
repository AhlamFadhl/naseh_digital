import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/network/image_url.dart';
import 'package:naseh_digital/core/services/url_launcher_service.dart';
import 'package:naseh_digital/core/services/voice_player_manager.dart';
import 'package:naseh_digital/core/utils/attachment_utils.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/image_gallery_page.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/voice_message_player.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:timeago/timeago.dart' as timeago;

/// A single chat message. Consultant replies are aligned to the end.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.reply,
    this.voicePlayer,
  });

  final ChatReply reply;
  final VoicePlayerManager? voicePlayer;

  @override
  Widget build(BuildContext context) {
    final alignment = reply.isFromConsultant
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    final maxWidth = reply.hasVoice ? 260.0 : 233.0;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: 50, maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: alignment,
              children: [_bubble(context, maxWidth), _statusRow()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(BuildContext context, double maxWidth) {
    final fromConsultant = reply.isFromConsultant;
    final hasText = reply.text.trim().isNotEmpty;
    final isLocal = reply.imagePaths.isEmpty && reply.localAttachmentPaths.isNotEmpty;
    final attachmentPaths = isLocal ? reply.localAttachmentPaths : reply.imagePaths;
    final imageItems = attachmentPaths.where(isImageFilePath).toList();
    final fileItems = attachmentPaths.where((p) => !isImageFilePath(p)).toList();

    return Container(
      constraints: BoxConstraints(minWidth: 50, maxWidth: maxWidth),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: fromConsultant ? textColor : chatColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(fromConsultant ? 0 : 20),
          bottomRight: Radius.circular(fromConsultant ? 20 : 0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasText) _text(context),
          if (reply.hasVoice)
            _voice(
              hasContentAbove: hasText,
            ),
          if (imageItems.isNotEmpty)
            _images(
              context,
              imageItems,
              isLocal: isLocal,
              hasTextAbove: hasText || reply.hasVoice,
            ),
          if (fileItems.isNotEmpty)
            _files(
              context,
              fileItems,
              isLocal: isLocal,
              hasContentAbove:
                  hasText || reply.hasVoice || imageItems.isNotEmpty,
            ),
        ],
      ),
    );
  }

  Widget _voice({required bool hasContentAbove}) {
    final isLocalVoice =
        reply.voicePath.isEmpty && reply.localVoicePath.isNotEmpty;
    final source =
        isLocalVoice ? reply.localVoicePath : resolveVoiceUrl(reply.voicePath);
    return Padding(
      padding: EdgeInsets.only(top: hasContentAbove ? 8 : 0),
      child: VoiceMessagePlayer(
        source: source,
        isLocal: isLocalVoice,
        fromConsultant: reply.isFromConsultant,
        player: voicePlayer,
      ),
    );
  }

  Widget _text(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _copyText(context),
      child: Linkify(
        onOpen: (link) => sl<UrlLauncherService>().open(link.url),
        text: reply.text,
        linkStyle: const TextStyle(
          color: Colors.blue,
          decoration: TextDecoration.underline,
        ),
        style: TextStyle(
          color: reply.isFromConsultant ? Colors.white : profileTextColor,
          fontSize: 14,
        ),
      ),
    );
  }

  void _copyText(BuildContext context) {
    Clipboard.setData(ClipboardData(text: reply.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ النص إلى الحافظة')),
    );
  }

  Widget _images(
    BuildContext context,
    List<String> paths, {
    required bool isLocal,
    required bool hasTextAbove,
  }) {
    return Padding(
      padding: EdgeInsets.only(top: hasTextAbove ? 10 : 0),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: paths.length.clamp(1, 3),
        padding: const EdgeInsets.all(4),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          for (var i = 0; i < paths.length; i++)
            GestureDetector(
              onTap: isLocal ? null : () => _openGallery(context, paths, i),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: isLocal
                    ? Image.file(
                        File(paths[i]),
                        width: 200,
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_outlined,
                          color: grayDateColor,
                        ),
                      )
                    : Image.network(
                        resolveImageUrl(paths[i]),
                        width: 200,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _files(
    BuildContext context,
    List<String> paths, {
    required bool isLocal,
    required bool hasContentAbove,
  }) {
    final fromConsultant = reply.isFromConsultant;
    final fgColor = fromConsultant ? Colors.white : textColor;
    final bgColor = fromConsultant
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white;

    return Padding(
      padding: EdgeInsets.only(top: hasContentAbove ? 8 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < paths.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: isLocal
                  ? null
                  : () => sl<UrlLauncherService>().open(
                        resolveImageUrl(paths[i]),
                      ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      _fileIcon(attachmentExtension(paths[i])),
                      size: 20,
                      color: fromConsultant ? Colors.white : primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        attachmentFileName(paths[i]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: fgColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _fileIcon(String ext) {
    return switch (ext) {
      'PDF' => Icons.picture_as_pdf_rounded,
      'DOC' || 'DOCX' => Icons.description_rounded,
      'PPT' || 'PPTX' => Icons.slideshow_rounded,
      'TXT' => Icons.article_rounded,
      _ => Icons.insert_drive_file_rounded,
    };
  }

  void _openGallery(BuildContext context, List<String> imagePaths, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageGalleryPage(
          imagePaths: imagePaths,
          initialIndex: index,
        ),
      ),
    );
  }

  Widget _statusRow() {
    return Row(
      mainAxisAlignment: reply.isFromConsultant
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        reply.isSending
            ? SizedBox(
                width: 10,
                height: 10,
                child: CircularProgressIndicator(
                  strokeWidth: 1,
                  color: doneColor,
                ),
              )
            : Icon(Icons.done_rounded, color: doneColor, size: 10),
        const SizedBox(width: 8),
        MyText(
          timeago.format(
            DateTime.tryParse(reply.sentAt ?? '') ?? DateTime.now(),
            locale: 'ar',
          ),
          textAlign: TextAlign.end,
          fontSize: 12,
          color: profileTextColor,
        ),
      ],
    );
  }
}
