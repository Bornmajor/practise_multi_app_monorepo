import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

/// Shared by customer_app and courier_app (same screen, each app's colours).
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, this.current = OrderStatus.preparing});

  final OrderStatus current;

  @override
  Widget build(BuildContext context) {
    final steps = OrderStatus.values.where((s) => s != OrderStatus.cancelled);
    return Scaffold(
      appBar: AppBar(title: const Text('Order tracking')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          for (final s in steps)
            ListTile(
              leading: Icon(
                s.index <= current.index
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: s.index <= current.index
                    ? context.appColors.success
                    : context.appColors.onSurface,
              ),
              title: Text(s.name),
            ),
        ],
      ),
    );
  }
}
