import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/services/media_picker_service.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_consultation_replies_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/mark_replies_read_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/send_chat_reply_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/submit_review_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/toggle_favorite_usecase.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chat_details_state.dart';

class ChatDetailsCubit extends Cubit<ChatDetailsState> {
  ChatDetailsCubit({
    required Consultation consultation,
    required GetConsultationRepliesUseCase getReplies,
    required MarkRepliesReadUseCase markRead,
    required SendChatReplyUseCase sendReply,
    required ToggleFavoriteUseCase toggleFavorite,
    required SubmitReviewUseCase submitReview,
    required MediaPickerService mediaPicker,
  })  : _getReplies = getReplies,
        _markRead = markRead,
        _sendReply = sendReply,
        _toggleFavorite = toggleFavorite,
        _submitReview = submitReview,
        _mediaPicker = mediaPicker,
        super(ChatDetailsState(consultation: consultation));

  final GetConsultationRepliesUseCase _getReplies;
  final MarkRepliesReadUseCase _markRead;
  final SendChatReplyUseCase _sendReply;
  final ToggleFavoriteUseCase _toggleFavorite;
  final SubmitReviewUseCase _submitReview;
  final MediaPickerService _mediaPicker;
  int _noticeSeq = 0;

  Future<void> start() async {
    await loadReplies();
    await _markRead(state.consultation.id);
  }

  Future<void> loadReplies() async {
    final consultation = state.consultation;
    emit(state.copyWith(loadStatus: ChatLoadStatus.loading));
    final result = await _getReplies(consultation);
    emit(result.fold(
      onSuccess: _loaded,
      onFailure: (f) => state.copyWith(
        loadStatus: ChatLoadStatus.failure,
        notice: _error(f),
      ),
    ));
  }

  /// Returns `true` when the reply was sent (so the page can clear its input).
  Future<bool> sendReply(String text) async {
    if (state.isSending) return false;
    final attachments = List<String>.from(state.attachments);
    if (text.trim().isEmpty && attachments.isEmpty) {
      emit(state.copyWith(notice: _error(const ValidationFailure('الرجاء إدخال رد'))));
      return false;
    }
    final pending = _optimisticReply(text, attachments);
    emit(state.copyWith(
      isSending: true,
      replies: [...state.replies, pending],
    ));
    final result = await _sendReply(
      consultation: state.consultation,
      text: text,
      imageFilePaths: attachments,
    );
    return result.fold(
      onSuccess: (_) => _onReplySent(),
      onFailure: (f) => _onReplyFailed(pending, f),
    );
  }

  /// Sends a recorded voice message as a reply.
  Future<bool> sendVoiceReply(String voiceFilePath) async {
    if (state.isSending || voiceFilePath.isEmpty) return false;
    final pending = _optimisticReply('', const [], localVoicePath: voiceFilePath);
    emit(state.copyWith(
      isSending: true,
      replies: [...state.replies, pending],
    ));
    final result = await _sendReply(
      consultation: state.consultation,
      text: '',
      voiceFilePath: voiceFilePath,
    );
    return result.fold(
      onSuccess: (_) => _onReplySent(),
      onFailure: (f) => _onReplyFailed(pending, f),
    );
  }

  Future<void> toggleFavorite() async {
    final previous = state.consultation;
    final next = previous.copyWith(isFavorite: !previous.isFavorite);
    emit(state.copyWith(consultation: next));
    final result = await _toggleFavorite(
      consultationId: next.id,
      isFavorite: next.isFavorite,
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (f) => emit(
        state.copyWith(consultation: previous, notice: _error(f)),
      ),
    );
  }

  Future<void> submitReview(int rating) async {
    if (state.isReviewing) return;
    emit(state.copyWith(isReviewing: true));
    final result = await _submitReview(
      consultationId: state.consultation.id,
      rating: rating,
    );
    emit(result.fold(
      onSuccess: (saved) => state.copyWith(
        isReviewing: false,
        consultation: state.consultation.copyWith(rating: saved),
        notice: _notice(ChatNoticeKind.reviewThanks),
      ),
      onFailure: (f) =>
          state.copyWith(isReviewing: false, notice: _error(f)),
    ));
  }

  Future<void> addAttachment(MediaSource source) async {
    final path = await _mediaPicker.pickImage(source);
    if (path == null) return;
    emit(state.copyWith(attachments: [...state.attachments, path]));
  }

  Future<void> addFileAttachment() async {
    final path = await _mediaPicker.pickFile();
    if (path == null) return;
    emit(state.copyWith(attachments: [...state.attachments, path]));
  }

  void removeAttachment(int index) {
    if (index < 0 || index >= state.attachments.length) return;
    emit(state.copyWith(attachments: [...state.attachments]..removeAt(index)));
  }

  ChatDetailsState _loaded(List<ChatReply> replies) {
    return state.copyWith(
      loadStatus: ChatLoadStatus.loaded,
      replies: replies,
      consultation: state.consultation.copyWith(unreadCount: 0),
    );
  }

  ChatReply _optimisticReply(
    String text,
    List<String> localAttachments, {
    String localVoicePath = '',
  }) {
    return ChatReply(
      id: 0,
      text: text,
      userId: state.consultation.userId,
      consultationId: state.consultation.id,
      consultantId: state.consultation.consultantId,
      localAttachmentPaths: localAttachments,
      localVoicePath: localVoicePath,
      sentAt: DateTime.now().toString(),
      isSending: true,
    );
  }

  bool _onReplySent() {
    emit(state.copyWith(isSending: false, attachments: const []));
    loadReplies();
    return true;
  }

  bool _onReplyFailed(ChatReply pending, AppFailure failure) {
    final replies = state.replies.where((r) => r != pending).toList();
    emit(state.copyWith(
      isSending: false,
      replies: replies,
      notice: _error(failure),
    ));
    return false;
  }

  ChatNotice _error(AppFailure failure) =>
      _notice(ChatNoticeKind.error, failure.message);

  ChatNotice _notice(ChatNoticeKind kind, [String message = '']) {
    return ChatNotice(id: ++_noticeSeq, kind: kind, message: message);
  }
}
