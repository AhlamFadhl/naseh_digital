import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({required this.id, required this.name, this.description = ''});

  final int id;
  final String name;
  final String description;

  @override
  List<Object?> get props => [id, name, description];
}

/// Used when the server returns no categories.
const List<Category> defaultCategories = [
  Category(id: 1, name: 'تسويقية'),
  Category(id: 2, name: 'مالية'),
  Category(id: 3, name: 'فنية'),
  Category(id: 4, name: 'ادارية'),
  Category(id: 5, name: 'قانونية'),
  Category(id: 6, name: 'موارد بشرية'),
  Category(id: 7, name: 'تمويلية'),
  Category(id: 8, name: 'التأمينات والضرائب'),
];
