import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/features/home/presentation/cubits/home_cubit.dart';
import 'package:naseh_digital/features/home/presentation/cubits/home_state.dart';
import 'package:naseh_digital/features/home/presentation/widgets/home_sections.dart';
import 'package:naseh_digital/core/widgets/gradiant.dart';
import 'package:naseh_digital/core/widgets/no_connection.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HomeCubit>()..load(),
      child: Scaffold(
        body: BlocConsumer<HomeCubit, HomeState>(
          listener: (context, state) {},
          //  listenWhen: (p, c) => p.status != c.status && c.isUserSuspended,
          //listener: _onSuspended,
          builder:
              (context, state) => Stack(
                children: [
                  const Gradiant(),
                  SafeArea(
                    child: RefreshIndicator(
                      onRefresh: context.read<HomeCubit>().refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: _children(context, state),
                      ),
                    ),
                  ),
                ],
              ),
        ),
      ),
    );
  }

  void _onSuspended(BuildContext context, HomeState state) {
    sl<ToastService>().showMessage(state.failure!.message);
    context.go(RouteNames.firstPath);
  }

  List<Widget> _children(BuildContext context, HomeState state) {
    return [
      HomeHeader(
        user: state.user,
        hasNewNotification: state.hasNewNotification,
        onNotificationsTap: () => _openNotifications(context),
      ),
      const UpdateBanner(),
      HomeSearchBar(consultants: state.consultants),
      const SizedBox(height: 4),
      const HomeBanner(),
      const SizedBox(height: 20),
      _content(state),
    ];
  }

  void _openNotifications(BuildContext context) {
    context.read<HomeCubit>().markNotificationsSeen();
    context.pushNamed(RouteNames.notification);
  }

  Widget _content(HomeState state) {
    return switch (state.status) {
      HomeStatus.loading => const Center(child: CircularProgressIndicator()),
      HomeStatus.failure => const NoConnection(),
      HomeStatus.loaded => Column(
        children: [
          CategoriesSection(categories: state.categories),
          const SizedBox(height: 20),
          FeaturedAdvisorsSection(
            featured: state.featuredConsultants,
            all: state.consultants,
            hasMore: state.hasMoreAdvisors,
          ),
        ],
      ),
    };
  }
}
