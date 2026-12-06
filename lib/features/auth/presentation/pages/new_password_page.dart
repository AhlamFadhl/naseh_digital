import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/reset_password_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/reset_password_state.dart';
import 'package:naseh_digital/features/auth/presentation/pages/enter_email_page.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({super.key, required this.email});

  final String email;

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
        listenWhen: (_, current) =>
            current.step == ResetPasswordStep.setPassword,
        listener: _onStateChanged,
        builder: (context, state) => Scaffold(
          appBar: buildResetPasswordAppBar(context),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: _buildBody(context, state),
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, ResetPasswordState state) {
    final toast = sl<ToastService>();
    if (state.status == ResetPasswordStatus.success) {
      context.pushReplacementNamed(RouteNames.login);
      toast.showMessage('تم إعادة تعيين كلمة المرور بنجاح');
    } else if (state.status == ResetPasswordStatus.failure) {
      toast.showMessage(state.failure!.message);
    }
  }

  Widget _buildBody(BuildContext context, ResetPasswordState state) {
    final gap = MediaQuery.of(context).size.height * 0.05;
    return Column(
      children: [
        SizedBox(height: gap),
        Image.asset(AppImages.nasehIcon, width: 67, height: 70),
        SizedBox(height: gap),
        MyText('تعيين كلمة مرور جديدة',
            fontSize: 20, fontWeight: FontWeight.w800),
        const SizedBox(height: 20),
        SvgPicture.asset(AppImages.message),
        const SizedBox(height: 20),
        _hint(),
        const SizedBox(height: 30),
        Form(key: _formKey, child: _passwordFields()),
        const SizedBox(height: 30),
        MyButton(
          loading: state.isLoadingFor(ResetPasswordStep.setPassword),
          title: ' إعادة تعيين كلمة المرور',
          onTap: _submit,
        ),
      ],
    );
  }

  Widget _hint() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: MyText(
        'يجب أن تكون كلمة المرور الجديدة مختلفة عن كلمات المرور التي استخدمتها سابقًا.',
        fontSize: 14,
        color: grayTextColor,
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _passwordFields() {
    return Column(
      children: [
        _passwordField(
          _passwordController,
          Validators.newPassword,
          'كلمة المرور',
        ),
        const SizedBox(height: 15),
        _passwordField(
          _confirmController,
          (v) => Validators.confirmPassword(v, _passwordController.text),
          'تأكيد كلمة المرور',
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
      controller: controller,
      validator: validator,
      placeHolder: placeHolder,
      prefexIcon: SvgPicture.asset(
        AppImages.password,
        fit: BoxFit.scaleDown,
        width: 15,
        height: 15,
      ),
      obscure: true,
      keyboardType: TextInputType.visiblePassword,
      maxLines: 1,
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ResetPasswordCubit>().submitNewPassword(
          email: widget.email,
          newPassword: _passwordController.text,
        );
  }
}
