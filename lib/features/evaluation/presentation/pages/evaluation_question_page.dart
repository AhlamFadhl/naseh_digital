import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
import 'package:naseh_digital/features/evaluation/domain/services/evaluation_scoring.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_state.dart';
import 'package:naseh_digital/features/evaluation/presentation/widgets/evaluation_widgets.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_checkbox.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class EvaluationQuestionPage extends StatelessWidget {
  const EvaluationQuestionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EvaluationCubit, EvaluationState>(
      listenWhen: (p, c) =>
          p.event != c.event &&
          c.event?.kind == EvaluationEventKind.openGroupFinish,
      listener: _onEvent,
      builder: (context, state) {
        if (state.loadStatus == EvaluationLoadStatus.failure) {
          return Scaffold(
            appBar: buildEvaluationAppBar(context, title: 'تقييم المشروع'),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const MyText('تعذر تحميل الأسئلة', fontSize: 16),
                    const SizedBox(height: 20),
                    MyButton(
                      title: 'إعادة المحاولة',
                      onTap: () =>
                          context.read<EvaluationCubit>().ensureLoaded(),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final question = state.current;
        if (question == null) {
          return Scaffold(
            appBar: buildEvaluationAppBar(context, title: 'تقييم المشروع'),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: buildEvaluationAppBar(context, title: 'تقييم المشروع'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: _body(context, state, question),
          ),
        );
      },
    );
  }

  void _onEvent(BuildContext context, EvaluationState state) {
    final event = state.event!;
    context.pushReplacementNamed(
      RouteNames.evaluationFinish,
      pathParameters: {
        'grpNo': '${event.groupId}',
        'title': event.groupName,
      },
    );
  }

  Widget _body(
    BuildContext context,
    EvaluationState state,
    EvaluationQuestion question,
  ) {
    final cubit = context.read<EvaluationCubit>();
    return Column(
      children: [
        StarsHero(
          height: 130,
          stars: AppImages.starsQuestions,
          child: GroupImage(groupId: question.groupId, size: 64),
        ),
        const SizedBox(height: 20),
        MyText(
          'تقييم ${question.groupName}',
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
        const SizedBox(height: 4),
        _RemainingGroups(groupId: question.groupId),
        const SizedBox(height: 20),
        _Progress(number: question.number),
        const SizedBox(height: 20),
        _QuestionBody(question: question, onAnswer: cubit.selectAnswer),
        const SizedBox(height: 20),
        MyButton(title: 'التالي', onTap: cubit.next),
        const SizedBox(height: 20),
        if (!state.isFirstQuestion)
          MyButton(
            title: 'السابق',
            color: Colors.white,
            widthBorder: 1,
            textColor: primaryColor,
            onTap: cubit.previous,
          ),
        const SizedBox(height: 8),
        const SkipEvaluationButton(),
      ],
    );
  }
}

class _RemainingGroups extends StatelessWidget {
  const _RemainingGroups({required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context) {
    final remaining = EvaluationScoring.remainingGroups(groupId);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MyText(' المتبقي', color: light2Color, fontSize: 14),
        MyText(' $remaining ', color: textColor, fontSize: 14),
        MyText(' من', color: light2Color, fontSize: 14),
        MyText(' ${EvaluationScoring.groupCount} ',
            color: textColor, fontSize: 14),
        MyText('مجموعات', color: light2Color, fontSize: 14),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    const total = EvaluationScoring.questionsPerGroup;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: MyText(
            '$total/$number',
            fontSize: 12,
            fontWeight: FontWeight.bold,
            textAlign: TextAlign.end,
          ),
        ),
        Container(
          height: 14,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(9.5)),
          child: LinearProgressIndicator(
            value: number / total,
            color: progressColor.withValues(alpha: 0.77),
            backgroundColor: lightColor,
          ),
        ),
      ],
    );
  }
}

class _QuestionBody extends StatelessWidget {
  const _QuestionBody({required this.question, required this.onAnswer});

  final EvaluationQuestion question;
  final void Function(int? answer) onAnswer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MyText('${question.number}. ',
                  fontSize: 17, fontWeight: FontWeight.bold),
              const SizedBox(width: 10),
              Expanded(child: MyText(question.title, fontSize: 17)),
            ],
          ),
          _option('نعم', question.isAnswered && question.answer == answerYes,
              answerYes),
          _option('لا', question.isAnswered && question.answer == answerNo,
              answerNo),
          _option('لا ينطبق', question.isAnswered && question.answer == null,
              null),
        ],
      ),
    );
  }

  Widget _option(String label, bool selected, int? answer) {
    return MyCheckbox(
      value: selected,
      label: label,
      onChanged: (_) => onAnswer(answer),
    );
  }
}
