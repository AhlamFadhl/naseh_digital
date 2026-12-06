import 'package:equatable/equatable.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';

class HomeDashboard extends Equatable {
  const HomeDashboard({
    this.user,
    this.categories = const [],
    this.consultants = const [],
    this.latestNotificationId,
  });

  /// Fresh user profile, when the server sent one.
  final User? user;
  final List<Category> categories;
  final List<Consultant> consultants;
  final int? latestNotificationId;

  @override
  List<Object?> get props =>
      [user, categories, consultants, latestNotificationId];
}
