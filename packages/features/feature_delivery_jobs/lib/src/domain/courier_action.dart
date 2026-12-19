import 'package:domain/domain.dart';

/// The button a courier sees for an order, or null if there is nothing to do.
///
/// This mirrors the backend's rule so the UI only offers valid actions. The
/// backend still checks – this is for a good experience, not for security.
class CourierAction {
  const CourierAction(this.label, this.next);

  final String label;
  final OrderStatus next;
}

CourierAction? nextCourierAction(OrderStatus status) => switch (status) {
  OrderStatus.preparing => const CourierAction(
    'Mark picked up',
    OrderStatus.pickedUp,
  ),
  OrderStatus.pickedUp => const CourierAction(
    'Mark delivered',
    OrderStatus.delivered,
  ),
  _ => null, // placed: kitchen hasn't started; delivered/cancelled: done
};
