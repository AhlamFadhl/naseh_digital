import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:naseh_digital/features/notifications/presentation/cubits/notifications_state.dart';
import 'package:naseh_digital/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/no_connection.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotificationsCubit>()..load(),
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) => _body(context, state),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('الاشعارات'),
      automaticallyImplyLeading: false,
      backgroundColor: appColor,
      titleSpacing: 20,
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: IconButton(
            onPressed: context.pop,
            icon: SvgPicture.asset(AppImages.left),
          ),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, NotificationsState state) {
    if (state.status == NotificationsStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: context.read<NotificationsCubit>().refresh,
      child: _loadedOrFailed(state),
    );
  }

  Widget _loadedOrFailed(NotificationsState state) {
    if (state.status == NotificationsStatus.failure) {
      return const Center(child: NoConnection());
    }
    if (state.notifications.isEmpty) return const Center(child: NoNotifications());
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 20),
      itemCount: state.notifications.length,
      separatorBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Divider(
          color: dividerColor.withValues(alpha: 0.12),
          thickness: 4,
        ),
      ),
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: NotificationTile(notification: state.notifications[i]),
      ),
    );
  }
}
