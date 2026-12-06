import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/services/location_lookup_service.dart';
import 'package:naseh_digital/core/state/submit_state.dart';
import 'package:naseh_digital/features/account/domain/usecases/update_project_data_usecase.dart';
import 'package:naseh_digital/features/account/presentation/cubits/project_data_state.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';

class ProjectDataCubit extends Cubit<ProjectDataState> {
  ProjectDataCubit({
    required ProjectInfo current,
    required UpdateProjectDataUseCase updateProject,
    required LocationLookupService lookup,
  })  : _updateProject = updateProject,
        _lookup = lookup,
        super(_initialState(current, lookup));

  final UpdateProjectDataUseCase _updateProject;
  final LocationLookupService _lookup;

  static ProjectDataState _initialState(
    ProjectInfo project,
    LocationLookupService lookup,
  ) {
    final cityId = project.cityId;
    return ProjectDataState(
      location: _find(project.locationId, lookup.findLocationById),
      city: _find(cityId, lookup.findCityById),
      directorate: _find(project.directorateId, lookup.findDirectorateById),
      age: _find(project.ageId, lookup.findAgeById),
      type: _find(project.typeId, lookup.findTypeById),
      directorates:
          cityId == null ? const [] : lookup.directoratesForCity(cityId),
    );
  }

  static T? _find<T>(int? id, T? Function(int) finder) {
    return id == null ? null : finder(id);
  }

  void selectLocation(String name) =>
      emit(state.copyWith(location: _lookup.findLocationByName(name)));

  void selectProjectType(String name) =>
      emit(state.copyWith(type: _lookup.findTypeByName(name)));

  void selectProjectAge(String title) =>
      emit(state.copyWith(age: _lookup.findAgeByTitle(title)));

  void selectCity(String name) {
    final city = _lookup.findCityByName(name);
    if (city == null || city == state.city) return;
    emit(state.copyWith(
      city: city,
      directorates: _lookup.directoratesForCity(city.id),
      clearDirectorate: true,
    ));
  }

  void selectDirectorate(String name) {
    emit(state.copyWith(
      directorate:
          _lookup.findDirectorateByName(name, cityId: state.city?.id),
    ));
  }

  Future<void> submit({
    required String ownerName,
    required String projectName,
    required String projectIdea,
  }) async {
    if (state.submit.isSubmitting) return;
    if (!state.isComplete) {
      return _emitSubmit(
        const SubmitState(
          status: SubmitStatus.failure,
          failure: ValidationFailure('أكمل بيانات المشروع'),
        ),
      );
    }
    _emitSubmit(const SubmitState(status: SubmitStatus.submitting));
    final result = await _updateProject(
      _buildProject(ownerName, projectName, projectIdea),
    );
    _emitSubmit(result.fold(
      onSuccess: (_) => const SubmitState(status: SubmitStatus.success),
      onFailure: (f) => SubmitState(status: SubmitStatus.failure, failure: f),
    ));
  }

  void _emitSubmit(SubmitState submit) =>
      emit(state.copyWith(submit: submit));

  ProjectInfo _buildProject(String owner, String name, String idea) {
    return ProjectInfo(
      ownerName: owner,
      name: name,
      idea: idea,
      cityId: state.city!.id,
      directorateId: state.directorate!.id,
      locationId: state.location!.id,
      ageId: state.age!.id,
      typeId: state.type!.id,
    );
  }
}
