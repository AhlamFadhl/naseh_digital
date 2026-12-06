import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/state/submit_state.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/account/presentation/widgets/account_widgets.dart';
import 'package:naseh_digital/features/more/presentation/cubits/contact_cubit.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ContactCubit>(),
      child: BlocConsumer<ContactCubit, SubmitState>(
        listenWhen: (p, c) => p.status != c.status,
        listener: _onStateChanged,
        builder: (context, state) => Scaffold(
          appBar: buildAccountAppBar(context, 'تواصل معنــــا'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(key: _formKey, child: _buildForm(context, state)),
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, SubmitState state) {
    final toast = sl<ToastService>();
    if (state.status == SubmitStatus.failure) {
      toast.showMessage(state.failure!.message);
    } else if (state.status == SubmitStatus.success) {
      toast.showMessage('تم ارسال الرسالة بنجاح');
      context.pop();
    }
  }

  Widget _buildForm(BuildContext context, SubmitState state) {
    return Column(
      children: [
        const SizedBox(height: 20),
        FormHeaderIcon(
          child: SvgPicture.asset(
            AppImages.call,
            width: 30,
            height: 30,
            fit: BoxFit.scaleDown,
            colorFilter: ColorFilter.mode(textColor, BlendMode.srcIn),
          ),
        ),
        const SizedBox(height: 20),
        const _Intro(),
        const SizedBox(height: 20),
        MyTextFormField(
          controller: _titleController,
          validator: (v) => Validators.required(v, 'اكتب عنوان للرساله'),
          placeHolder: 'عنوان رسالتك',
        ),
        const SizedBox(height: 20),
        MyTextFormField(
          controller: _messageController,
          validator: (v) => Validators.required(v, 'اكتب رسالتك اولاً'),
          placeHolder: 'اكتب هنا رسالتك ...',
          maxLines: 10,
        ),
        const SizedBox(height: 20),
        MyButton(
          loading: state.isSubmitting,
          title: 'ارسال',
          onTap: () => _submit(context),
        ),
      ],
    );
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<ContactCubit>().send(
          title: _titleController.text,
          content: _messageController.text,
        );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          MyText(' هل لديك استفسار أو تواجه مشكلة؟ فريق ', fontSize: 15),
          MyText(' ناصح الرقمي', fontSize: 15, fontWeight: FontWeight.w700),
          MyText(' جاهز لمساعدتك', fontSize: 15),
        ],
      ),
    );
  }
}
