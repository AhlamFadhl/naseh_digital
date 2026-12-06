import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';

enum AskStatus { idle, sending, sent, failure }

class AskConsultationState extends Equatable {
  const AskConsultationState({
    this.status = AskStatus.idle,
    this.attachments = const [],
    this.failure,
  });

  static const int maxAttachments = 2;

  final AskStatus status;
  final List<String> attachments;
  final AppFailure? failure;

  bool get isSending => status == AskStatus.sending;
  bool get canAddAttachment => attachments.length < maxAttachments;

  AskConsultationState copyWith({
    AskStatus? status,
    List<String>? attachments,
    AppFailure? failure,
  }) {
    return AskConsultationState(
      status: status ?? this.status,
      attachments: attachments ?? this.attachments,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, attachments, failure];
}
