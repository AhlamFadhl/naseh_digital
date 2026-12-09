import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/data/mappers/consultation_mapper.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';

/// Maps the backend consultant JSON (`cnslt_*` keys) to a [Consultant].
abstract final class ConsultantMapper {
  static Consultant fromJson(
    Map<String, dynamic> json, {
    bool includeCategories = true,
  }) {
    return Consultant(
      id: json['cnslt_id'] as int,
      name: (json['cnslt_name'] as String?) ?? '',
      image: (json['cnslt_image'] as String?) ?? '',
      specialization: (json['cnslt_specialization'] as String?) ?? '',
      qualifications: _splitQualifications(json['cnslt_qualifications']),
      description: (json['cnslt_description'] as String?) ?? '',
      experienceYears:
          '${json['cnslt_experience_year'] ?? json['conslt_experience_year'] ?? ''}',
      rating: _toDouble(json['cnslt_rate']),
      consultationCount: _toInt(json['cnslt_count']),
      categories: includeCategories
          ? _parseCategories(json['categories'])
          : const [],
    );
  }

  static List<Category> _parseCategories(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => ConsultationMapper.categoryFromJson(
            item,
            includeConsultants: false,
          ),
        )
        .toList();
  }

  static List<String> _splitQualifications(dynamic raw) {
    if (raw is! String || raw.isEmpty) return const [];
    return raw.split('*');
  }

  static double _toDouble(dynamic value) {
    return double.tryParse('${value ?? 0}') ?? 0;
  }

  static int _toInt(dynamic value) {
    return int.tryParse('${value ?? 0}') ?? 0;
  }
}
