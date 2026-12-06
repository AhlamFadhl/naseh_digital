import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/entities/reference_options.dart';
import 'package:naseh_digital/core/state/submit_state.dart';

class ProjectDataState extends Equatable {
  const ProjectDataState({
    this.submit = const SubmitState(),
    this.location,
    this.city,
    this.directorate,
    this.age,
    this.type,
    this.directorates = const [],
  });

  final SubmitState submit;
  final LocationOption? location;
  final CityOption? city;
  final DirectorateOption? directorate;
  final ProjectAgeOption? age;
  final ProjectTypeOption? type;
  final List<DirectorateOption> directorates;

  bool get isComplete =>
      location != null &&
      city != null &&
      directorate != null &&
      age != null &&
      type != null;

  ProjectDataState copyWith({
    SubmitState? submit,
    LocationOption? location,
    CityOption? city,
    DirectorateOption? directorate,
    bool clearDirectorate = false,
    ProjectAgeOption? age,
    ProjectTypeOption? type,
    List<DirectorateOption>? directorates,
  }) {
    return ProjectDataState(
      submit: submit ?? this.submit,
      location: location ?? this.location,
      city: city ?? this.city,
      directorate: clearDirectorate ? null : directorate ?? this.directorate,
      age: age ?? this.age,
      type: type ?? this.type,
      directorates: directorates ?? this.directorates,
    );
  }

  @override
  List<Object?> get props =>
      [submit, location, city, directorate, age, type, directorates];
}
