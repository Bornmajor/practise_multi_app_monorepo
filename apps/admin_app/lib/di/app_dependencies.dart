import 'package:api_client/api_client.dart';
import 'package:auth/auth.dart';
import 'package:domain/domain.dart';
import 'package:fake_backend/fake_backend.dart';
import 'package:feature_admin_dashboard/feature_admin_dashboard.dart';
import 'package:feature_user_management/feature_user_management.dart';

/// COMPOSITION ROOT – the one place where this app's objects are created and
/// connected. Features never create their own repositories or ApiClient;
/// they receive them from here through their constructors.
class AppDependencies {
  /// [latency] is the fake network delay; tests pass Duration.zero.
  factory AppDependencies({
    Duration latency = const Duration(milliseconds: 300),
  }) => AppDependencies._(ApiClient(transport: FakeBackend(latency: latency)));

  AppDependencies._(this.api)
    : auth = AuthRepository(api: api, appRole: Role.admin),
      dashboard = DashboardRepository(api),
      users = UsersRepository(api);

  final ApiClient api;
  final AuthRepository auth;
  final DashboardRepository dashboard;
  final UsersRepository users;
}
