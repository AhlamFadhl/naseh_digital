import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/endpoints.dart';
import 'package:naseh_digital/features/consultations/data/datasources/consultation_remote_datasource.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late ConsultationRemoteDataSourceImpl dataSource;

  setUp(() {
    client = _MockApiClient();
    dataSource = ConsultationRemoteDataSourceImpl(client);
  });

  void stubCategories(dynamic response) {
    when(() => client.get(ApiEndpoints.categories))
        .thenAnswer((_) async => response);
  }

  group('when loading categories', () {
    group('given the server wraps them in a "categories" envelope', () {
      test('should parse every category', () async {
        stubCategories({
          'categories': [
            {'cat_no': 1, 'cat_name': 'تسويقية', 'cat_dscr': ''},
            {'cat_no': 2, 'cat_name': 'مالية', 'cat_dscr': null},
          ],
        });

        final result = await dataSource.getCategories();

        expect(result, const [
          Category(id: 1, name: 'تسويقية', description: ''),
          Category(id: 2, name: 'مالية', description: ''),
        ]);
      });
    });

    group('given the server returns a bare list', () {
      test('should still parse the categories', () async {
        stubCategories([
          {'cat_no': 3, 'cat_name': 'فنية', 'cat_dscr': ''},
        ]);

        final result = await dataSource.getCategories();

        expect(result.single.id, 3);
      });
    });

    group('given the envelope has no "categories" list', () {
      test('should throw a ParseException', () {
        stubCategories({'status': 0});

        expect(dataSource.getCategories, throwsA(isA<ParseException>()));
      });
    });
  });
}
