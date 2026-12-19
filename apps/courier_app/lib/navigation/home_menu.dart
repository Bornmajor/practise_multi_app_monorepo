import 'package:courier_app/di/app_dependencies.dart';
import 'package:design_system/design_system.dart';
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
          icon: Icons.delivery_dining,
          title: 'Delivery jobs',
          subtitle: 'Accept and deliver',
          onTap: () =>
              _open(context, DeliveryJobsScreen(repository: deps.jobs)),
        ),
        AppSectionCard(
          icon: Icons.local_shipping,
          title: 'My deliveries',
          subtitle: 'Same tracking feature as the customer app',
          onTap: () => _open(
            context,
            MyOrdersScreen(
              repository: deps.tracking,
              title: 'My deliveries',
              emptyMessage: 'Accept a job to see it here.',
            ),
          ),
        ),
        AppSectionCard(
          icon: Icons.my_location,
          title: 'Live location',
          subtitle: 'Coming in Phase 3',
          onTap: () => _open(context, const LiveLocationScreen()),
        ),
      ],
    ),
  );
}
