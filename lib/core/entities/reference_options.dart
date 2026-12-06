import 'package:equatable/equatable.dart';

/// A selectable reference item identified by a numeric id and a display name.
abstract class ReferenceOption extends Equatable {
  const ReferenceOption({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

class CityOption extends ReferenceOption {
  const CityOption({required super.id, required super.name});
}

class DirectorateOption extends ReferenceOption {
  const DirectorateOption({
    required super.id,
    required super.name,
    required this.cityId,
  });

  final int cityId;

  @override
  List<Object?> get props => [id, name, cityId];
}

class LocationOption extends ReferenceOption {
  const LocationOption({required super.id, required super.name});
}

class ProjectAgeOption extends ReferenceOption {
  const ProjectAgeOption({required super.id, required super.name});
}

class ProjectTypeOption extends ReferenceOption {
  const ProjectTypeOption({required super.id, required super.name});
}
