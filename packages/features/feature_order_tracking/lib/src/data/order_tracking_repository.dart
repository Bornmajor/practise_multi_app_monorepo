import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:domain/domain.dart';

/// DATA layer: talks to the backend and turns JSON into domain models.
/// Screens never see JSON or ApiClient.
class OrderTrackingRepository {
  const OrderTrackingRepository(this._api);

  final ApiClient _api;

  /// "Mine" means different things per role – the backend decides.
  Future<Result<List<Order>>> myOrders() async =>
      (await _api.get('/orders/mine')).map(
        (json) => [
          for (final o in (json! as List).cast<Map<String, dynamic>>())
            Order.fromJson(o),
        ],
      );

  Future<Result<Order>> order(String id) async => (await _api.get(
    '/orders/$id',
  )).map((json) => Order.fromJson(json! as Map<String, dynamic>));
}
