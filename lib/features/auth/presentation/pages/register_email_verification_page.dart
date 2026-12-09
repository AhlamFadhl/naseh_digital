import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/utils/formatters.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_state.dart';
import 'package:naseh_digital/features/auth/presentation/pages/enter_email_page.dart';
import 'package:pinput/pinput.dart';

class RegisterEmailVerificationPage extends StatefulWidget {
  const RegisterEmailVerificationPage({
    super.key,
    this.resendCooldownSeconds = 60,
  });

  final int resendCooldownSeconds;

  @override
  State<RegisterEmailVerificationPage> createState() =>
      _RegisterEmailVerificationPageState();
}

class _RegisterEmailVerificationPageState
    extends State<RegisterEmailVerificationPage> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _pinFocusNode = FocusNode();
  Timer? _resendTimer;
  late int _secondsRemaining;

  @override
  void initState() {
    super.initState();
    _startResendTimer(notify: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pinFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  void _startResendTimer({bool notify = true}) {
    _resendTimer?.cancel();
    if (notify) {
      setState(() => _secondsRemaining = widget.resendCooldownSeconds);
    } else {
      _secondsRemaining = widget.resendCooldownSeconds;
    }
    if (_secondsRemaining <= 0) return;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder:
          (context, state) => Scaffold(
            appBar: buildResetPasswordAppBar(context),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildBody(context, state),
            ),
          ),
    );
  }

  void _onStateChanged(BuildContext context, RegisterState state) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (state.status == RegisterStatus.success) {
      context.read<RegisterCubit>().reset();
      context.goNamed(RouteNames.evaluation);
    } else if (state.status == RegisterStatus.codeResent) {
      sl<ToastService>().showMessage(
        state.message ?? 'تم إعادة إرسال رمز التحقق',
      );
      _startResendTimer();
    } else if (state.status == RegisterStatus.failure) {
      sl<ToastService>().showMessage(state.failure!.message);
    }
  }

  Widget _buildBody(BuildContext context, RegisterState state) {
    final gap = MediaQuery.of(context).size.height * 0.05;
    return Column(
      children: [
        SizedBox(height: gap),
        Image.asset(AppImages.nasehIcon, width: 67, height: 70),
        SizedBox(height: gap),
        MyText(
          'التحقق من البريد الإلكتروني',
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        const SizedBox(height: 20),
        SvgPicture.asset(AppImages.message),
        const SizedBox(height: 20),
        _instructions(state.email),
        const SizedBox(height: 30),
        Form(key: _formKey, child: _pinInput()),
        const SizedBox(height: 30),
        MyButton(
          loading: state.isVerifyingCode || state.isSubmitting,
          title: 'موافق',
          onTap: _submitFromButton,
        ),
        const SizedBox(height: 20),
        _resendSection(state),
      ],
    );
  }

  Widget _instructions(String email) {
    return Column(
      children: [
        MyText(
          'تحقق من بريدك الإلكتروني',
          fontSize: 16,
          color: grayTextColor3,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: 8),
        MyText(
          'ارسلنا لك الرمز في الايميل',
          fontSize: 15,
          color: grayTextColor,
          textAlign: TextAlign.center,
        ),
        MyText(
          maskEmail(email),
          fontSize: 15,
          color: grayTextColor,
          textAlign: TextAlign.center,
        ),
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

  Widget _resendSection(RegisterState state) {
    if (state.isResendingCode) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (_secondsRemaining > 0) {
      return MyText(
        'إعادة إرسال الرمز بعد $_secondsRemaining ثانية',
        fontSize: 13,
        color: grayTextColor,
        textAlign: TextAlign.center,
      );
    }
    return TextButton(
      onPressed: () => context.read<RegisterCubit>().resendVerificationCode(),
      child: MyText(
        'إعادة إرسال الرمز',
        fontSize: 14,
        color: primaryColor,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  void _submitFromButton() {
    if (_formKey.currentState!.validate()) _verify(_pinController.text);
  }

  void _verify(String code) {
    context.read<RegisterCubit>().verifyEmailCode(code);
  }
}
