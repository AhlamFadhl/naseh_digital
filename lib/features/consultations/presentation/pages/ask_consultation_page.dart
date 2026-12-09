import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/network/image_url.dart';
import 'package:naseh_digital/core/services/media_picker_service.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/ask_consultation_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/ask_consultation_state.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_image.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// Route arguments passed to [AskConsultationPage].
class AskConsultationArgs {
  const AskConsultationArgs({required this.category, this.consultant});

  final Category category;
  final Consultant? consultant;
}

class AskConsultationPage extends StatelessWidget {
  const AskConsultationPage({
    super.key,
    required this.category,
    this.consultant,
  });

  final Category category;
  final Consultant? consultant;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) => sl<AskConsultationCubit>(param1: category, param2: consultant),
      child: _AskConsultationView(category: category, consultant: consultant),
    );
  }
}

class _AskConsultationView extends StatefulWidget {
  const _AskConsultationView({required this.category, this.consultant});

  final Category category;
  final Consultant? consultant;

  @override
  State<_AskConsultationView> createState() => _AskConsultationViewState();
}

class _AskConsultationViewState extends State<_AskConsultationView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AskConsultationCubit, AskConsultationState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: _onStateChanged,
      builder:
          (context, state) => Scaffold(
            appBar: _buildAppBar(context),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(key: _formKey, child: _buildForm(context, state)),
            ),
          ),
    );
  }

  void _onStateChanged(BuildContext context, AskConsultationState state) {
    if (state.status == AskStatus.sent) {
      context.pushNamed(RouteNames.sentQuestion);
    } else if (state.status == AskStatus.failure) {
      sl<ToastService>().showMessage(state.failure!.message);
    }
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('طلب إستشارة'),
      automaticallyImplyLeading: false,
      titleSpacing: 20,
      backgroundColor: appColor,
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 20),
          child: IconButton(
            onPressed: context.pop,
            icon: SvgPicture.asset(AppImages.left),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context, AskConsultationState state) {
    final cubit = context.read<AskConsultationCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CategoryBanner(category: widget.category),
        if (widget.consultant != null) ...[
          const SizedBox(height: 12),
          _SelectedConsultantBanner(consultant: widget.consultant!),
        ],
        const SizedBox(height: 20),
        MyTextFormFieldWithLabel(
          controller: _titleController,
          validator: (v) => Validators.required(v, 'اكتب عنوان سؤالك اولاً'),
          label: 'عنوان السؤال',
          placeHolder: 'اكتب عنوان سؤالك هنا ..',
          maxLines: 1,
        ),
        const SizedBox(height: 10),
        MyTextFormFieldWithLabel(
          controller: _contentController,
          validator: (v) => Validators.required(v, 'اكتب سؤالك اولاً'),
          label: 'ماهو سؤالك ؟',
          placeHolder: 'اكتب سؤالك  هنا ..',
          maxLines: 8,
        ),
        const SizedBox(height: 8),
        MyText('المرفقات', fontSize: 14, fontWeight: FontWeight.bold),
        const SizedBox(height: 8),
        _AttachmentsSection(
          paths: state.attachments,
          canAdd: state.canAddAttachment,
          onPick: (source) => cubit.addAttachment(source),
          onRemove: cubit.removeAttachment,
        ),
        const SizedBox(height: 20),
        MyButton(
          loading: state.isSending,
          title: 'ارسل',
          onTap: () => _submit(cubit),
        ),
      ],
    );
  }

  void _submit(AskConsultationCubit cubit) {
    if (!_formKey.currentState!.validate()) return;
    cubit.submit(
      title: _titleController.text,
      content: _contentController.text,
    );
  }
}

class _CategoryBanner extends StatelessWidget {
  const _CategoryBanner({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final projectName = sl<SessionManager>().currentUser?.project.name ?? '';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.06),
            spreadRadius: 6,
            blurRadius: 40,
            offset: const Offset(0, 13),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            '${AppImages.path}cat${category.id}.svg',
            height: 60,
            width: 60,
            fit: BoxFit.scaleDown,
          ),
          Expanded(
            child: MyText(
              'إستشارة ${category.name} ل$projectName',
              fontSize: 15,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedConsultantBanner extends StatelessWidget {
  const _SelectedConsultantBanner({required this.consultant});

  final Consultant consultant;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: selectColor.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: MyImage(
              height: 44,
              width: 44,
              url: resolveImageUrl(consultant.image),
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MyText(
                  'المستشار المختار',
                  fontSize: 11,
                  color: profileTextColor,
                ),
                MyText(
                  consultant.name,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
                if (consultant.specialization.isNotEmpty)
                  MyText(
                    consultant.specialization,
                    fontSize: 11,
                    color: profileTextColor,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentsSection extends StatelessWidget {
  const _AttachmentsSection({
    required this.paths,
    required this.canAdd,
    required this.onPick,
    required this.onRemove,
  });

  final List<String> paths;
  final bool canAdd;
  final void Function(MediaSource source) onPick;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    if (paths.isEmpty) return _addTile(context, _emptyContent());
    return Row(
      children: [
        Expanded(child: _imageTile(0)),
        const SizedBox(width: 17),
        Expanded(
          child:
              paths.length > 1
                  ? _imageTile(1)
                  : _addTile(context, _addMoreContent()),
        ),
      ],
    );
  }

  Widget _addTile(BuildContext context, Widget child) {
    return GestureDetector(
      onTap: canAdd ? () => _showSourceSheet(context) : null,
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          dashPattern: const [3, 3],
          strokeWidth: 1,
          color: lightGray,
          radius: const Radius.circular(8),
        ),
        child: Container(
          height: 115,
          width: double.infinity,
          decoration: BoxDecoration(
            color: lightColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _emptyContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(AppImages.upload),
        const SizedBox(height: 8),
        MyText('انقر هنا لاضافة مرفق', color: uncheckColor),
      ],
    );
  }

  Widget _addMoreContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add, color: textColor),
        const SizedBox(height: 8),
        MyText('إضافة مرفق اخر', color: uncheckColor, fontSize: 12),
      ],
    );
  }

  Widget _imageTile(int index) {
    return Container(
      height: 115,
      width: double.infinity,
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          PositionedDirectional(
            top: 0,
            end: 0,
            child: InkWell(
              onTap: () => onRemove(index),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: MyText('X'),
              ),
            ),
          ),
          Image.file(File(paths[index]), fit: BoxFit.fitHeight, height: 67),
        ],
      ),
    );
  }

  void _showSourceSheet(BuildContext context) {
    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      builder:
          (sheetContext) => Container(
            padding: const EdgeInsets.all(20),
            height: 140,
            child: Row(
              children: [
                _sourceOption(
                  sheetContext,
                  icon: AppImages.camera,
                  label: 'التقاط صورة',
                  source: MediaSource.camera,
                ),
                _sourceOption(
                  sheetContext,
                  icon: AppImages.attachment,
                  label: 'تحميل ملف',
                  source: MediaSource.gallery,
                ),
              ],
            ),
          ),
    );
  }

  Widget _sourceOption(
    BuildContext sheetContext, {
    required String icon,
    required String label,
    required MediaSource source,
  }) {
    return Expanded(
      child: InkWell(
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        onTap: () {
          Navigator.pop(sheetContext);
          onPick(source);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(icon),
            const SizedBox(height: 8),
            MyText(label, color: primaryColor, fontWeight: FontWeight.bold),
          ],
        ),
      ),
    );
  }
}
