import 'package:naseh_digital/core/error/app_exception.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/endpoints.dart';
import 'package:naseh_digital/features/home/data/mappers/home_mapper.dart';
import 'package:naseh_digital/features/home/domain/entities/home_dashboard.dart';

abstract class HomeRemoteDataSource {
  Future<HomeDashboard> fetchDashboard(Map<String, dynamic> payload);
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<HomeDashboard> fetchDashboard(Map<String, dynamic> payload) async {
    final data = await _client.post(ApiEndpoints.homeData, data: payload);
    if (data is! Map<String, dynamic>) {
      throw const ParseException('Unexpected home response');
    }
    return HomeMapper.fromJson(data);
  }
}
