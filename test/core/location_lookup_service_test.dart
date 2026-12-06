import 'package:flutter_test/flutter_test.dart';
import 'package:naseh_digital/core/services/location_lookup_service.dart';

void main() {
  const lookup = LocationLookupService();

  test('exposes reference lists', () {
    expect(lookup.cities, isNotEmpty);
    expect(lookup.locations, isNotEmpty);
    expect(lookup.projectTypes, isNotEmpty);
    expect(lookup.projectAges, isNotEmpty);
  });

  test('finds city by name and id', () {
    final city = lookup.findCityByName('عدن');
    expect(city, isNotNull);
    expect(lookup.findCityById(city!.id), city);
  });

  test('directoratesForCity only returns that city', () {
    final city = lookup.findCityByName('عدن')!;
    final list = lookup.directoratesForCity(city.id);
    expect(list, isNotEmpty);
    expect(list.every((d) => d.cityId == city.id), isTrue);
  });

  test('findDirectorateByName honors city scope', () {
    final aden = lookup.findCityByName('عدن')!;
    final sanaa = lookup.findCityByName('صنعاء')!;
    final dir = lookup.directoratesForCity(aden.id).first;
    expect(lookup.findDirectorateByName(dir.name, cityId: aden.id), dir);
    expect(lookup.findDirectorateByName(dir.name, cityId: sanaa.id), isNull);
  });

  test('finds location, age and type', () {
    expect(lookup.findLocationByName('من المنزل')?.id, 1);
    expect(lookup.findAgeByTitle('فكره مشروع')?.id, 1);
    expect(lookup.findTypeByName('زراعي')?.id, 1);
  });

  test('unknown names return null', () {
    expect(lookup.findCityByName('nope'), isNull);
    expect(lookup.findLocationByName('nope'), isNull);
    expect(lookup.findAgeByTitle('nope'), isNull);
    expect(lookup.findTypeByName('nope'), isNull);
    expect(lookup.findCityById(-1), isNull);
  });
}
