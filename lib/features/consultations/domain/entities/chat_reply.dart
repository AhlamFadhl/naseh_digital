import 'package:equatable/equatable.dart';

class ChatReply extends Equatable {
  const ChatReply({
    required this.id,
    required this.text,
    required this.userId,
    required this.consultationId,
    this.consultantId = 0,
    this.imagePaths = const [],
    this.localAttachmentPaths = const [],
    this.voicePath = '',
    this.localVoicePath = '',
    this.isFromConsultant = false,
    this.sentAt,
    this.isSending = false,
  });

  final int id;
  final String text;
  final int userId;
  final int consultationId;
  final int consultantId;
  final List<String> imagePaths;
  final List<String> localAttachmentPaths;
  final String voicePath;
  final String localVoicePath;
  final bool isFromConsultant;
  final String? sentAt;
  final bool isSending;

  bool get hasVoice => voicePath.isNotEmpty || localVoicePath.isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        text,
        userId,
        consultationId,
        consultantId,
        imagePaths,
        localAttachmentPaths,
        voicePath,
        localVoicePath,
        isFromConsultant,
        sentAt,
        isSending,
      ];
}

/// Data needed to send a new reply.
class NewReply extends Equatable {
  const NewReply({
    required this.consultationId,
    required this.consultantId,
    required this.userId,
    required this.text,
    this.imageFilePaths = const [],
    this.voiceFilePath,
  });

  final int consultationId;
  final int consultantId;
  final int userId;
  final String text;
  final List<String> imageFilePaths;
  final String? voiceFilePath;

  @override
  List<Object?> get props => [
        consultationId,
        consultantId,
        userId,
        text,
        imageFilePaths,
        voiceFilePath,
      ];
}

/// Data needed to open a new consultation.
class NewConsultation extends Equatable {
  const NewConsultation({
    required this.userId,
    required this.categoryId,
    required this.title,
    required this.content,
    this.consultantId = 0,
    this.imageFilePaths = const [],
  });

  final int userId;
  final int categoryId;
  final String title;
  final String content;
  final int consultantId;
  final List<String> imageFilePaths;

  @override
  List<Object?> get props =>
      [userId, categoryId, title, content, consultantId, imageFilePaths];
}
