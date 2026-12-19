import 'package:domain/domain.dart';

/// DOMAIN layer (feature-local): pure logic, no Flutter, no network.
/// Lives here – not in the shared `domain` package – because only this
/// feature needs it.
class TrackingStep {
  const TrackingStep({
    required this.label,
    required this.isDone,
    required this.isCurrent,
  });

  final String label;
  final bool isDone;
  final bool isCurrent;
}

const _flow = [
  OrderStatus.placed,
  OrderStatus.preparing,
  OrderStatus.pickedUp,
  OrderStatus.delivered,
];

String statusLabel(OrderStatus status) => switch (status) {
  OrderStatus.placed => 'Order placed',
  OrderStatus.preparing => 'Being prepared',
  OrderStatus.pickedUp => 'On the way',
  OrderStatus.delivered => 'Delivered',
  OrderStatus.cancelled => 'Cancelled',
};

/// The progress steps to show for an order in [current] status.
List<TrackingStep> trackingSteps(OrderStatus current) {
  if (current == OrderStatus.cancelled) {
    return const [
      TrackingStep(label: 'Cancelled', isDone: true, isCurrent: true),
    ];
  }
  final at = _flow.indexOf(current);
  return [
    for (var i = 0; i < _flow.length; i++)
      TrackingStep(
        label: statusLabel(_flow[i]),
        isDone: i <= at,
        isCurrent: i == at,
      ),
  ];
}
