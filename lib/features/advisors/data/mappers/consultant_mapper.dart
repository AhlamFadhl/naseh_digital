import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';

/// Maps the backend consultant JSON (`cnslt_*` keys) to a [Consultant].
abstract final class ConsultantMapper {
  static Consultant fromJson(Map<String, dynamic> json) {
    return Consultant(
      id: json['cnslt_id'] as int,
      name: json['cnslt_name'] as String,
      image: (json['cnslt_image'] as String?) ?? '',
      specialization: (json['cnslt_specialization'] as String?) ?? '',
      qualifications: _splitQualifications(json['cnslt_qualifications']),
      description: (json['cnslt_description'] as String?) ?? '',
      experienceYears: '${json['conslt_experience_year'] ?? ''}',
      rating: _toDouble(json['cnslt_rate']),
      consultationCount: _toInt(json['cnslt_count']),
    );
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
