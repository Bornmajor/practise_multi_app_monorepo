import 'package:design_system/design_system.dart';
import 'package:feature_delivery_jobs/feature_delivery_jobs.dart';
import 'package:feature_live_location/feature_live_location.dart';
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
    appBar: AppBar(title: const Text('courier_app')),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppSectionCard(
          icon: Icons.delivery_dining,
          title: 'Delivery jobs',
          subtitle: 'Accept a job',
          onTap: () => _open(
            context,
            DeliveryJobsScreen(
              onNext: () => _open(context, const OrderTrackingScreen()),
            ),
          ),
        ),
        AppSectionCard(
          icon: Icons.my_location,
          title: 'Live location',
          subtitle: 'Share my position',
          onTap: () => _open(context, const LiveLocationScreen()),
        ),
      ],
    ),
  );
}
