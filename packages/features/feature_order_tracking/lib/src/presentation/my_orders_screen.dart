import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:feature_order_tracking/src/data/order_tracking_repository.dart';
import 'package:feature_order_tracking/src/domain/tracking_steps.dart';
import 'package:feature_order_tracking/src/presentation/order_tracking_screen.dart';
import 'package:flutter/material.dart';

/// PRESENTATION layer. The shell sets [title] and [emptyMessage], so the same
/// screen reads "My orders" in customer_app and "My deliveries" in courier_app.
class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({
    super.key,
    required this.repository,
    this.title = 'My orders',
    this.emptyMessage = 'No orders yet.',
  });

  final OrderTrackingRepository repository;
  final String title;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: AppAsyncView<List<Order>>(
      load: repository.myOrders,
      builder: (context, orders, reload) => RefreshIndicator(
        onRefresh: reload,
        child: orders.isEmpty
            ? ListView(
                children: [
                  const SizedBox(height: AppSpacing.xl),
                  Center(child: Text(emptyMessage)),
                ],
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  for (final o in orders)
                    AppSectionCard(
                      icon: Icons.receipt_long,
                      title: 'Order ${o.id} · ${formatCents(o.totalCents)}',
                      subtitle: statusLabel(o.status),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => OrderTrackingScreen(
                            repository: repository,
                            orderId: o.id,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    ),
  );
}
