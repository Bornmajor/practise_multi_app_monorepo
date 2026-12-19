import 'package:customer_app/di/app_dependencies.dart';
import 'package:design_system/design_system.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_checkout/feature_checkout.dart';
import 'package:feature_order_tracking/feature_order_tracking.dart';
import 'package:flutter/material.dart';

/// Which features this app has, and how they connect. Features never import
/// each other – any "go from A to B" is decided here.
/// (Phase 2 replaces this with go_router.)
class HomeMenu extends StatelessWidget {
  const HomeMenu({super.key, required this.deps, required this.onSignOut});

  final AppDependencies deps;
  final void Function(BuildContext context) onSignOut;

  void _open(BuildContext context, Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Hi, ${deps.auth.currentUser?.name ?? ''}'),
      actions: [
        IconButton(
          tooltip: 'Sign out',
          icon: const Icon(Icons.logout),
          onPressed: () => onSignOut(context),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppSectionCard(
          icon: Icons.storefront,
          title: 'Catalog',
          subtitle: 'Browse and search food',
          // catalog → checkout → my orders: three features that don't know
          // each other, chained here by the shell.
          onTap: () => _open(
            context,
            CatalogScreen(
              repository: deps.catalog,
              onCheckout: () => _open(
                context,
                CheckoutScreen(
                  onNext: () =>
                      _open(context, MyOrdersScreen(repository: deps.tracking)),
                ),
              ),
            ),
          ),
        ),
        AppSectionCard(
          icon: Icons.local_shipping,
          title: 'My orders',
          subtitle: 'Track your food',
          onTap: () =>
              _open(context, MyOrdersScreen(repository: deps.tracking)),
        ),
      ],
    ),
  );
}
