import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/state/submit_state.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/account/presentation/cubits/change_password_cubit.dart';
import 'package:naseh_digital/features/account/presentation/widgets/account_widgets.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChangePasswordCubit>(),
      child: BlocConsumer<ChangePasswordCubit, SubmitState>(
        listenWhen: (p, c) => p.status != c.status,
        listener: _onStateChanged,
        builder: (context, state) => Scaffold(
          appBar: buildAccountAppBar(context, 'تعديل كلمة المرور'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(key: _formKey, child: _buildForm(context, state)),
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, SubmitState state) {
    if (state.status == SubmitStatus.failure) {
      sl<ToastService>().showMessage(state.failure!.message);
    } else if (state.status == SubmitStatus.success) {
      context.go('/${RouteNames.login}');
    }
  }

  Widget _buildForm(BuildContext context, SubmitState state) {
    return Column(
      children: [
        const SizedBox(height: 30),
        FormHeaderIcon(
          child: SvgPicture.asset(
            AppImages.password1,
            width: 18,
            height: 18,
            colorFilter: ColorFilter.mode(textColor, BlendMode.srcIn),
          ),
        ),
        const SizedBox(height: 30),
        MyText(
          'يجب أن تكون كلمة المرور الجديدة مختلفة عن كلمات المرور التي استخدمتها سابقًا',
          color: grayTextColor3,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        _passwordField(
          _currentController,
          Validators.currentPassword,
          'كلمة المرور الحالية',
        ),
        const SizedBox(height: 24),
        _passwordField(
          _newController,
          Validators.newPassword,
          'كلمة المرور الجديدة',
        ),
        const SizedBox(height: 24),
        _passwordField(
          _confirmController,
          (v) => Validators.confirmPassword(v, _newController.text),
          'تأكيد كلمة المرور الجديدة',
        ),
        const SizedBox(height: 30),
        const _LogoutWarning(),
        const SizedBox(height: 30),
        MyButton(
          title: 'تعديل كلمة المرور',
          loading: state.isSubmitting,
          onTap: () => _submit(context),
        ),
      ],
    );
  }

  Widget _passwordField(
    TextEditingController controller,
    FormFieldValidator<String> validator,
    String placeHolder,
  ) {
    return MyTextFormField(
      obscure: true,
      controller: controller,
      validator: validator,
      placeHolder: placeHolder,
      maxLines: 1,
      prefexIcon: SvgPicture.asset(AppImages.password, fit: BoxFit.scaleDown),
      suffexIcon: SvgPicture.asset(AppImages.eye, fit: BoxFit.scaleDown),
    );
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<ChangePasswordCubit>().submit(
          currentPassword: _currentController.text,
          newPassword: _newController.text,
        );
  }
}

class _LogoutWarning extends StatelessWidget {
  const _LogoutWarning();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.warning_rounded,
          color: const Color(0xffE17496).withValues(alpha: 0.58),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: MyText(
            'سوف يتم تسجيل خروجك تلقائياً عند تغير كلمة المرور للدخول بكلمة المرور الجديدة',
            color: grayTextColor3.withValues(alpha: 0.63),
          ),
        ),
      ],
    );
  }
}
