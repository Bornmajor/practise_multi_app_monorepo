import 'package:api_client/api_client.dart';
import 'package:auth/auth.dart';
import 'package:domain/domain.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_order_tracking/feature_order_tracking.dart';

/// COMPOSITION ROOT – the one place where this app's objects are created and
/// connected. Features never create their own repositories or ApiClient;
/// they receive them from here through their constructors.
class AppDependencies {
  /// The entry point picks the [transport]: FakeBackend in dev, a real HTTP
  /// transport in staging and prod. That is why this file never imports
  /// fake_backend.
  AppDependencies(ApiTransport transport)
    : this._(ApiClient(transport: transport));

  AppDependencies._(this.api)
    : auth = AuthRepository(api: api, appRole: Role.customer),
      catalog = CatalogRepository(api),
      tracking = OrderTrackingRepository(api);

  final ApiClient api;
  final AuthRepository auth;
  final CatalogRepository catalog;
  final OrderTrackingRepository tracking;
}
