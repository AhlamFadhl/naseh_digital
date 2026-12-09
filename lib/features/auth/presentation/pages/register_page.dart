import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/services/url_launcher_service.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_state.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/google_button.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_header.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

const String _policyUrl = 'https://naseh-digital.com/app/policy';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) => Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 30),
              MyHeader(
                title: 'انشاء حساب جديد',
                subtitle: 'بياناتك الشخصية',
                image: AppImages.personalData,
              ),
              Form(key: _formKey, child: _buildForm(context, state)),
            ],
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, RegisterState state) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (state.status == RegisterStatus.emailAvailable) {
      context.pushNamed(RouteNames.createProject);
    } else if (state.status == RegisterStatus.failure) {
      sl<ToastService>().showMessage(state.failure!.message);
    }
  }

  Widget _buildForm(BuildContext context, RegisterState state) {
    final cubit = context.read<RegisterCubit>();
    return Column(
      children: [
        _AccountFields(
          emailController: _emailController,
          usernameController: _usernameController,
          passwordController: _passwordController,
          confirmController: _confirmController,
        ),
        const SizedBox(height: 20),
        MyButton(
          loading: state.isCheckingEmail,
          title: 'متابعة',
          onTap: () => _submit(cubit),
        ),
        const SizedBox(height: 8),
        const _PolicyNotice(),
        const SizedBox(height: 30),
        GoogleButton(
          onPressed: state.isCheckingEmail ? null : cubit.signUpWithGoogle,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  void _submit(RegisterCubit cubit) {
    if (!_formKey.currentState!.validate()) return;
    cubit.submitAccountStep(
      email: _emailController.text,
      username: _usernameController.text,
      password: _passwordController.text,
    );
  }
}

class _AccountFields extends StatelessWidget {
  const _AccountFields({
    required this.emailController,
    required this.usernameController,
    required this.passwordController,
    required this.confirmController,
  });

  final TextEditingController emailController;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController confirmController;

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
          controller: usernameController,
          validator: Validators.username,
          placeHolder: 'اسم المستخدم',
          maxLines: 1,
          prefexIcon: SvgPicture.asset(AppImages.user, fit: BoxFit.scaleDown),
        ),
        const SizedBox(height: 20),
        _passwordField(
          controller: passwordController,
          validator: Validators.password,
          placeHolder: 'كلمة المرور',
        ),
        const SizedBox(height: 20),
        _passwordField(
          controller: confirmController,
          validator: (v) =>
              Validators.confirmPassword(v, passwordController.text),
          placeHolder: 'تأكيد كلمة المرور',
        ),
      ],
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required FormFieldValidator<String> validator,
    required String placeHolder,
  }) {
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
}

class _PolicyNotice extends StatelessWidget {
  const _PolicyNotice();

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: [
          const TextSpan(
            text: 'بإنشاء حساب، فإنك توافق على ',
            style: TextStyle(
              color: Colors.black,
              fontSize: 11,
              fontFamily: 'Almarai',
            ),
          ),
          TextSpan(
            text: 'سياسة الخصوصية وإخلاء المسؤولية',
            style: TextStyle(
              color: primaryColor,
              fontFamily: 'Almarai',
              fontSize: 11,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => sl<UrlLauncherService>().open(_policyUrl),
          ),
        ],
      ),
    );
  }
}
