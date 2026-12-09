import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/utils/formatters.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_state.dart';
import 'package:naseh_digital/features/auth/presentation/pages/register_email_verification_page.dart';
import 'package:pinput/pinput.dart';

class _MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

class _MockToastService extends Mock implements ToastService {}

void main() {
  late _MockRegisterCubit cubit;
  late _MockToastService toast;

  setUp(() {
    cubit = _MockRegisterCubit();
    toast = _MockToastService();
    if (sl.isRegistered<ToastService>()) {
      sl.unregister<ToastService>();
    }
    sl.registerSingleton<ToastService>(toast);
    when(() => cubit.state).thenReturn(
      const RegisterState(
        email: 'user@example.com',
        status: RegisterStatus.verificationCodeSent,
      ),
    );
    when(() => cubit.verifyEmailCode(any())).thenAnswer((_) async {});
    when(() => cubit.resendVerificationCode()).thenAnswer((_) async {});
  });

  tearDown(() {
    if (sl.isRegistered<ToastService>()) {
      sl.unregister<ToastService>();
    }
  });

  Widget buildPage({int cooldownSeconds = 60}) {
    return MaterialApp(
      home: BlocProvider<RegisterCubit>.value(
        value: cubit,
        child: RegisterEmailVerificationPage(
          resendCooldownSeconds: cooldownSeconds,
        ),
      ),
    );
  }

  testWidgets('displays masked email and submits entered PIN', (tester) async {
    await tester.pumpWidget(buildPage());
    await tester.pump();

    expect(find.text(maskEmail('user@example.com')), findsOneWidget);
    expect(find.text('التحقق من البريد الإلكتروني'), findsOneWidget);

    await tester.enterText(find.byType(Pinput), '1234');
    await tester.pump();

    verify(() => cubit.verifyEmailCode('1234')).called(1);
  });

  testWidgets('shows countdown and enables resend button after cooldown', (
    tester,
  ) async {
    await tester.pumpWidget(buildPage(cooldownSeconds: 2));
    await tester.pump();

    expect(find.text('إعادة إرسال الرمز بعد 2 ثانية'), findsOneWidget);
    expect(find.text('إعادة إرسال الرمز'), findsNothing);

    await tester.pump(const Duration(seconds: 2));

    expect(find.text('إعادة إرسال الرمز'), findsOneWidget);

    await tester.tap(find.text('إعادة إرسال الرمز'));
    await tester.pump();

    verify(() => cubit.resendVerificationCode()).called(1);
  });
}
