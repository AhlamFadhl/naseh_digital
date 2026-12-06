import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';

/// Which request of the reset-password wizard the status refers to.
enum ResetPasswordStep { sendCode, verifyCode, setPassword }

enum ResetPasswordStatus { initial, loading, success, failure }

class ResetPasswordState extends Equatable {
  const ResetPasswordState({
    this.step = ResetPasswordStep.sendCode,
    this.status = ResetPasswordStatus.initial,
    this.failure,
  });

  final ResetPasswordStep step;
  final ResetPasswordStatus status;
  final AppFailure? failure;

  bool isLoadingFor(ResetPasswordStep step) =>
      this.step == step && status == ResetPasswordStatus.loading;

  bool isSuccessFor(ResetPasswordStep step) =>
      this.step == step && status == ResetPasswordStatus.success;

  @override
  List<Object?> get props => [step, status, failure];
}
