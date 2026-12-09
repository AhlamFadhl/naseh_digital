import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/features/evaluation/domain/entities/evaluation_entities.dart';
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
        context.pushReplacementNamed(RouteNames.evaluationQuestion);
      case EvaluationEventKind.openResult:
        context.pushReplacementNamed(RouteNames.evaluationResult);
      case EvaluationEventKind.openConsultation:
        final category = event.category;
        if (category != null) {
          final route = category.consultants.isNotEmpty
              ? RouteNames.categoryConsultants
              : RouteNames.askConsultation;
          context.pushReplacementNamed(route, extra: category);
        }
      case EvaluationEventKind.groupSubmitted:
        if (sl.isRegistered<ToastService>()) {
          sl<ToastService>().showMessage('تم حفظ نتائج المجموعة بنجاح');
        }
      case EvaluationEventKind.groupIncomplete:
        if (sl.isRegistered<ToastService>()) {
          sl<ToastService>().showMessage(
            'يجب الإجابة على جميع أسئلة المجموعة قبل الحفظ',
          );
        }
      case EvaluationEventKind.submitFailed:
        if (sl.isRegistered<ToastService>()) {
          sl<ToastService>().showMessage('حدث خطأ اثناء حفظ التقييم!');
        }
      case EvaluationEventKind.openGroupFinish:
        break;
    }
  }

  Widget _body(BuildContext context, EvaluationState state) {
    final cubit = context.read<EvaluationCubit>();
    final remaining = EvaluationScoring.remainingGroups(groupId);
    final uploadStatus = state.groupUploadStatus(groupId);
    final isUploading = state.isGroupUploading(groupId) || state.isSubmitting;
    final isComplete = state.isGroupComplete(groupId);
    final unansweredCount = state.unansweredCountInGroup(groupId);
    final hasMatchingPendingCategory =
        state.pendingCategory != null &&
        state.pendingCategory!.groupId == groupId;
    final gap = MediaQuery.of(context).size.height * 0.05;
    return Column(
      children: [
        StarsHero(child: GroupImage(groupId: groupId, size: 111)),
        SizedBox(height: gap),
        SizedBox(
          width: 236,
          child: MyText(
            isComplete
                ? 'ممتاز أنهيت تقييم مشروعك في  $groupName'
                : 'لم تكتمل الإجابة على أسئلة $groupName بعد',
            fontSize: 18,
            fontWeight: FontWeight.w900,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 12),
        if (!isComplete) ...[
          _IncompleteWarningBadge(unansweredCount: unansweredCount),
          const SizedBox(height: 12),
        ] else if (uploadStatus != GroupUploadStatus.notUploaded) ...[
          _UploadStatusBadge(status: uploadStatus),
          const SizedBox(height: 12),
        ],
        if (isComplete) ...[
          _remainingNote(remaining),
          const SizedBox(height: 30),
          if (remaining > 0) const _ContinueHint(),
        ] else
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: MyText(
              'لا يمكن الحفظ إلا بالإجابة على جميع أسئلة المجموعة أولاً',
              color: light2Color,
              fontSize: 14,
              textAlign: TextAlign.center,
            ),
          ),
        SizedBox(height: gap),
        if (!isComplete) ...[
          MyButton(
            title: 'استكمال الأسئلة المتبقية',
            onTap: () => cubit.resumeIncompleteGroup(groupId),
          ),
          const SizedBox(height: 20),
          MyButton(
            title: 'السابق',
            color: Colors.white,
            textColor: primaryColor,
            widthBorder: 1,
            onTap: cubit.previousFromFinish,
          ),
        ] else if (hasMatchingPendingCategory) ...[
          MyButton(
            loading: isUploading,
            title: _consultationButtonTitle(uploadStatus),
            onTap: cubit.continueToPendingCategory,
          ),
          const SizedBox(height: 20),
          MyButton(
            title: 'السابق',
            color: Colors.white,
            textColor: primaryColor,
            widthBorder: 1,
            onTap: cubit.previousFromFinish,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: isUploading ? null : cubit.continueFromFinish,
            child: MyText(
              state.isLastQuestion ? 'النتيجة' : 'متابعة التقييم',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: grayTextColor,
            ),
          ),
        ] else ...[
          MyButton(
            loading: isUploading,
            title: _primaryButtonTitle(state.isLastQuestion, uploadStatus),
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
      ],
    );
  }

  String _consultationButtonTitle(GroupUploadStatus uploadStatus) {
    return switch (uploadStatus) {
      GroupUploadStatus.notUploaded => 'حفظ والانتقال للاستشارة',
      GroupUploadStatus.modified => 'إعادة الحفظ والانتقال للاستشارة',
      GroupUploadStatus.uploaded => 'الانتقال للاستشارة',
    };
  }

  String _primaryButtonTitle(
    bool isLastQuestion,
    GroupUploadStatus uploadStatus,
  ) {
    if (isLastQuestion) return 'النتيجة';
    return switch (uploadStatus) {
      GroupUploadStatus.notUploaded => 'حفظ والمتابعة',
      GroupUploadStatus.modified => 'إعادة الحفظ والمتابعة',
      GroupUploadStatus.uploaded => 'المتابعة',
    };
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

class _IncompleteWarningBadge extends StatelessWidget {
  const _IncompleteWarningBadge({required this.unansweredCount});

  final int unansweredCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: secondColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.info_outline_rounded, size: 16, color: secondColor),
          const SizedBox(width: 6),
          MyText(
            'متبقي $unansweredCount أسئلة غير مجابة',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: secondColor,
          ),
        ],
      ),
    );
  }
}

class _UploadStatusBadge extends StatelessWidget {
  const _UploadStatusBadge({required this.status});

  final GroupUploadStatus status;

  @override
  Widget build(BuildContext context) {
    final isUploaded = status == GroupUploadStatus.uploaded;
    final color = isUploaded ? sucsessColor : secondColor;
    final label =
        isUploaded ? 'تم حفظ نتائج المجموعة' : 'تم التعديل - يحتاج إعادة حفظ';
    final icon = isUploaded ? Icons.cloud_done_rounded : Icons.sync_rounded;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          MyText(
            label,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ],
      ),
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
