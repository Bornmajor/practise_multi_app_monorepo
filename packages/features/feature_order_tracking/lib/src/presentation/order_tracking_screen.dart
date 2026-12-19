import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:feature_order_tracking/src/data/order_tracking_repository.dart';
import 'package:feature_order_tracking/src/domain/tracking_steps.dart';
import 'package:flutter/material.dart';

/// One order: progress steps + items. Pull down to refresh the status.
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({
    super.key,
    required this.repository,
    required this.orderId,
  });

  final OrderTrackingRepository repository;
  final String orderId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Order $orderId')),
    body: AppAsyncView<Order>(
      load: () => repository.order(orderId),
      builder: (context, order, reload) => RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            for (final step in trackingSteps(order.status))
              ListTile(
                leading: Icon(
                  step.isDone
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: step.isDone
                      ? context.appColors.success
                      : context.appColors.onSurface,
                ),
                title: Text(
                  step.label,
                  style: step.isCurrent
                      ? const TextStyle(fontWeight: FontWeight.bold)
                      : null,
                ),
              ),
            const Divider(),
            for (final item in order.items)
              ListTile(
                title: Text('${item.quantity} × ${item.name}'),
                trailing: Text(formatCents(item.totalCents)),
              ),
            ListTile(
              title: const Text('Total'),
              trailing: Text(
                formatCents(order.totalCents),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
