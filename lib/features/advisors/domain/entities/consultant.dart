import 'package:equatable/equatable.dart';

class Consultant extends Equatable {
  const Consultant({
    required this.id,
    required this.name,
    required this.image,
    this.specialization = '',
    this.qualifications = const [],
    this.description = '',
    this.experienceYears = '',
    this.rating = 0,
    this.consultationCount = 0,
  });

  final int id;
  final String name;
  final String image;
  final String specialization;
  final List<String> qualifications;
  final String description;
  final String experienceYears;
  final double rating;
  final int consultationCount;

  @override
  List<Object?> get props => [
        id,
        name,
        image,
        specialization,
        qualifications,
        description,
        experienceYears,
        rating,
        consultationCount,
      ];
}
