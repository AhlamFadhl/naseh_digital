import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/core/state/submit_state.dart';
import 'package:naseh_digital/features/account/domain/usecases/update_personal_data_usecase.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';

class PersonalDataCubit extends Cubit<SubmitState> {
  PersonalDataCubit({required UpdatePersonalDataUseCase updatePersonalData})
      : _updatePersonalData = updatePersonalData,
        super(const SubmitState());

  /// Dial code sent to the backend (the phone field has no country picker).
  static const String defaultDialCode = '+967';

  final UpdatePersonalDataUseCase _updatePersonalData;

  Future<void> submit({
    required String name,
    required String email,
    required String phone,
    String dialCode = defaultDialCode,
  }) async {
    if (state.isSubmitting) return;
    emit(const SubmitState(status: SubmitStatus.submitting));
    final result = await _updatePersonalData(
      name: name,
      email: email,
      phone: phone,
      dialCode: dialCode,
    );
    emit(_toState(result));
  }

  SubmitState _toState(Result<User> result) {
    return result.fold(
      onSuccess: (_) => const SubmitState(status: SubmitStatus.success),
      onFailure: (f) => SubmitState(status: SubmitStatus.failure, failure: f),
    );
  }
}
