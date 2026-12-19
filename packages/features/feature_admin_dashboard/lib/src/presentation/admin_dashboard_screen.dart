import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:feature_admin_dashboard/src/data/dashboard_repository.dart';
import 'package:feature_admin_dashboard/src/domain/dashboard_stats.dart';
import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key, required this.repository});

  final DashboardRepository repository;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Dashboard')),
    body: AppAsyncView<DashboardStats>(
      load: repository.fetchStats,
      builder: (context, stats, reload) => RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Row(
              children: [
                _StatCard(label: 'Users', value: '${stats.users}'),
                _StatCard(label: 'Orders', value: '${stats.orders}'),
                _StatCard(
                  label: 'Revenue',
                  value: formatCents(stats.revenueCents),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Orders by status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final e in stats.byStatus.entries)
              ListTile(title: Text(e.key.name), trailing: Text('${e.value}')),
          ],
        ),
      ),
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: context.appColors.primary,
              ),
            ),
            Text(label),
          ],
        ),
      ),
    ),
  );
}
