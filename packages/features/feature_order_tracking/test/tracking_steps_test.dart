import 'package:domain/domain.dart';
import 'package:feature_order_tracking/src/domain/tracking_steps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('steps up to the current status are done', () {
    final steps = trackingSteps(OrderStatus.preparing);
    expect(steps.map((s) => s.isDone), [true, true, false, false]);
    expect(steps.singleWhere((s) => s.isCurrent).label, 'Being prepared');
  });

  test('a cancelled order shows a single cancelled step', () {
    final steps = trackingSteps(OrderStatus.cancelled);
    expect(steps.single.label, 'Cancelled');
  });
}
