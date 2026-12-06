import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/usecases/send_verification_code_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/set_new_password_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/reset_password_state.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit({
    required SendVerificationCodeUseCase sendVerificationCode,
    required VerifyResetCodeUseCase verifyResetCode,
    required SetNewPasswordUseCase setNewPassword,
  })  : _sendVerificationCode = sendVerificationCode,
        _verifyResetCode = verifyResetCode,
        _setNewPassword = setNewPassword,
        super(const ResetPasswordState());

  final SendVerificationCodeUseCase _sendVerificationCode;
  final VerifyResetCodeUseCase _verifyResetCode;
  final SetNewPasswordUseCase _setNewPassword;

  Future<void> sendCode(String email) {
    return _run(ResetPasswordStep.sendCode, () => _sendVerificationCode(email));
  }

  Future<void> verifyCode({required String email, required String code}) {
    return _run(
      ResetPasswordStep.verifyCode,
      () => _verifyResetCode(email: email, code: code),
    );
  }

  Future<void> submitNewPassword({
    required String email,
    required String newPassword,
  }) {
    return _run(
      ResetPasswordStep.setPassword,
      () => _setNewPassword(email: email, newPassword: newPassword),
    );
  }

  Future<void> _run(
    ResetPasswordStep step,
    Future<Result<void>> Function() action,
  ) async {
    if (state.isLoadingFor(step)) return;
    emit(ResetPasswordState(step: step, status: ResetPasswordStatus.loading));
    final result = await action();
    emit(_stateFor(step, result));
  }

  ResetPasswordState _stateFor(ResetPasswordStep step, Result<void> result) {
    return result.fold(
      onSuccess: (_) =>
          ResetPasswordState(step: step, status: ResetPasswordStatus.success),
      onFailure: (failure) => ResetPasswordState(
        step: step,
        status: ResetPasswordStatus.failure,
        failure: failure,
      ),
    );
  }
}
