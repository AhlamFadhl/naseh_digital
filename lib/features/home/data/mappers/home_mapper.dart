import 'package:naseh_digital/features/advisors/data/mappers/consultant_mapper.dart';
import 'package:naseh_digital/features/auth/data/mappers/user_mapper.dart';
import 'package:naseh_digital/features/auth/data/models/user_dto.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/consultations/data/mappers/consultation_mapper.dart';
import 'package:naseh_digital/features/home/domain/entities/home_dashboard.dart';

/// Maps the `home/data/get2` response to a [HomeDashboard].
abstract final class HomeMapper {
  static HomeDashboard fromJson(Map<String, dynamic> json) {
    return HomeDashboard(
      user: _parseUser(json['user']),
      categories: _parseList(json['categories'], ConsultationMapper.categoryFromJson),
      consultants: _parseList(json['consultants'], ConsultantMapper.fromJson),
      latestNotificationId: _parseNotificationId(json['notification']),
    );
  }

  static User? _parseUser(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    try {
      return UserMapper.toEntity(UserDto.fromJson(raw));
    } catch (_) {
      return null;
    }
  }

  static List<T> _parseList<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) parse,
  ) {
    if (raw is! List) return const [];
    return raw.cast<Map<String, dynamic>>().map(parse).toList();
  }

  static int? _parseNotificationId(dynamic raw) {
    if (raw is! Map) return null;
    return int.tryParse('${raw['not_id']}');
  }
}
