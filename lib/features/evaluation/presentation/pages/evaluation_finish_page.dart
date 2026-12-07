import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/features/evaluation/domain/services/evaluation_scoring.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_state.dart';
import 'package:naseh_digital/features/evaluation/presentation/widgets/evaluation_widgets.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// Shown after the last question of a group.
class EvaluationFinishPage extends StatelessWidget {
  const EvaluationFinishPage({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  final int groupId;
  final String groupName;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EvaluationCubit, EvaluationState>(
      listenWhen:
          (p, c) =>
              p.event != c.event &&
              c.event != null &&
              c.event!.kind != EvaluationEventKind.openGroupFinish,
      listener: _onEvent,
      builder:
          (context, state) => Scaffold(
            appBar: buildEvaluationAppBar(context, title: 'تقييم المشروع'),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _body(context, state),
            ),
          ),
    );
  }

  void _onEvent(BuildContext context, EvaluationState state) {
    final event = state.event;
    if (event == null) return;
    switch (event.kind) {
      case EvaluationEventKind.openQuestion:
        context.goNamed(RouteNames.evaluationQuestion);
      case EvaluationEventKind.openResult:
        context.pushReplacementNamed(RouteNames.evaluationResult);
      case EvaluationEventKind.submitFailed:
        sl<ToastService>().showMessage('حدث خطأ اثناء حفظ التقييم!');
      case EvaluationEventKind.openGroupFinish:
        break;
    }
  }

  Widget _body(BuildContext context, EvaluationState state) {
    final cubit = context.read<EvaluationCubit>();
    final remaining = EvaluationScoring.remainingGroups(groupId);
    final gap = MediaQuery.of(context).size.height * 0.05;
    return Column(
      children: [
        StarsHero(child: GroupImage(groupId: groupId, size: 111)),
        SizedBox(height: gap),
        SizedBox(
          width: 236,
          child: MyText(
            'ممتاز أنهيت تقييم مشروعك في  $groupName',
            fontSize: 18,
            fontWeight: FontWeight.w900,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 15),
        _remainingNote(remaining),
        const SizedBox(height: 30),
        if (remaining > 0) const _ContinueHint(),
        SizedBox(height: gap),
        MyButton(
          loading: state.isSubmitting,
          title: state.isLastQuestion ? 'النتيجة' : 'المتابعة',
          onTap: cubit.continueFromFinish,
        ),
        const SizedBox(height: 20),
        MyButton(
          title: 'السابق',
          color: Colors.white,
          textColor: primaryColor,
          widthBorder: 1,
          onTap: cubit.previousFromFinish,
        ),
      ],
    );
  }

  Widget _remainingNote(int remaining) {
    if (remaining > 0) {
      return HighlightedCount(
        prefix: 'متبقي لك',
        count: remaining,
        suffix: 'مجموعات فقط',
      );
    }
    return const MyText(
      'لقد أنتهيت من التقييم انقر على النتيجه لمشاهدة نتيجة التقييم',
      color: light2Color,
      fontSize: 14,
      textAlign: TextAlign.center,
    );
  }
}

class _ContinueHint extends StatelessWidget {
  const _ContinueHint();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: SizedBox(
        width: 278,
        child: MyText(
          'دعنا نكمل التقييم لإكتشاف أين تكمن أقوى فرص التحسين ',
          fontSize: 14,
          fontWeight: FontWeight.normal,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
