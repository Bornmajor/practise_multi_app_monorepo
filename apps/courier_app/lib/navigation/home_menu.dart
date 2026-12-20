import 'package:app_bootstrap/app_bootstrap.dart';
import 'package:courier_app/di/app_dependencies.dart';
import 'package:feature_delivery_jobs/feature_delivery_jobs.dart';
import 'package:feature_live_location/feature_live_location.dart';
import 'package:feature_order_tracking/feature_order_tracking.dart';
import 'package:flutter/material.dart';

/// Which features this app has, and how they connect. Features never import
/// each other – any "go from A to B" is decided here.
/// (Phase 2 replaces this with go_router.)
class HomeMenu extends StatelessWidget {
  const HomeMenu({super.key, required this.deps, required this.onSignOut});

  final AppDependencies deps;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => FeatureMenu(
    userName: deps.auth.currentUser?.name ?? '',
    onSignOut: onSignOut,
    entries: [
      MenuEntry(
        icon: Icons.delivery_dining,
        title: 'Delivery jobs',
        subtitle: 'Accept and deliver',
        onTap: (context) =>
            openScreen(context, DeliveryJobsScreen(repository: deps.jobs)),
      ),
      MenuEntry(
        icon: Icons.local_shipping,
        title: 'My deliveries',
        subtitle: 'Same tracking feature as the customer app',
        onTap: (context) => openScreen(
          context,
          MyOrdersScreen(
            repository: deps.tracking,
            title: 'My deliveries',
            emptyMessage: 'Accept a job to see it here.',
          ),
        ),
      ),
      MenuEntry(
        icon: Icons.my_location,
        title: 'Live location',
        subtitle: 'Coming in Phase 3',
        onTap: (context) => openScreen(context, const LiveLocationScreen()),
      ),
    ],
  );
}
