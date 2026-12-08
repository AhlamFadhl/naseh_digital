import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_state.dart';
import 'package:naseh_digital/features/evaluation/presentation/widgets/evaluation_widgets.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/widgets/no_connection.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class EvaluationResultPage extends StatefulWidget {
  const EvaluationResultPage({super.key});

  @override
  State<EvaluationResultPage> createState() => _EvaluationResultPageState();
}

class _EvaluationResultPageState extends State<EvaluationResultPage> {
  @override
  void initState() {
    super.initState();
    context.read<EvaluationCubit>().loadResults();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildEvaluationAppBar(
        context,
        title: ' نتيجة تقييم مشروعك',
        showProgressButton: true,
      ),
      body: SingleChildScrollView(
        child: BlocBuilder<EvaluationCubit, EvaluationState>(
          builder: (context, state) => _content(context, state),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, EvaluationState state) {
    return switch (state.resultsStatus) {
      ResultsStatus.idle || ResultsStatus.loading => const ResultShimmer(),
      ResultsStatus.failure => const Center(child: NoConnection()),
      ResultsStatus.loaded => _Loaded(state: state),
    };
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.state});

  final EvaluationState state;

  @override
  Widget build(BuildContext context) {
    final score = sl<SessionManager>().evaluationResult ?? 0;
    return Column(
      children: [
        const SizedBox(height: 50),
        _ScoreRing(score: score),
        Divider(
          height: 8,
          color: dividerColor.withValues(alpha: 0.12),
          thickness: 8,
        ),
        const SizedBox(height: 10),
        for (final group in state.groupResults)
          GroupResultRow(title: group.name, score: group.score),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: MyButton(
            title: 'التقديم على استشارة',
            onTap: () => context.pushNamed(RouteNames.categories),
          ),
        ),
      ],
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score});

  final double score;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            child: SvgPicture.asset(AppImages.stars2, width: 340, height: 134),
          ),
          CircularProgressIndicator(
            strokeAlign: 4,
            strokeWidth: 20,
            value: score / 100,
            color: progressColor.withValues(alpha: 0.77),
            backgroundColor: lightColor,
          ),
          MyText('$score%', fontSize: 30, fontWeight: FontWeight.w700),
        ],
      ),
    );
  }
}
