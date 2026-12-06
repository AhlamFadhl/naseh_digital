import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/network/image_url.dart';
import 'package:naseh_digital/core/services/url_launcher_service.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/image_gallery_page.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:timeago/timeago.dart' as timeago;

/// A single chat message. Consultant replies are aligned to the end.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.reply});

  final ChatReply reply;

  @override
  Widget build(BuildContext context) {
    final alignment = reply.isFromConsultant
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 50, maxWidth: 233),
            child: Column(
              crossAxisAlignment: alignment,
              children: [_bubble(context), _statusRow()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(BuildContext context) {
    final fromConsultant = reply.isFromConsultant;
    return Container(
      constraints: const BoxConstraints(minWidth: 50, maxWidth: 233),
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
          _text(context),
          if (reply.imagePaths.isNotEmpty) _images(context),
        ],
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

  Widget _images(BuildContext context) {
    final paths = reply.imagePaths;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: paths.length,
        padding: const EdgeInsets.all(4),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        children: [
          for (var i = 0; i < paths.length; i++)
            GestureDetector(
              onTap: () => _openGallery(context, i),
              child: Image.network(
                resolveImageUrl(paths[i]),
                width: 200,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
  }

  void _openGallery(BuildContext context, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageGalleryPage(
          imagePaths: reply.imagePaths,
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
