import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/services/media_picker_service.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/create_consultation_usecase.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/ask_consultation_state.dart';

class AskConsultationCubit extends Cubit<AskConsultationState> {
  AskConsultationCubit({
    required Category category,
    Consultant? consultant,
    required CreateConsultationUseCase createConsultation,
    required MediaPickerService mediaPicker,
  })  : _category = category,
        _consultant = consultant,
        _createConsultation = createConsultation,
        _mediaPicker = mediaPicker,
        super(const AskConsultationState());

  final Category _category;
  final Consultant? _consultant;
  final CreateConsultationUseCase _createConsultation;
  final MediaPickerService _mediaPicker;

  Future<void> addAttachment(MediaSource source) async {
    if (!state.canAddAttachment) return;
    final path = await _mediaPicker.pickImage(source);
    if (path == null) return;
    emit(state.copyWith(attachments: [...state.attachments, path]));
  }

  void removeAttachment(int index) {
    if (index < 0 || index >= state.attachments.length) return;
    final updated = [...state.attachments]..removeAt(index);
    emit(state.copyWith(attachments: updated));
  }

  Future<void> submit({required String title, required String content}) async {
    if (state.isSending) return;
    emit(state.copyWith(status: AskStatus.sending));
    final result = await _createConsultation(
      category: _category,
      title: title,
      content: content,
      consultantId: _consultant?.id ?? 0,
      imageFilePaths: state.attachments,
    );
    emit(result.fold(
      onSuccess: (_) => state.copyWith(status: AskStatus.sent),
      onFailure: (f) => state.copyWith(status: AskStatus.failure, failure: f),
    ));
  }
}
