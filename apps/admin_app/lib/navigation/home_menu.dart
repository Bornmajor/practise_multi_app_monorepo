import 'package:design_system/design_system.dart';
import 'package:feature_admin_dashboard/feature_admin_dashboard.dart';
import 'package:feature_user_management/feature_user_management.dart';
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
    appBar: AppBar(title: const Text('admin_app')),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppSectionCard(
          icon: Icons.insights,
          title: 'Dashboard',
          subtitle: 'Platform statistics',
          onTap: () => _open(context, const AdminDashboardScreen()),
        ),
        AppSectionCard(
          icon: Icons.manage_accounts,
          title: 'User management',
          subtitle: 'Customers, couriers, staff',
          onTap: () => _open(context, const UserManagementScreen()),
        ),
      ],
    ),
  );
}
