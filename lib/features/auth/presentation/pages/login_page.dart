import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/login_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/login_state.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/google_button.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_checkbox.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: _onStateChanged,
        builder: (context, state) => Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(key: _formKey, child: _buildBody(context, state)),
            ),
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, LoginState state) {
    if (state.status == LoginStatus.failure) {
      sl<ToastService>().showMessage(state.failure!.message);
    } else if (state.status == LoginStatus.success) {
      final done = state.user!.hasCompletedEvaluation;
      context.goNamed(done ? RouteNames.home : RouteNames.evaluation);
    }
  }

  Widget _buildBody(BuildContext context, LoginState state) {
    final cubit = context.read<LoginCubit>();
    final gap = MediaQuery.of(context).size.height * 0.05;
    return Column(
      children: [
        SizedBox(height: gap),
        const _LoginHeader(),
        SizedBox(height: gap),
        _LoginFields(
          emailController: _emailController,
          passwordController: _passwordController,
        ),
        const SizedBox(height: 20),
        _RememberForgotRow(
          rememberMe: state.rememberMe,
          onChanged: state.isLoading ? null : cubit.toggleRememberMe,
        ),
        const SizedBox(height: 40),
        MyButton(
          loading: state.isLoading,
          title: 'تسجيل الدخول',
          onTap: () => _submit(cubit),
        ),
        const _RegisterPromptRow(),
        SizedBox(height: gap),
        GoogleButton(
          onPressed: state.isLoading ? null : cubit.loginWithGoogle,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  void _submit(LoginCubit cubit) {
    if (!_formKey.currentState!.validate()) return;
    cubit.loginWithEmail(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          AppImages.nasehIcon,
          width: 95,
          height: 95,
          fit: BoxFit.scaleDown,
        ),
        const SizedBox(height: 20),
        MyText('اهلاً بكـ مجدداً', fontSize: 24, fontWeight: FontWeight.w900),
      ],
    );
  }
}

class _LoginFields extends StatelessWidget {
  const _LoginFields({
    required this.emailController,
    required this.passwordController,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MyTextFormField(
          controller: emailController,
          validator: Validators.email,
          placeHolder: 'البريد الإلكتروني',
          maxLines: 1,
          keyboardType: TextInputType.emailAddress,
          prefexIcon: SvgPicture.asset(AppImages.email, fit: BoxFit.scaleDown),
        ),
        const SizedBox(height: 20),
        MyTextFormField(
          obscure: true,
          controller: passwordController,
          validator: Validators.password,
          placeHolder: 'كلمة المرور',
          maxLines: 1,
          prefexIcon:
              SvgPicture.asset(AppImages.password, fit: BoxFit.scaleDown),
          suffexIcon: SvgPicture.asset(AppImages.eye, fit: BoxFit.scaleDown),
        ),
      ],
    );
  }
}

class _RememberForgotRow extends StatelessWidget {
  const _RememberForgotRow({required this.rememberMe, required this.onChanged});

  final bool rememberMe;
  final void Function(bool)? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        MyCheckbox(
          value: rememberMe,
          label: 'تذكرني',
          onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
        ),
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(50, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            alignment: Alignment.centerLeft,
          ),
          onPressed: () => context.pushNamed(RouteNames.enterEmail),
          child: MyText('هل نسيت كلمة المرور؟'),
        ),
      ],
    );
  }
}

class _RegisterPromptRow extends StatelessWidget {
  const _RegisterPromptRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MyText('ليس لديك حساب؟ ', fontSize: 14),
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.all(10),
            minimumSize: const Size(50, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () => context.pushReplacementNamed(RouteNames.register),
          child: MyText(
            'إنشاء حساب',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            textDecoration: TextDecoration.underline,
            lineThrough: true,
          ),
        ),
      ],
    );
  }
}
