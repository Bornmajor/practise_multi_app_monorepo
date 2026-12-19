import 'package:api_client/api_client.dart';
import 'package:auth/auth.dart';
import 'package:domain/domain.dart';
import 'package:fake_backend/fake_backend.dart';
import 'package:feature_delivery_jobs/feature_delivery_jobs.dart';
import 'package:feature_order_tracking/feature_order_tracking.dart';

/// COMPOSITION ROOT – the one place where this app's objects are created and
/// connected. Features never create their own repositories or ApiClient;
/// they receive them from here through their constructors.
class AppDependencies {
  /// [latency] is the fake network delay; tests pass Duration.zero.
  factory AppDependencies({
    Duration latency = const Duration(milliseconds: 300),
  }) => AppDependencies._(ApiClient(transport: FakeBackend(latency: latency)));

  AppDependencies._(this.api)
    : auth = AuthRepository(api: api, appRole: Role.courier),
      jobs = DeliveryJobsRepository(api),
      tracking = OrderTrackingRepository(api);

  final ApiClient api;
  final AuthRepository auth;
  final DeliveryJobsRepository jobs;
  final OrderTrackingRepository tracking;
}
