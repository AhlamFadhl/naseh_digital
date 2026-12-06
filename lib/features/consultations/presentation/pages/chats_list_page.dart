import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/features/consultations/domain/strategies/chat_filter_strategy.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chats_list_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chats_list_state.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/chat_empty_states.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/chat_filter_chip.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/consultation_tile.dart';
import 'package:naseh_digital/core/widgets/no_connection.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class ChatsListPage extends StatelessWidget {
  const ChatsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatsListCubit>()..load(),
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: BlocBuilder<ChatsListCubit, ChatsListState>(
          builder: (context, state) => _body(context, state),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      surfaceTintColor: appColor,
      backgroundColor: appColor,
      title: const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Text('الاستشارات'),
      ),
      titleSpacing: 20,
      automaticallyImplyLeading: false,
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: IconButton(
            onPressed: () => context.pushNamed(RouteNames.categories),
            icon: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, ChatsListState state) {
    if (state.status == ChatsListStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: context.read<ChatsListCubit>().refresh,
      child: _refreshableContent(state),
    );
  }

  /// Every child is scrollable so the pull-to-refresh gesture always works,
  /// even on the empty and no-connection screens.
  Widget _refreshableContent(ChatsListState state) {
    return switch (state.status) {
      ChatsListStatus.loaded when state.all.isNotEmpty => _ChatsContent(
        state: state,
      ),
      ChatsListStatus.failure => const _FullHeightScroll(child: NoConnection()),
      _ => const _FullHeightScroll(child: NoChats()),
    };
  }
}

/// Centers [child] in a scroll view that fills the screen and can always be
/// pulled down.
class _FullHeightScroll extends StatelessWidget {
  const _FullHeightScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(child: child),
            ),
          ),
    );
  }
}

class _ChatsContent extends StatelessWidget {
  const _ChatsContent({required this.state});

  final ChatsListState state;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _FilterRow(state: state),
          const SizedBox(height: 20),
          _ConsultationsList(state: state),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.state});

  final ChatsListState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChatsListCubit>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _chip(cubit, 'الكل', ChatFilter.all),
        _chip(cubit, 'غير مقروءة ${state.unreadCount}', ChatFilter.unread),
        _chip(cubit, 'المفضلة', ChatFilter.favorites),
      ],
    );
  }

  Widget _chip(ChatsListCubit cubit, String title, ChatFilter filter) {
    return ChatFilterChip(
      title: title,
      isSelected: state.filter == filter,
      onTap: () => cubit.selectFilter(filter),
    );
  }
}

class _ConsultationsList extends StatelessWidget {
  const _ConsultationsList({required this.state});

  final ChatsListState state;

  @override
  Widget build(BuildContext context) {
    final items = state.visible;
    if (items.isEmpty) return _emptyFor(context, state.filter);
    final cubit = context.read<ChatsListCubit>();
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 20),
      itemBuilder:
          (_, i) =>
              ConsultationTile(consultation: items[i], onClosed: cubit.refresh),
    );
  }

  Widget _emptyFor(BuildContext context, ChatFilter filter) {
    final half = MediaQuery.of(context).size.height * 0.5;
    return switch (filter) {
      ChatFilter.unread => SizedBox(height: half, child: const NoUnreadChats()),
      ChatFilter.favorites => SizedBox(
        height: half,
        child: const NoFavoriteChats(),
      ),
      ChatFilter.all => const NoChats(),
    };
  }
}
