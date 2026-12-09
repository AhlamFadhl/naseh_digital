import 'package:equatable/equatable.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    this.description = '',
    this.groupId,
    this.consultants = const [],
  });

  final int id;
  final String name;
  final String description;

  /// Linked evaluation group that must be uploaded before asking in this category.
  final int? groupId;

  /// Consultants linked to this category.
  final List<Consultant> consultants;

  @override
  List<Object?> get props => [id, name, description, groupId, consultants];
}

/// Used when the server returns no categories.
const List<Category> defaultCategories = [
  Category(id: 1, name: 'تسويقية', groupId: 1),
  Category(id: 2, name: 'مالية', groupId: 2),
  Category(id: 3, name: 'فنية', groupId: 4),
  Category(id: 4, name: 'ادارية', groupId: 5),
  Category(id: 5, name: 'قانونية', groupId: 6),
  Category(id: 6, name: 'موارد بشرية', groupId: 5),
  Category(id: 7, name: 'تمويلية', groupId: 3),
  Category(id: 8, name: 'التأمينات والضرائب', groupId: 6),
];
