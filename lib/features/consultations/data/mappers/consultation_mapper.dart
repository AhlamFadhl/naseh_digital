import 'package:naseh_digital/features/advisors/data/mappers/consultant_mapper.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/entities/chat_reply.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';

/// Maps backend JSON (`cat_*`, `qst_*`, `rsp_*`) to consultation entities.
abstract final class ConsultationMapper {
  static Category categoryFromJson(
    Map<String, dynamic> json, {
    bool includeConsultants = true,
  }) {
    return Category(
      id: json['cat_no'] as int,
      name: (json['cat_name'] as String?) ?? '',
      description: (json['cat_dscr'] as String?) ?? '',
      groupId: _parseOptionalInt(json['group_id']),
      consultants: includeConsultants
          ? _parseConsultants(json['consultants'])
          : const [],
    );
  }

  static List<Consultant> _parseConsultants(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => ConsultantMapper.fromJson(
            item,
            includeCategories: false,
          ),
        )
        .toList();
  }

  static Consultation consultationFromJson(Map<String, dynamic> json) {
    return Consultation(
      id: json['qst_id'] as int,
      title: (json['qst_title'] as String?) ?? '',
      content: (json['qst_content'] as String?) ?? '',
      categoryId: json['qst_cat'] as int,
      categoryName: (json['cat_name'] as String?) ?? '',
      userId: (json['qst_user'] as int?) ?? 0,
      consultantId: (json['qst_consultant'] as int?) ?? 0,
      imagePath: (json['qst_img'] as String?) ?? '',
      createdAt: json['qst_datetime'] as String?,
      lastActivityAt: json['last_date'] as String?,
      isClosed: json['qst_close'] == 1,
      unreadCount: (json['rsp_count'] as int?) ?? 0,
      isFavorite: ((json['fav'] as int?) ?? 0) != 0,
      rating: _parseRating(json['reviews']),
      consultant: json['cnslt_id'] == null
          ? null
          : ConsultantMapper.fromJson(json),
    );
  }

  static ChatReply replyFromJson(Map<String, dynamic> json) {
    final images = (json['rsp_img'] as String?) ?? '';
    final voice = ((json['rsp_voice'] as String?) ?? '').trim();
    return ChatReply(
      id: json['rsp_id'] as int,
      text: (json['rsp_txt'] as String?) ?? '',
      userId: (json['rsp_user'] as int?) ?? 0,
      consultationId: json['rsp_qustion'] as int,
      consultantId: (json['rsp_conslt'] as int?) ?? 0,
      imagePaths: images.isEmpty ? const [] : images.split(','),
      voicePath: voice,
      isFromConsultant: json['rsp_type'] == 1,
      sentAt: json['rsp_datetime'] as String?,
    );
  }

  /// `reviews` is `false` when absent, otherwise a map with `rvw_rating`.
  static int? _parseRating(dynamic reviews) {
    if (reviews is! Map) return null;
    return int.tryParse('${reviews['rvw_rating']}');
  }

  static int? _parseOptionalInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse('$value');
  }
}
