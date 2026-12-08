import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_state.dart';
import 'package:naseh_digital/features/evaluation/presentation/widgets/evaluation_widgets.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';

class EvaluationStartPage extends StatefulWidget {
  const EvaluationStartPage({super.key});

  @override
  State<EvaluationStartPage> createState() => _EvaluationStartPageState();
}

class _EvaluationStartPageState extends State<EvaluationStartPage> {
  @override
  void initState() {
    super.initState();
    context.read<EvaluationCubit>().ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    final gap = MediaQuery.of(context).size.height * 0.05;
    return Scaffold(
      appBar: buildEvaluationAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            StarsHero(
              child: Image.asset(
                AppImages.nasehIcon,
                width: 95,
                height: 95,
                fit: BoxFit.scaleDown,
              ),
            ),
            SizedBox(height: gap),
            const _Greeting(),
            const SizedBox(height: 20),
            const _Description(),
            SizedBox(height: gap),
            BlocBuilder<EvaluationCubit, EvaluationState>(
              builder:
                  (context, state) => MyButton(
                    loading: state.loadStatus == EvaluationLoadStatus.loading,
                    title: 'لنبدء',
                    onTap: () => _start(context, state),
                  ),
            ),
            const SizedBox(height: 8),
            const SkipEvaluationButton(),
          ],
        ),
      ),
    );
  }

  void _start(BuildContext context, EvaluationState state) {
    final cubit = context.read<EvaluationCubit>();
    cubit.clearPendingCategory();
    if (state.hasQuestions) {
      context.pushReplacementNamed(RouteNames.evaluationQuestion);
    } else {
      cubit.ensureLoaded();
    }
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MyText('مرحباً بكـ ', fontSize: 24, fontWeight: FontWeight.w900),
        RotationTransition(
          turns: const AlwaysStoppedAnimation(9),
          child: MyText('🖐'),
        ),
      ],
    );
  }
}

class _Description extends StatelessWidget {
  const _Description();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 300,
          child: MyText(
            'دعنا نبدأ معًا رحلة تقييم مشروعك بدقة!',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 300,
          child: MyText(
            'أجب على مجموعة من الأسئلة لتكتشف نقاط القوة والتحديات في مشروعك، ثم احصل على استشارة من خبير متخصص لمساعدتك على التطوير.',
            fontSize: 16,
            textAlign: TextAlign.justify,
          ),
        ),
      ],
    );
  }
}
