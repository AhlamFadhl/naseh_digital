import 'package:naseh_digital/features/advisors/data/mappers/consultant_mapper.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/auth/data/mappers/user_mapper.dart';
import 'package:naseh_digital/features/auth/data/models/user_dto.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/consultations/data/mappers/consultation_mapper.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/home/domain/entities/home_dashboard.dart';

/// Maps the `home/data/get2` response to a [HomeDashboard].
abstract final class HomeMapper {
  static HomeDashboard fromJson(Map<String, dynamic> json) {
    final consultants =
        _parseList(json['consultants'], ConsultantMapper.fromJson);
    final categories = _enrichCategories(
      _parseList(json['categories'], ConsultationMapper.categoryFromJson),
      consultants,
    );
    return HomeDashboard(
      user: _parseUser(json['user']),
      categories: categories,
      consultants: consultants,
      latestNotificationId: _parseNotificationId(json['notification']),
    );
  }

  /// Replaces summary consultants inside categories with full [Consultant]
  /// records from the same dashboard payload when available.
  static List<Category> _enrichCategories(
    List<Category> categories,
    List<Consultant> consultants,
  ) {
    if (consultants.isEmpty) return categories;
    final byId = {for (final c in consultants) c.id: c};
    return categories
        .map(
          (cat) => cat.consultants.isEmpty
              ? cat
              : Category(
                  id: cat.id,
                  name: cat.name,
                  description: cat.description,
                  groupId: cat.groupId,
                  consultants: [
                    for (final c in cat.consultants) byId[c.id] ?? c,
                  ],
                ),
        )
        .toList();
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
