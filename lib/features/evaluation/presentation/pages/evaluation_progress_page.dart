import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_state.dart';
import 'package:naseh_digital/features/evaluation/presentation/widgets/evaluation_widgets.dart';

/// Lists every evaluation group with how many of its questions are answered.
/// Can be opened from any evaluation screen; tapping a group jumps to it.
class EvaluationProgressPage extends StatefulWidget {
  const EvaluationProgressPage({super.key});

  @override
  State<EvaluationProgressPage> createState() => _EvaluationProgressPageState();
}

class _EvaluationProgressPageState extends State<EvaluationProgressPage> {
  @override
  void initState() {
    super.initState();
    context.read<EvaluationCubit>().ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildEvaluationAppBar(
        context,
        title: 'مجموعات التقييم',
        showProgressButton: false,
      ),
      body: BlocBuilder<EvaluationCubit, EvaluationState>(
        builder: (context, state) => switch (state.loadStatus) {
          EvaluationLoadStatus.ready => _GroupsList(state: state),
          EvaluationLoadStatus.failure => _RetryView(
              onRetry: context.read<EvaluationCubit>().ensureLoaded,
            ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _GroupsList extends StatelessWidget {
  const _GroupsList({required this.state});

  final EvaluationState state;

  @override
  Widget build(BuildContext context) {
    final groups = state.groupsProgress;
    final currentGroupId = state.current?.groupId;
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: groups.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i == 0) return _OverallSummary(state: state);
        final group = groups[i - 1];
        return GroupProgressTile(
          progress: group,
          isCurrent: group.groupId == currentGroupId,
          onTap: () => _openGroup(context, group.groupId),
        );
      },
    );
  }

  void _openGroup(BuildContext context, int groupId) {
    if (context.read<EvaluationCubit>().goToGroup(groupId)) {
      context.goNamed(RouteNames.evaluationQuestion);
    }
  }
}

class _OverallSummary extends StatelessWidget {
  const _OverallSummary({required this.state});

  final EvaluationState state;

  @override
  Widget build(BuildContext context) {
    final total = state.questions.length;
    final answered = state.answeredCount;
    return Column(
      children: [
        HighlightedCount(
          prefix: 'أجبت على',
          count: answered,
          suffix: 'من $total سؤال',
        ),
        const SizedBox(height: 10),
        _ProgressBar(value: total == 0 ? 0 : answered / total),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// One group row: image, name, `answered/total` and a progress bar.
class GroupProgressTile extends StatelessWidget {
  const GroupProgressTile({
    super.key,
    required this.progress,
    required this.isCurrent,
    required this.onTap,
  });

  final EvaluationGroupProgress progress;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCurrent ? chatColor : lightColor2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isCurrent ? secondColor : dividerColor),
        ),
        child: Row(
          children: [
            GroupImage(groupId: progress.groupId, size: 44),
            const SizedBox(width: 12),
            Expanded(child: _details()),
            const SizedBox(width: 8),
            _statusIcon(),
          ],
        ),
      ),
    );
  }

  Widget _details() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: MyText(
                progress.groupName,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            MyText(
              '${progress.totalCount}/${progress.answeredCount}',
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: progress.isComplete ? sucsessColor : textColor,
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ProgressBar(value: progress.ratio, height: 8),
      ],
    );
  }

  Widget _statusIcon() {
    return Icon(
      progress.isComplete
          ? Icons.check_circle_rounded
          : Icons.chevron_left_rounded,
      color: progress.isComplete ? sucsessColor : grayLeftColor,
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, this.height = 12});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9.5),
      child: LinearProgressIndicator(
        value: value,
        minHeight: height,
        color: progressColor.withValues(alpha: 0.77),
        backgroundColor: lightColor,
      ),
    );
  }
}

class _RetryView extends StatelessWidget {
  const _RetryView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MyText('تعذر تحميل الأسئلة', fontSize: 16),
            const SizedBox(height: 20),
            MyButton(title: 'إعادة المحاولة', onTap: onRetry),
          ],
        ),
      ),
    );
  }
}
