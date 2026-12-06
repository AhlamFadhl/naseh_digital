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
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// App bar with only a back button, shared by the reset-password pages.
AppBar buildResetPasswordAppBar(BuildContext context) {
  return AppBar(
    title: const Text(''),
    leading: Container(),
    actions: [
      Padding(
        padding: const EdgeInsetsDirectional.only(end: 10),
        child: IconButton(
          onPressed: context.pop,
          icon: SvgPicture.asset(AppImages.left),
        ),
      ),
    ],
  );
}

class EnterEmailPage extends StatefulWidget {
  const EnterEmailPage({super.key});

  @override
  State<EnterEmailPage> createState() => _EnterEmailPageState();
}

class _EnterEmailPageState extends State<EnterEmailPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
      listenWhen: (_, current) => current.step == ResetPasswordStep.sendCode,
      listener: _onStateChanged,
      builder: (context, state) => Scaffold(
        appBar: buildResetPasswordAppBar(context),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _buildBody(context, state),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, ResetPasswordState state) {
    if (state.status == ResetPasswordStatus.success) {
      context.pushReplacementNamed(
        RouteNames.verificationCode,
        extra: _emailController.text,
      );
    } else if (state.status == ResetPasswordStatus.failure) {
      sl<ToastService>().showMessage(state.failure!.message);
    }
  }

  Widget _buildBody(BuildContext context, ResetPasswordState state) {
    final gap = MediaQuery.of(context).size.height * 0.05;
    return Column(
      children: [
        SizedBox(height: gap),
        Image.asset(AppImages.nasehIcon, width: 67, height: 70),
        SizedBox(height: gap),
        MyText(' إعادة تعيين كلمة المرور',
            fontSize: 20, fontWeight: FontWeight.w800),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: MyText(
            'فضلاً قم بإدخال بريدك الإلكتروني لإعادة تعيين كلمة المرور',
            fontSize: 14,
            color: grayTextColor,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 30),
        Form(key: _formKey, child: _emailField()),
        const SizedBox(height: 30),
        MyButton(
          loading: state.isLoadingFor(ResetPasswordStep.sendCode),
          title: 'ارسل',
          onTap: _submit,
        ),
      ],
    );
  }

  Widget _emailField() {
    return MyTextFormField(
      controller: _emailController,
      validator: Validators.email,
      placeHolder: 'البريد الالكتروني',
      prefexIcon: SvgPicture.asset(
        AppImages.email,
        fit: BoxFit.scaleDown,
        width: 15,
        height: 15,
      ),
      keyboardType: TextInputType.emailAddress,
      maxLines: 1,
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ResetPasswordCubit>().sendCode(_emailController.text);
  }
}
