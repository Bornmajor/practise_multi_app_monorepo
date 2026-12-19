import 'package:admin_app/di/app_dependencies.dart';
import 'package:app_bootstrap/app_bootstrap.dart';
import 'package:feature_admin_dashboard/feature_admin_dashboard.dart';
import 'package:feature_user_management/feature_user_management.dart';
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
        icon: Icons.insights,
        title: 'Dashboard',
        subtitle: 'Platform statistics',
        onTap: (context) => openScreen(
          context,
          AdminDashboardScreen(repository: deps.dashboard),
        ),
      ),
      MenuEntry(
        icon: Icons.manage_accounts,
        title: 'User management',
        subtitle: 'Customers, couriers, staff',
        onTap: (context) =>
            openScreen(context, UserManagementScreen(repository: deps.users)),
      ),
    ],
  );
}
