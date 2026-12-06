import 'package:equatable/equatable.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';

enum ChatLoadStatus { initial, loading, loaded, failure }

enum ChatNoticeKind { error, reviewThanks }

/// A one-shot message for the UI (toast). [id] makes repeats distinct.
class ChatNotice extends Equatable {
  const ChatNotice({required this.id, required this.kind, this.message = ''});

  final int id;
  final ChatNoticeKind kind;
  final String message;

  @override
  List<Object?> get props => [id, kind, message];
}

class ChatDetailsState extends Equatable {
  const ChatDetailsState({
    required this.consultation,
    this.loadStatus = ChatLoadStatus.initial,
    this.replies = const [],
    this.attachments = const [],
    this.isSending = false,
    this.isReviewing = false,
    this.notice,
  });

  final Consultation consultation;
  final ChatLoadStatus loadStatus;
  final List<ChatReply> replies;
  final List<String> attachments;
  final bool isSending;
  final bool isReviewing;
  final ChatNotice? notice;

  bool get canReply => !consultation.isClosed;

  /// There is at least one real reply beyond the original question.
  bool get hasConversation => replies.length > 1;

  /// `notice` is cleared unless passed again, so each is delivered once.
  ChatDetailsState copyWith({
    Consultation? consultation,
    ChatLoadStatus? loadStatus,
    List<ChatReply>? replies,
    List<String>? attachments,
    bool? isSending,
    bool? isReviewing,
    ChatNotice? notice,
  }) {
    return ChatDetailsState(
      consultation: consultation ?? this.consultation,
      loadStatus: loadStatus ?? this.loadStatus,
      replies: replies ?? this.replies,
      attachments: attachments ?? this.attachments,
      isSending: isSending ?? this.isSending,
      isReviewing: isReviewing ?? this.isReviewing,
      notice: notice,
    );
  }

  @override
  List<Object?> get props => [
        consultation,
        loadStatus,
        replies,
        attachments,
        isSending,
        isReviewing,
        notice,
      ];
}
