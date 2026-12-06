import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/home/domain/entities/home_dashboard.dart';

abstract class HomeRepository {
  Future<Result<HomeDashboard>> fetchDashboard(int userId);
}
