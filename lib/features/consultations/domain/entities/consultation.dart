import 'package:equatable/equatable.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';

class Consultation extends Equatable {
  const Consultation({
    required this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.categoryName = '',
    this.userId = 0,
    this.consultantId = 0,
    this.imagePath = '',
    this.createdAt,
    this.lastActivityAt,
    this.isClosed = false,
    this.unreadCount = 0,
    this.isFavorite = false,
    this.rating,
    this.consultant,
  });

  final int id;
  final String title;
  final String content;
  final int categoryId;
  final String categoryName;
  final int userId;
  final int consultantId;
  final String imagePath;
  final String? createdAt;
  final String? lastActivityAt;
  final bool isClosed;
  final int unreadCount;
  final bool isFavorite;
  final int? rating;
  final Consultant? consultant;

  bool get hasConsultant => consultant != null;
  bool get isReviewed => rating != null;
  bool get hasUnread => unreadCount != 0;

  /// Date shown in the list: last reply, falling back to creation time.
  DateTime get displayDate {
    final raw = (lastActivityAt ?? '').isEmpty ? createdAt : lastActivityAt;
    return DateTime.tryParse(raw ?? '') ?? DateTime.now();
  }

  Consultation copyWith({bool? isFavorite, int? rating, int? unreadCount}) {
    return Consultation(
      id: id,
      title: title,
      content: content,
      categoryId: categoryId,
      categoryName: categoryName,
      userId: userId,
      consultantId: consultantId,
      imagePath: imagePath,
      createdAt: createdAt,
      lastActivityAt: lastActivityAt,
      isClosed: isClosed,
      unreadCount: unreadCount ?? this.unreadCount,
      isFavorite: isFavorite ?? this.isFavorite,
      rating: rating ?? this.rating,
      consultant: consultant,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        categoryId,
        categoryName,
        userId,
        consultantId,
        imagePath,
        createdAt,
        lastActivityAt,
        isClosed,
        unreadCount,
        isFavorite,
        rating,
        consultant,
      ];
}
