import 'package:equatable/equatable.dart';

class ProjectInfo extends Equatable {
  const ProjectInfo({
    this.ownerName,
    this.name,
    this.idea,
    this.cityId,
    this.directorateId,
    this.locationId,
    this.ageId,
    this.typeId,
  });

  final String? ownerName;
  final String? name;
  final String? idea;
  final int? cityId;
  final int? directorateId;
  final int? locationId;
  final int? ageId;
  final int? typeId;

  ProjectInfo copyWith({
    String? ownerName,
    String? name,
    String? idea,
    int? cityId,
    int? directorateId,
    int? locationId,
    int? ageId,
    int? typeId,
  }) {
    return ProjectInfo(
      ownerName: ownerName ?? this.ownerName,
      name: name ?? this.name,
      idea: idea ?? this.idea,
      cityId: cityId ?? this.cityId,
      directorateId: directorateId ?? this.directorateId,
      locationId: locationId ?? this.locationId,
      ageId: ageId ?? this.ageId,
      typeId: typeId ?? this.typeId,
    );
  }

  @override
  List<Object?> get props => [
        ownerName,
        name,
        idea,
        cityId,
        directorateId,
        locationId,
        ageId,
        typeId,
      ];
}
