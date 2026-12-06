import 'package:equatable/equatable.dart';

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.description,
    this.sentAt,
  });

  final int id;
  final String title;
  final String description;
  final String? sentAt;

  DateTime get displayDate => DateTime.tryParse(sentAt ?? '') ?? DateTime.now();

  @override
  List<Object?> get props => [id, title, description, sentAt];
}
