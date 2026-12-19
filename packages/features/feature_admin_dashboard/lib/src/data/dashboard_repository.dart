import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:feature_admin_dashboard/src/domain/dashboard_stats.dart';

class DashboardRepository {
  const DashboardRepository(this._api);

  final ApiClient _api;

  Future<Result<DashboardStats>> fetchStats() async => (await _api.get(
    '/admin/stats',
  )).map((json) => DashboardStats.fromJson(json! as Map<String, dynamic>));
}
