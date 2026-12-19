import 'package:domain/domain.dart';
import 'package:feature_delivery_jobs/src/domain/courier_action.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preparing → pick up → deliver', () {
    expect(
      nextCourierAction(OrderStatus.preparing)!.next,
      OrderStatus.pickedUp,
    );
    expect(
      nextCourierAction(OrderStatus.pickedUp)!.next,
      OrderStatus.delivered,
    );
  });

  test('no action before the kitchen starts or after delivery', () {
    expect(nextCourierAction(OrderStatus.placed), isNull);
    expect(nextCourierAction(OrderStatus.delivered), isNull);
  });
}
