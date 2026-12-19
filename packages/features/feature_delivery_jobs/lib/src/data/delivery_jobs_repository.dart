import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:domain/domain.dart';

class DeliveryJobsRepository {
  const DeliveryJobsRepository(this._api);

  final ApiClient _api;

  /// Jobs nobody has taken yet.
  Future<Result<List<Order>>> openJobs() async =>
      (await _api.get('/courier/jobs')).map(_orders);

  /// Jobs this courier accepted and hasn't delivered yet.
  /// (Same endpoint order_tracking uses – features may share ENDPOINTS,
  /// never each other's code.)
  Future<Result<List<Order>>> activeJobs() async =>
      (await _api.get('/orders/mine')).map(
        (json) => [
          for (final o in _orders(json))
            if (o.status != OrderStatus.delivered) o,
        ],
      );

  Future<Result<Order>> accept(String orderId) async =>
      (await _api.post('/courier/jobs/$orderId/accept')).map(_order);

  Future<Result<Order>> updateStatus(String orderId, OrderStatus next) async =>
      (await _api.patch('/orders/$orderId/status', {
        'status': next.name,
      })).map(_order);

  static List<Order> _orders(Object? json) => [
    for (final o in (json! as List).cast<Map<String, dynamic>>())
      Order.fromJson(o),
  ];

  static Order _order(Object? json) =>
      Order.fromJson(json! as Map<String, dynamic>);
}
