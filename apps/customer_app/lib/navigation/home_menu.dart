import 'package:app_bootstrap/app_bootstrap.dart';
import 'package:core/core.dart';
import 'package:customer_app/di/app_dependencies.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_checkout/feature_checkout.dart';
import 'package:feature_order_tracking/feature_order_tracking.dart';
import 'package:flutter/material.dart';

/// Which features this app has, and how they connect. Features never import
/// each other – any "go from A to B" is decided here.
/// (Phase 2 replaces this with go_router.)
class HomeMenu extends StatelessWidget {
  const HomeMenu({
    super.key,
    required this.deps,
    required this.client,
    required this.onSignOut,
  });

  final AppDependencies deps;

  /// Which optional features this client has switched on.
  final ClientConfig client;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => FeatureMenu(
    userName: deps.auth.currentUser?.name ?? '',
    onSignOut: onSignOut,
    entries: [
      MenuEntry(
        icon: Icons.storefront,
        title: 'Catalog',
        subtitle: 'Browse and search food',
        // catalog → checkout → my orders: three features that don't know
        // each other, chained here by the shell.
        onTap: (context) => openScreen(
          context,
          CatalogScreen(
            repository: deps.catalog,
            onCheckout: () => openScreen(
              context,
              CheckoutScreen(
                onNext: () => openScreen(
                  context,
                  MyOrdersScreen(repository: deps.tracking),
                ),
              ),
            ),
          ),
        ),
      ),
      // Optional per client (white-label feature flag). Hidden is not removed:
      // the backend must also refuse it for clients without the feature.
      if (client.has(ClientFeatures.orderTracking))
        MenuEntry(
          icon: Icons.local_shipping,
          title: 'My orders',
          subtitle: 'Track your food',
          onTap: (context) =>
              openScreen(context, MyOrdersScreen(repository: deps.tracking)),
        ),
    ],
  );
}
