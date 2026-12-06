import 'package:naseh_digital/core/constants/yemen_reference_data.dart';
import 'package:naseh_digital/core/entities/reference_options.dart';

/// Pure lookup over static reference data (cities, directorates, ...).
class LocationLookupService {
  const LocationLookupService();

  List<CityOption> get cities => yemenCities;
  List<LocationOption> get locations => projectLocationOptions;
  List<ProjectAgeOption> get projectAges => projectAgeOptions;
  List<ProjectTypeOption> get projectTypes => projectTypeOptions;

  List<DirectorateOption> directoratesForCity(int cityId) =>
      yemenDirectorates.where((d) => d.cityId == cityId).toList();

  CityOption? findCityByName(String name) => _byName(cities, name);
  CityOption? findCityById(int id) => _byId(cities, id);

  DirectorateOption? findDirectorateByName(String name, {int? cityId}) {
    final scope =
        cityId == null ? yemenDirectorates : directoratesForCity(cityId);
    return _byName(scope, name);
  }

  DirectorateOption? findDirectorateById(int id) =>
      _byId(yemenDirectorates, id);

  LocationOption? findLocationByName(String name) => _byName(locations, name);
  LocationOption? findLocationById(int id) => _byId(locations, id);

  ProjectAgeOption? findAgeByTitle(String title) => _byName(projectAges, title);
  ProjectAgeOption? findAgeById(int id) => _byId(projectAges, id);

  ProjectTypeOption? findTypeByName(String name) => _byName(projectTypes, name);
  ProjectTypeOption? findTypeById(int id) => _byId(projectTypes, id);

  T? _byName<T extends ReferenceOption>(List<T> items, String name) {
    for (final item in items) {
      if (item.name == name) return item;
    }
    return null;
  }

  T? _byId<T extends ReferenceOption>(List<T> items, int id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}
