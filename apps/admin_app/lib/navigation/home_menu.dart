import 'package:admin_app/di/app_dependencies.dart';
import 'package:design_system/design_system.dart';
import 'package:feature_admin_dashboard/feature_admin_dashboard.dart';
import 'package:feature_user_management/feature_user_management.dart';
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
          icon: Icons.insights,
          title: 'Dashboard',
          subtitle: 'Platform statistics',
          onTap: () =>
              _open(context, AdminDashboardScreen(repository: deps.dashboard)),
        ),
        AppSectionCard(
          icon: Icons.manage_accounts,
          title: 'User management',
          subtitle: 'Customers, couriers, staff',
          onTap: () =>
              _open(context, UserManagementScreen(repository: deps.users)),
        ),
      ],
    ),
  );
}
