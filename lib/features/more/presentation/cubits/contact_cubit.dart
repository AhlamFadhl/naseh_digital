import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/state/submit_state.dart';
import 'package:naseh_digital/features/more/domain/usecases/send_contact_message_usecase.dart';

class ContactCubit extends Cubit<SubmitState> {
  ContactCubit({required SendContactMessageUseCase sendMessage})
      : _sendMessage = sendMessage,
        super(const SubmitState());

  final SendContactMessageUseCase _sendMessage;

  Future<void> send({required String title, required String content}) async {
    if (state.isSubmitting) return;
    emit(const SubmitState(status: SubmitStatus.submitting));
    final result = await _sendMessage(title: title, content: content);
    emit(result.fold(
      onSuccess: (_) => const SubmitState(status: SubmitStatus.success),
      onFailure: (f) => SubmitState(status: SubmitStatus.failure, failure: f),
    ));
  }
}
