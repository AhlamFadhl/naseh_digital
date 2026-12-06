import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:flutter_svg/svg.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/services/url_launcher_service.dart';
import 'package:naseh_digital/features/notifications/domain/entities/app_notification.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: const Color(0xffFFEBF0),
            borderRadius: BorderRadius.circular(20),
          ),
          child: SvgPicture.asset(AppImages.error),
        ),
        const SizedBox(width: 20),
        Expanded(child: _content()),
        const SizedBox(width: 5),
        MyText(
          timeago.format(notification.displayDate, locale: 'ar'),
          color: grayDateColor,
        ),
      ],
    );
  }

  Widget _content() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MyText(
          notification.title,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
        const SizedBox(height: 5),
        Linkify(
          onOpen: (link) => sl<UrlLauncherService>().open(link.url),
          text: notification.description,
          linkStyle: const TextStyle(
            color: Colors.blue,
            decoration: TextDecoration.underline,
          ),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.normal,
            color: grayTextColor2,
          ),
        ),
      ],
    );
  }
}

class NoNotifications extends StatelessWidget {
  const NoNotifications({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          backgroundColor: lightBlue.withValues(alpha: 0.19),
          radius: 66,
          child: SvgPicture.asset(
            AppImages.notificationsEmpty,
            height: 93,
            width: 9,
          ),
        ),
        const SizedBox(height: 8),
        MyText(
          'لاتوجد لديك اي اشعارات',
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ],
    );
  }
}
