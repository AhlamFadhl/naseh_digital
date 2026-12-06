import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/state/submit_state.dart';
import 'package:naseh_digital/features/account/domain/usecases/change_password_usecase.dart';

class ChangePasswordCubit extends Cubit<SubmitState> {
  ChangePasswordCubit({required ChangePasswordUseCase changePassword})
      : _changePassword = changePassword,
        super(const SubmitState());

  final ChangePasswordUseCase _changePassword;

  Future<void> submit({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state.isSubmitting) return;
    emit(const SubmitState(status: SubmitStatus.submitting));
    final result = await _changePassword(
      oldPassword: currentPassword,
      newPassword: newPassword,
    );
    emit(result.fold(
      onSuccess: (_) => const SubmitState(status: SubmitStatus.success),
      onFailure: (f) => SubmitState(status: SubmitStatus.failure, failure: f),
    ));
  }
}
