import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/network/image_url.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_image.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:timeago/timeago.dart' as timeago;

/// One consultation row in the chats list.
class ConsultationTile extends StatelessWidget {
  const ConsultationTile({
    super.key,
    required this.consultation,
    this.onClosed,
  });

  final Consultation consultation;

  /// Called when the user comes back from the chat screen.
  final VoidCallback? onClosed;

  @override
  Widget build(BuildContext context) {
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    return InkWell(
      customBorder: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsetsDirectional.only(top: 10, bottom: 10, end: 10),
        decoration: _decoration(),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: SvgPicture.asset(
                '${AppImages.path}cat${consultation.categoryId}.svg',
                fit: BoxFit.scaleDown,
              ),
            ),
            Expanded(child: _details()),
            _trailing(),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    await context.pushNamed(RouteNames.chat, extra: consultation);
    onClosed?.call();
  }

  BoxDecoration _decoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: shadowColor.withValues(alpha: 0.06),
          spreadRadius: 6,
          blurRadius: 40,
          offset: const Offset(0, 13),
        ),
      ],
    );
  }

  Widget _details() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MyText(
          ' استشارة ${consultation.categoryName}',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: 8),
        MyText(
          consultation.title,
          fontSize: 12,
          fontWeight: FontWeight.normal,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        _consultantInfo(),
      ],
    );
  }

  Widget _consultantInfo() {
    final consultant = consultation.consultant;
    if (consultant == null) {
      return MyText(
        'لم يتم تعيين استشاري بعد',
        fontSize: 11,
        color: grayTextColor,
      );
    }
    return Row(
      children: [
        Container(
          width: 33,
          height: 33,
          clipBehavior: Clip.antiAliasWithSaveLayer,
          decoration: BoxDecoration(
            color: grayColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white),
          ),
          child: MyImage(
            height: 80,
            width: 115,
            url: resolveImageUrl(consultant.image),
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(child: MyText(consultant.name)),
      ],
    );
  }

  Widget _trailing() {
    return Column(
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 80),
          child: MyText(
            timeago.format(consultation.displayDate, locale: 'ar'),
            color: grayDateColor,
            fontSize: 12,
            maxLines: 2,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.center,
          children: [
            SvgPicture.asset(AppImages.chatGray),
            Positioned(
              bottom: 5,
              child: MyText(
                consultation.hasUnread ? '+${consultation.unreadCount}' : '-',
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
