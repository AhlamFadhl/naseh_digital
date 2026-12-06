import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/utils/formatters.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/reset_password_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/reset_password_state.dart';
import 'package:naseh_digital/features/auth/presentation/pages/enter_email_page.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:pinput/pinput.dart';

class VerificationCodePage extends StatefulWidget {
  const VerificationCodePage({super.key, required this.email});

  final String email;

  @override
  State<VerificationCodePage> createState() => _VerificationCodePageState();
}

class _VerificationCodePageState extends State<VerificationCodePage> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _pinFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pinFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
        listenWhen: (_, current) => current.step == ResetPasswordStep.verifyCode,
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
    if (state.status == ResetPasswordStatus.success) {
      context.pushReplacementNamed(
        RouteNames.newPassword,
        extra: widget.email,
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
        SvgPicture.asset(AppImages.message),
        const SizedBox(height: 20),
        _instructions(),
        const SizedBox(height: 30),
        Form(key: _formKey, child: _pinInput()),
        const SizedBox(height: 30),
        MyButton(
          loading: state.isLoadingFor(ResetPasswordStep.verifyCode),
          title: 'موافق',
          onTap: _submitFromButton,
        ),
      ],
    );
  }

  Widget _instructions() {
    return Column(
      children: [
        MyText('تحقق من بريدك الإلكتروني',
            fontSize: 16,
            color: grayTextColor3,
            fontWeight: FontWeight.w700),
        const SizedBox(height: 8),
        MyText('ارسلنا لك الرمز في الايميل',
            fontSize: 15, color: grayTextColor, textAlign: TextAlign.center),
        MyText(maskEmail(widget.email),
            fontSize: 15, color: grayTextColor, textAlign: TextAlign.center),
      ],
    );
  }

  Widget _pinInput() {
    return Pinput(
      focusNode: _pinFocusNode,
      controller: _pinController,
      defaultPinTheme: _pinTheme(const Color(0xff123D8D)),
      focusedPinTheme: _pinTheme(textColor),
      validator: Validators.verificationCode,
      onCompleted: _verify,
    );
  }

  PinTheme _pinTheme(Color borderColor) {
    return PinTheme(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  void _submitFromButton() {
    if (_formKey.currentState!.validate()) _verify(_pinController.text);
  }

  void _verify(String code) {
    context
        .read<ResetPasswordCubit>()
        .verifyCode(email: widget.email, code: code);
  }
}
