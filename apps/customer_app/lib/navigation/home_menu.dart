import 'package:design_system/design_system.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_checkout/feature_checkout.dart';
import 'package:feature_order_tracking/feature_order_tracking.dart';
import 'package:flutter/material.dart';

/// The shell decides which features this app has and how they connect.
/// (Phase 1+ replaces this with go_router.)
class HomeMenu extends StatelessWidget {
  const HomeMenu({super.key});

  void _open(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('customer_app')),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppSectionCard(
          icon: Icons.storefront,
          title: 'Catalog',
          subtitle: 'Browse and order',
          // Catalog -> Checkout -> Tracking: three features that do NOT
          // know each other. The shell chains them here.
          onTap: () => _open(
            context,
            CatalogScreen(
              onNext: () => _open(
                context,
                CheckoutScreen(
                  onNext: () => _open(context, const OrderTrackingScreen()),
                ),
              ),
            ),
          ),
        ),
        AppSectionCard(
          icon: Icons.local_shipping,
          title: 'Track my order',
          subtitle: 'Where is my food?',
          onTap: () => _open(context, const OrderTrackingScreen()),
        ),
      ],
    ),
  );
}
